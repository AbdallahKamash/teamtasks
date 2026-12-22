import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:rxdart/rxdart.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/stream_cache.dart';
import 'package:teamtasks/data/repositories/activity_repository.dart';
import 'package:teamtasks/data/services/firestore_timeouts.dart';
import 'package:teamtasks/data/services/local_cache_service.dart';
import 'package:teamtasks/domain/models/pending_assignment_model.dart';
import 'package:teamtasks/domain/models/permissions_model.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/domain/services/task_permissions.dart';

part 'workspace_providers.g.dart';

@Riverpod(keepAlive: true)
Stream<List<String>> workspaceIds(Ref ref) {
  final auth = ref.watch(
    authStateProvider.select(
      (a) => (waiting: !a.hasValue && a.isLoading, uid: a.value?.uid),
    ),
  );
  if (auth.waiting) return const Stream.empty();
  final uid = auth.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(membershipRepositoryProvider).watchWorkspaceIds(uid);
}

/// The current user's role id in each of their workspaces, by workspace id.
/// Null is a member without a role; a missing entry means it is not known
/// here. Reads the listener of [workspaceIdsProvider], so it costs nothing.
@Riverpod(keepAlive: true)
Stream<Map<String, String?>> myRoleIds(Ref ref) {
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  if (uid == null) return Stream.value(const {});
  // Both fail together, but screens only retry the ids: follow them back.
  ref.watch(workspaceIdsProvider.select((a) => a.hasError));
  return ref.watch(membershipRepositoryProvider).watchMyRoleIds(uid);
}

@Riverpod(keepAlive: true)
Stream<List<WorkspaceModel>> workspaces(Ref ref) {
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  final cache = ref.watch(localCacheServiceProvider);
  final ids = ref.watch(
    workspaceIdsProvider.select(
      // An error is of interest only without ids: a later one must not start
      // the query again.
      (a) => (key: a.value?.join('|'), error: a.hasValue ? null : a.error),
    ),
  );
  final key = ids.key;
  if (key == null) {
    // No ids yet, or they could not be loaded: show what was cached last time
    // rather than an error. An empty cached list is not proof that the user
    // has no workspace, so it is never shown.
    final cached = uid == null ? null : cache.readWorkspaces(uid);
    if (cached != null && cached.isNotEmpty) return Stream.value(cached);
    final error = ids.error;
    return error != null ? Stream.error(error) : const Stream.empty();
  }
  final list = key.isEmpty ? const <String>[] : key.split('|');
  final live = ref
      .watch(workspaceRepositoryProvider)
      .watchWorkspacesByIds(list);
  if (uid == null) return live;
  return LocalCacheService.staleWhileRevalidate<List<WorkspaceModel>>(
    readCached: () => switch (cache.readWorkspaces(uid)) {
      [] => null,
      final cached => cached,
    },
    writeCache: (data) => cache.saveWorkspaces(uid, data),
    live: live,
  );
}

@Riverpod(keepAlive: true)
class SelectedWorkspaceId extends _$SelectedWorkspaceId {
  @override
  String? build() {
    final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
    if (uid == null) return null;
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getString(SharedPrefKeys.selectedWorkspaceIdFor(uid)) ??
        prefs.getString(SharedPrefKeys.selectedWorkspaceId);
  }

  String? get _key {
    final uid = ref.read(authStateProvider).value?.uid;
    return uid == null ? null : SharedPrefKeys.selectedWorkspaceIdFor(uid);
  }

  Future<void> select(String id) async {
    state = id;
    final key = _key;
    if (key == null) return;
    try {
      await ref.read(sharedPreferencesProvider).setString(key, id);
    } catch (_) {}
  }

  Future<void> clear() async {
    state = null;
    final key = _key;
    if (key == null) return;
    try {
      await ref.read(sharedPreferencesProvider).remove(key);
    } catch (_) {}
  }
}

@Riverpod(keepAlive: true)
WorkspaceModel? selectedWorkspace(Ref ref) {
  final workspaces = ref.watch(workspacesProvider).value;
  if (workspaces == null || workspaces.isEmpty) return null;
  final selectedId = ref.watch(selectedWorkspaceIdProvider);
  if (selectedId != null) {
    for (final w in workspaces) {
      if (w.id == selectedId) return w;
    }
  }
  return workspaces.first;
}

