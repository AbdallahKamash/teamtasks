import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/services/local_cache_service.dart';
import 'package:teamtasks/models/pending_assignment_model.dart';
import 'package:teamtasks/models/permissions_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/models/workspace_model.dart';

part 'workspace_providers.g.dart';

void _keepWorkspaceStreamCached(Ref ref) {
  final link = ref.keepAlive();
  Timer? timer;
  ref.onCancel(() {
    timer?.cancel();
    timer = Timer(const Duration(minutes: 5), link.close);
  });
  ref.onResume(() {
    timer?.cancel();
    timer = null;
  });
  ref.onDispose(() => timer?.cancel());
}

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

@Riverpod(keepAlive: true)
Stream<List<WorkspaceModel>> workspaces(Ref ref) {
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  final cache = ref.watch(localCacheServiceProvider);
  final ids = ref.watch(
    workspaceIdsProvider.select(
      (a) => (key: a.value?.join('|'), error: a.error),
    ),
  );
  final key = ids.key;
  if (key == null) {
    final error = ids.error;
    if (error != null) return Stream.error(error);
    final cached = uid == null ? null : cache.readWorkspaces(uid);
    return cached != null ? Stream.value(cached) : const Stream.empty();
  }
  final list = key.isEmpty ? const <String>[] : key.split('|');
  final live = ref
      .watch(workspaceRepositoryProvider)
      .watchWorkspacesByIds(list);
  if (uid == null) return live;
  return LocalCacheService.staleWhileRevalidate<List<WorkspaceModel>>(
    readCached: () => cache.readWorkspaces(uid),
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

@riverpod
Stream<List<WorkspaceMemberModel>> workspaceMembers(
  Ref ref,
  String workspaceId,
) {
  _keepWorkspaceStreamCached(ref);
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  if (uid == null) return Stream.value(const []);
  return ref
      .watch(membershipRepositoryProvider)
      .watchWorkspaceMembers(workspaceId);
}

@riverpod
Stream<Map<String, dynamic>> rolePermissions(Ref ref, String workspaceId) {
  _keepWorkspaceStreamCached(ref);
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  if (uid == null) return Stream.value(const {});
  return ref
      .watch(workspaceRepositoryProvider)
      .watchRolePermissions(workspaceId);
}

@Riverpod(keepAlive: true)
Stream<List<PendingAssignmentModel>> pendingAssignments(Ref ref) {
  final userAsync = ref.watch(authStateProvider);
  return userAsync.when(
    data: (user) {
      if (user == null || user.email == null) return Stream.value(const []);
      return ref
          .watch(invitationRepositoryProvider)
          .watchPendingAssignments(user.email!);
    },
    loading: () => const Stream.empty(),
    error: (e, s) => Stream.error(e, s),
  );
}

@riverpod
Future<WorkspaceModel?> workspaceById(Ref ref, String workspaceId) {
  _keepWorkspaceStreamCached(ref);
  return ref.watch(workspaceRepositoryProvider).getWorkspaceById(workspaceId);
}

@Riverpod(keepAlive: true)
AsyncValue<Permissions> currentUserPermissions(Ref ref) {
  final workspace = ref.watch(selectedWorkspaceProvider);
  final user = ref.watch(authStateProvider).value;

  if (workspace == null || user == null) {
    return AsyncData(emptyPermissions());
  }

  // TODO(guide step 149): derive from the user's own member doc instead.
  // ignore: riverpod_lint/only_use_keep_alive_inside_keep_alive
  final membersAsync = ref.watch(workspaceMembersProvider(workspace.id));
  // ignore: riverpod_lint/only_use_keep_alive_inside_keep_alive
  final rolesAsync = ref.watch(rolePermissionsProvider(workspace.id));

  final members = membersAsync.value;
  final roles = rolesAsync.value;
  if (members == null || roles == null) {
    final error = membersAsync.error ?? rolesAsync.error;
    if (error != null) {
      return AsyncError(
        error,
        membersAsync.stackTrace ?? rolesAsync.stackTrace ?? StackTrace.current,
      );
    }
    return const AsyncLoading();
  }

  final roleId = members.where((m) => m.uid == user.uid).firstOrNull?.roleId;
  final rolePerms = roleId == null ? null : roles[roleId];
  return AsyncData(
    rolePerms is Map<String, dynamic>
        ? Permissions.fromMap(rolePerms)
        : emptyPermissions(),
  );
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
