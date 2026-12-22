import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/activity_providers.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/invitation_providers.dart';
import 'package:teamtasks/data/providers/notification_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/data/services/firestore_local_store.dart';
import 'package:teamtasks/data/services/late_write_errors.dart';

part 'session_providers.g.dart';

@Riverpod(keepAlive: true)
FirestoreLocalStore firestoreLocalStore(Ref ref) =>
    FirestoreLocalStore(ref.watch(fbFirestoreProvider));

/// Every provider holding a live query over the user's data. A provider nobody
/// listens to is only paused when its user goes away, with its Firestore
/// listener still running, so each has to be reset by name.
final List<ProviderOrFamily> userDataProviders = [
  currentUserDataProvider,
  workspaceIdsProvider,
  myRoleIdsProvider,
  workspacesProvider,
  workspaceContextProvider,
  workspaceMembersProvider,
  rolePermissionsProvider,
  workspaceByIdProvider,
  pendingAssignmentsProvider,
  sentInvitationsProvider,
  appNotificationsProvider,
  myOpenTasksProvider,
  assignedByMeOpenTasksProvider,
  doneTasksProvider,
  taskProvider,
  taskActivityProvider,
];

@Riverpod(keepAlive: true)
SessionTeardown sessionTeardown(Ref ref) => SessionTeardown(ref);

/// Takes one user's data off the device when they sign out, so the next user
/// of the device cannot see it. Call the steps in the order listed.
class SessionTeardown {
  SessionTeardown(this._ref);

  final Ref _ref;
  bool _flushed = true;

  /// 1. While signed in: lets queued changes reach the server, briefly.
  Future<void> flushWrites() async {
    _flushed = await _ref.read(firestoreLocalStoreProvider).flush();
  }

  /// 2. While signed in: stops every live query. A query still running would
  /// be refused after the sign-out, and would write into the cache that
  /// [clearLocalData] has just emptied.
  Future<void> closeStreams() async {
    final nobody = Completer<void>();
    // From the container: a listener added through a provider nobody listens
    // to, such as this one, is paused.
    final subscription = _ref.container.listen(authStateProvider, (_, next) {
      if (next.value == null && !nobody.isCompleted) nobody.complete();
    }, fireImmediately: true);
    _ref.read(sessionGateProvider.notifier).close();
    // Never the reason a sign-out hangs.
    await nobody.future.timeout(const Duration(seconds: 2), onTimeout: () {});
    subscription.close();
    userDataProviders.forEach(_ref.invalidate);
    // Lets the cancelled subscriptions reach the plugin.
    await Future<void>.delayed(Duration.zero);
  }

  /// 3. Once signed out: empties the warm cache, then Firestore's own.
  Future<void> clearLocalData(String uid) async {
    await _ref.read(localCacheServiceProvider).clearForUser(uid);
    final cleared = await _ref.read(firestoreLocalStoreProvider).clear();
    if (cleared && !_flushed) {
      LateWriteErrors.report(
        const LateWriteError(
          operation: 'session.unsynced',
          error: UnsyncedChangesDiscardedException(),
        ),
      );
    }
    _flushed = true;
  }

  /// 4. Always, also when signing out failed: data may load again.
  void reopen() => _ref.read(sessionGateProvider.notifier).open();
}