/// Which workspace the app is showing, or why it is showing none.
sealed class WorkspaceSelection {
  const WorkspaceSelection();
}

/// The user's workspaces are still loading.
class WorkspaceSelectionLoading extends WorkspaceSelection {
  const WorkspaceSelectionLoading();
}

/// The user's workspaces could not be loaded. Retry by invalidating
/// [workspaceIdsProvider] and [workspacesProvider].
class WorkspaceSelectionFailed extends WorkspaceSelection {
  const WorkspaceSelectionFailed(this.error);

  final Object error;
}

/// The user belongs to no workspace.
class NoWorkspace extends WorkspaceSelection {
  const NoWorkspace();
}

class WorkspaceSelected extends WorkspaceSelection {
  const WorkspaceSelected(this.workspace);

  final WorkspaceModel workspace;
}

/// Tells apart the three cases in which [selectedWorkspaceProvider] is null.
@Riverpod(keepAlive: true)
WorkspaceSelection workspaceSelection(Ref ref) {
  final selected = ref.watch(selectedWorkspaceProvider);
  if (selected != null) return WorkspaceSelected(selected);
  final workspaces = ref.watch(workspacesProvider);
  if (workspaces.hasValue) return const NoWorkspace();
  final error = workspaces.error;
  return error == null
      ? const WorkspaceSelectionLoading()
      : WorkspaceSelectionFailed(error);
}

@riverpod
Stream<List<WorkspaceMemberModel>> workspaceMembers(
  Ref ref,
  String workspaceId,
) {
  keepStreamCached(ref);
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  if (uid == null) return Stream.value(const []);
  return ref
      .watch(membershipRepositoryProvider)
      .watchWorkspaceMembers(workspaceId);
}

/// What each role of [workspaceId] allows, by role id. Read from the listener
/// of [workspacesProvider] when the workspace is in that list.
@riverpod
Stream<Map<String, dynamic>> rolePermissions(Ref ref, String workspaceId) {
  keepStreamCached(ref);
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  if (uid == null) return Stream.value(const {});
  final repository = ref.watch(workspaceRepositoryProvider);
  final ids = ref.watch(
    workspaceIdsProvider.select(
      (a) => switch (a.value) {
        final ids? when ids.contains(workspaceId) => (
          listed: ids.join('|'),
          pending: false,
        ),
        _ => (listed: null, pending: _isPending(a)),
      },
    ),
  );
  // Whether this workspace is one of the user's is about to be known.
  if (ids.pending) return Rx.never();
  // A list that failed, or finished loading without this workspace, will not
  // bring it. Once the list recovers, this goes back to sharing with it.
  final missing = ref.watch(
    workspacesProvider.select(
      (a) =>
          a.hasError ||
          (a.hasValue &&
              !a.isLoading &&
              !a.requireValue.any((w) => w.id == workspaceId)),
    ),
  );
  final listed = missing ? null : ids.listed;
  return listed == null
      ? repository.watchRolePermissions(workspaceId)
      : repository.watchRolePermissions(workspaceId, among: listed.split('|'));
}

@Riverpod(keepAlive: true)
Stream<List<PendingAssignmentModel>> pendingAssignments(Ref ref) {
  final auth = ref.watch(
    authStateProvider.select(
      (a) => (
        email: a.value?.email,
        waiting: a.isLoading && !a.isRefreshing,
        error: a.error,
        stackTrace: a.stackTrace,
      ),
    ),
  );
  if (auth.waiting) return const Stream.empty();
  if (auth.error case final error?) {
    return Stream.error(error, auth.stackTrace);
  }
  final email = auth.email;
  if (email == null) return Stream.value(const []);
  return ref.watch(invitationRepositoryProvider).watchPendingAssignments(email);
}

@riverpod
Future<WorkspaceModel?> workspaceById(Ref ref, String workspaceId) {
  keepStreamCached(ref);
  return ref.watch(workspaceRepositoryProvider).getWorkspaceById(workspaceId);
}

/// Someone tried to act on a task in a workspace they do not belong to.
class NotAWorkspaceMember implements Exception {
  const NotAWorkspaceMember();

  @override
  String toString() => 'NotAWorkspaceMember';
}

