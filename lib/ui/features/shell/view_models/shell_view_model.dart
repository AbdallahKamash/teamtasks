import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/network_status_service.dart';
import 'package:teamtasks/router/app_redirect.dart';
import 'package:teamtasks/router/app_routes.dart';

/// The shell's destinations, in order.
enum ShellTab {
  today(AppRoutes.today),
  tasks(AppRoutes.tasks),
  inbox(AppRoutes.inbox),
  workspace(AppRoutes.workspace);

  const ShellTab(this.path);

  final String path;

  /// Whether the shell offers "New task" here.
  bool get offersNewTask => this == today || this == tasks;
}

/// Whether the user has workspaces, for the router and the shell.
///
/// [WorkspaceAccess.none] is reported only for a list that has finished
/// loading for the current user. The providers underneath hold an empty list
/// while nobody is signed in and keep it while the first real one loads.
final workspaceAccessProvider = Provider<WorkspaceAccess>((ref) {
  final auth = ref.watch(
    authStateProvider.select((a) => (uid: a.value?.uid, failed: _failed(a))),
  );
  if (auth.uid == null) {
    return auth.failed ? WorkspaceAccess.failed : WorkspaceAccess.loading;
  }
  final ids = ref.watch(workspaceIdsProvider);
  final workspaces = ref.watch(workspacesProvider);
  if (workspaces.value?.isNotEmpty ?? false) return WorkspaceAccess.ready;
  if (_failed(ids) || _failed(workspaces)) return WorkspaceAccess.failed;
  final settled =
      ids.hasValue &&
      !ids.isLoading &&
      workspaces.hasValue &&
      !workspaces.isLoading;
  return settled ? WorkspaceAccess.none : WorkspaceAccess.loading;
});

/// An automatic retry in the background still counts as failed; one the user
/// asked for counts as loading.
bool _failed(AsyncValue<Object?> value) =>
    value.hasError && (!value.isLoading || value.retrying);

/// Loads the workspaces again after [WorkspaceAccess.failed].
void retryWorkspaces(WidgetRef ref) {
  if (ref.read(authStateProvider).hasError) ref.invalidate(authStateProvider);
  ref
    ..invalidate(workspaceIdsProvider)
    ..invalidate(workspacesProvider);
}

/// Whether the user may add tasks in the selected workspace. False while that
/// is not known.
final canAddTasksProvider = Provider<bool>(
  (ref) =>
      ref.watch(workspaceAccessProvider) == WorkspaceAccess.ready &&
      (ref.watch(currentUserPermissionsProvider).value?.tasks.add ?? false),
);

/// The signed-in user as the shell shows them. The name falls back to the
/// email, and is empty while neither is known.
final shellAccountProvider = Provider<({String name, String? imageUrl})>((ref) {
  final profile = ref.watch(
    currentUserDataProvider.select(
      (p) => (
        name: p.value?.displayName,
        email: p.value?.email,
        imageUrl: p.value?.pfp,
      ),
    ),
  );
  final user = ref.watch(
    authStateProvider.select(
      (u) => (name: u.value?.displayName, email: u.value?.email),
    ),
  );
  final name = [
    profile.name,
    user.name,
    profile.email,
    user.email,
  ].nonNulls.map((s) => s.trim()).where((s) => s.isNotEmpty).firstOrNull;
  return (name: name ?? '', imageUrl: profile.imageUrl);
});

/// The connection state worth a banner. Being offline shows at once; syncing
/// and slow only when they last, because every write and every first read
/// passes through them.
final shellConnectionProvider =
    NotifierProvider<ShellConnection, AppConnectionStatus>(ShellConnection.new);

class ShellConnection extends Notifier<AppConnectionStatus> {
  static const patience = Duration(seconds: 2);

  Timer? _timer;

  @override
  AppConnectionStatus build() {
    ref
      ..listen(networkStatusProvider, (_, next) => _onChange(next))
      ..onDispose(() => _timer?.cancel());
    final now = ref.read(networkStatusProvider);
    if (_isImmediate(now)) return now;
    _schedule();
    return AppConnectionStatus.online;
  }

  static bool _isImmediate(AppConnectionStatus status) =>
      status == AppConnectionStatus.online ||
      status == AppConnectionStatus.offline;

  void _onChange(AppConnectionStatus next) {
    if (_isImmediate(next)) {
      _timer?.cancel();
      _timer = null;
      state = next;
    } else if (state != AppConnectionStatus.online &&
        state != AppConnectionStatus.offline) {
      state = next; // One of the two is already on screen.
    } else {
      if (state == AppConnectionStatus.offline) {
        state = AppConnectionStatus.online;
      }
      if (_timer == null) _schedule();
    }
  }

  void _schedule() {
    _timer = Timer(patience, () {
      _timer = null;
      state = ref.read(networkStatusProvider);
    });
  }
}

/// Tells the screen of a destination that the user tapped it again while it
/// was open. `ShellScreen` scrolls to the top on its own; listen only for
/// something else:
///
/// ```dart
/// ref.listen(shellTabReselectProvider, (_, event) {
///   if (event?.tab == ShellTab.tasks) _closeSearch();
/// });
/// ```
final shellTabReselectProvider =
    NotifierProvider<ShellTabReselect, ShellReselectEvent?>(
      ShellTabReselect.new,
    );

/// One tap. Every instance is a new event, also for the same [tab].
class ShellReselectEvent {
  ShellReselectEvent(this.tab);

  final ShellTab tab;
}

class ShellTabReselect extends Notifier<ShellReselectEvent?> {
  @override
  ShellReselectEvent? build() => null;

  void notify(ShellTab tab) => state = ShellReselectEvent(tab);
}