/// A workspace as the current user sees it: who is in it and what they may do.
@immutable
class WorkspaceContext {
  const WorkspaceContext({
    required this.uid,
    required this.workspace,
    required this.members,
    required this.permissions,
  });

  /// The current user.
  final String uid;
  final WorkspaceModel workspace;
  final List<WorkspaceMemberModel> members;

  /// What the current user's role allows; nothing when they have no role or
  /// are not a member.
  final Permissions permissions;

  /// The current user's member record. Null when they are not a member.
  WorkspaceMemberModel? get me => memberById(uid);

  String? get roleId => me?.roleId;

  /// The current user as the author of a task action. Null when they are not
  /// a member.
  TaskActor? get actor => switch (me) {
    final me? => TaskActor(
      uid: uid,
      name: me.displayName,
      workspaceId: workspace.id,
      memberIds: {for (final member in members) member.uid},
    ),
    null => null,
  };

  WorkspaceMemberModel? memberById(String? uid) =>
      members.where((member) => member.uid == uid).firstOrNull;

  /// What the current user may do with [task], which has to belong to this
  /// workspace.
  TaskPermissions permissionsFor(TaskModel task) =>
      task.workspaceId != workspace.id
      ? TaskPermissions.none
      : TaskPermissions.forTask(
          task: task,
          uid: uid,
          members: members,
          permissions: permissions,
        );

  /// Whom the current user may give tasks to.
  List<WorkspaceMemberModel> get assignees =>
      eligibleAssignees(workspace: workspace, members: members, uid: uid);

  /// Who can review the current user's work; the first is the default. Empty
  /// when [completesDirectly], and when nobody holds the manager role.
  List<WorkspaceMemberModel> get reviewers =>
      eligibleReviewers(workspace: workspace, members: members, workerId: uid);

  /// Whether the current user's work is done on submission, without a review.
  bool get completesDirectly => submitCompletesDirectly(
    workspace: workspace,
    members: members,
    workerId: uid,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkspaceContext &&
          other.uid == uid &&
          other.workspace == workspace &&
          listEquals(other.members, members) &&
          mapEquals(other.permissions.toMap(), permissions.toMap());

  @override
  int get hashCode => Object.hash(uid, workspace, Object.hashAll(members));
}

/// Never retries: the providers it is built from do that themselves.
Duration? _noRetry(int retryCount, Object error) => null;

/// Everything needed to act in [workspaceId], live, for any workspace the user
/// belongs to. Task screens use the task's own workspace here, because a task
/// opened from a notification need not be in the selected one.
@Riverpod(retry: _noRetry)
FutureOr<WorkspaceContext> workspaceContext(Ref ref, String workspaceId) {
  keepStreamCached(ref);
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  // Nobody is signed in (yet): start no queries.
  if (uid == null) return Completer<WorkspaceContext>().future;
  final workspaces = ref.watch(
    workspacesProvider.select(
      (a) => (
        found: a.value?.where((w) => w.id == workspaceId).firstOrNull,
        settled: a.hasValue || a.hasError,
      ),
    ),
  );
  // Not in the list: just joined, or not a member. Ask for it by itself.
  final single = switch (workspaces) {
    (:final found?, settled: _) => AsyncData<WorkspaceModel?>(found),
    (found: null, settled: true) => ref.watch(
      _liveWorkspaceProvider(workspaceId),
    ),
    _ => const AsyncLoading<WorkspaceModel?>(),
  };
  final members = ref.watch(workspaceMembersProvider(workspaceId));
  final roles = ref.watch(rolePermissionsProvider(workspaceId));

  final parts = <AsyncValue<Object?>>[single, members, roles];
  for (final part in parts) {
    if (part.hasValue || part.error == null) continue;
    return Future.error(part.error!, part.stackTrace);
  }
  final memberList = members.value;
  final roleMap = roles.value;
  if (!single.hasValue || memberList == null || roleMap == null) {
    // Stay loading. Whatever is missing rebuilds this provider on arrival.
    return Completer<WorkspaceContext>().future;
  }
  final workspace = single.value;
  if (workspace == null) {
    return Future.error(const NotAWorkspaceMember(), StackTrace.current);
  }
  return WorkspaceContext(
    uid: uid,
    workspace: workspace,
    members: memberList,
    permissions: _permissionsOf(
      memberList.where((m) => m.uid == uid).firstOrNull?.roleId,
      roleMap,
    ),
  );
}

@riverpod
Stream<WorkspaceModel?> _liveWorkspace(Ref ref, String workspaceId) => ref
    .watch(workspaceRepositoryProvider)
    .watchWorkspacesByIds([workspaceId])
    .map((workspaces) => workspaces.firstOrNull);

/// The context of [workspaceId], waiting for it to load if necessary. For
/// one-off actions; throws after the usual read timeout.
Future<WorkspaceContext> readWorkspaceContext(
  Ref ref,
  String workspaceId,
) async {
  // Listening keeps the provider running: one that is only read is paused. The
  // container listens rather than [ref], whose own subscriptions are paused
  // while nobody watches it, such as a view model used for a single action.
  final subscription = ref.container.listen(
    workspaceContextProvider(workspaceId).future,
    (_, _) {},
  );
  try {
    return await subscription.read().withReadTimeout();
  } finally {
    subscription.close();
  }
}

Permissions _permissionsOf(String? roleId, Map<String, dynamic> roles) {
  final role = roleId == null ? null : roles[roleId];
  return role is Map
      ? Permissions.fromMap(Map<String, dynamic>.from(role))
      : emptyPermissions();
}

/// Whether an answer is still coming. A value from before, such as the empty
/// one from while nobody was signed in, does not count as an answer.
bool _isPending(AsyncValue<Object?> value) =>
    !value.hasError && (value.isLoading || !value.hasValue);

/// The role of [uid], the current user, in [workspaceId]; null data without
/// one. Watches the members of the workspace only when the user's own
/// membership records do not tell.
AsyncValue<String?> watchOwnRole(Ref ref, String uid, String workspaceId) {
  final own = ref.watch(
    myRoleIdsProvider.select(
      (a) => (
        known: a.value?.containsKey(workspaceId) ?? false,
        roleId: a.value?[workspaceId],
        pending: _isPending(a),
      ),
    ),
  );
  if (own.known) return AsyncData(own.roleId);
  // Offline with nothing cached, only the ids report that they are not coming.
  if (own.pending &&
      !ref.watch(workspaceIdsProvider.select((a) => a.hasError))) {
    return const AsyncLoading();
  }
  final fromMembers = ref.watch(
    workspaceMembersProvider(workspaceId).select(
      (a) => (
        loaded: a.hasValue,
        roleId: a.value?.where((m) => m.uid == uid).firstOrNull?.roleId,
        error: a.error,
        stackTrace: a.stackTrace,
      ),
    ),
  );
  if (fromMembers.loaded) return AsyncData(fromMembers.roleId);
  return switch (fromMembers.error) {
    null => const AsyncLoading(),
    final error => AsyncError(
      error,
      fromMembers.stackTrace ?? StackTrace.current,
    ),
  };
}

/// What the current user may do in the selected workspace.
@Riverpod(keepAlive: true)
AsyncValue<Permissions> currentUserPermissions(Ref ref) {
  final workspaceId = ref.watch(selectedWorkspaceProvider.select((w) => w?.id));
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  if (workspaceId == null || uid == null) {
    return AsyncData(emptyPermissions());
  }

  final role = watchOwnRole(ref, uid, workspaceId);
  // ignore: riverpod_lint/only_use_keep_alive_inside_keep_alive
  final rolesAsync = ref.watch(rolePermissionsProvider(workspaceId));

  final roles = rolesAsync.value;
  if (!role.hasValue || roles == null) {
    final error = role.error ?? rolesAsync.error;
    if (error != null) {
      return AsyncError(
        error,
        role.stackTrace ?? rolesAsync.stackTrace ?? StackTrace.current,
      );
    }
    return const AsyncLoading();
  }

  return AsyncData(_permissionsOf(role.value, roles));
}

Permissions emptyPermissions() {
  return Permissions(
    workspace: WorkspacePermissions(edit: false, delete: false),
    tasks: TasksPermissions(add: false, edit: false, delete: false),
    messages: MessagesPermissions(add: false, edit: false, delete: false),
    roles: RolesPermissions(add: false, edit: false, delete: false),
    people: PeoplePermissions(add: false, edit: false, delete: false),
  );
}
