import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/activity_providers.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/invitation_providers.dart';
import 'package:teamtasks/data/providers/notification_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/session_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/activity_repository.dart';
import 'package:teamtasks/data/repositories/auth_repository.dart';
import 'package:teamtasks/data/repositories/invitation_repository.dart';
import 'package:teamtasks/data/repositories/membership_repository.dart';
import 'package:teamtasks/data/repositories/notification_repository.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/data/repositories/workspace_repository.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/data/services/firestore_local_store.dart';
import 'package:teamtasks/data/services/late_write_errors.dart';
import 'package:teamtasks/data/services/local_cache_service.dart';
import 'package:teamtasks/domain/models/notification_model.dart';
import 'package:teamtasks/domain/models/pending_assignment_model.dart';
import 'package:teamtasks/domain/models/task_activity.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/user_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/router/auth_curtain.dart';
import 'package:teamtasks/router/auth_transition.dart';
import 'package:teamtasks/router/router.dart';

import '../helpers/fakes.dart';

void main() {
  late List<String> log;
  late FakeAuth auth;
  late FakeUser user;
  late _FakeStore store;
  late FakeFirebaseFirestore db;
  late ProviderContainer container;
  late GoRouter router;

  setUp(() async {
    log = [];
    user = FakeUser('u1');
    auth = FakeAuth(user)..onSignOut = () => log.add('signOut');
    user.onDeleted = () {
      log.add('delete user');
      auth.currentUser = null;
    };
    store = _FakeStore(log);
    db = FakeFirebaseFirestore();
    await db.doc('users/u1').set({'email': 'u1@test.com'});
    router = GoRouter(
      initialLocation: '/today',
      redirect: (_, state) =>
          auth.currentUser == null && state.matchedLocation != '/' ? '/' : null,
      routes: [
        for (final path in ['/', '/today'])
          GoRoute(path: path, builder: (_, _) => Text('at $path')),
      ],
    );
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        fbAuthProvider.overrideWithValue(auth),
        fbFirestoreProvider.overrideWithValue(db),
        firestoreLocalStoreProvider.overrideWithValue(store),
        localCacheServiceProvider.overrideWithValue(_FakeCache(log)),
        routerProvider.overrideWithValue(router),
        // Stands in for any live Firestore query over the user's data. Like
        // the real ones, it depends on the signed-in user.
        workspaceMembersProvider('w1').overrideWith((ref) {
          final uid = ref.watch(authStateProvider).value?.uid;
          if (uid == null) return const Stream.empty();
          // ignore: close_sinks, cancelled by the provider
          final query = StreamController<Never>(
            onListen: () => log.add('listen'),
            onCancel: () => log.add('cancel'),
          );
          return query.stream;
        }),
      ],
    );
  });

  Future<void> pumpApp(WidgetTester tester) async {
    addTearDown(container.dispose);
    addTearDown(router.dispose);
    addTearDown(Toast.dismissAll);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          builder: (_, child) => AuthCurtainHost(child: child!),
        ),
      ),
    );
    // Not autoDispose-able: someone outside the screens still listens.
    container.listen(workspaceMembersProvider('w1'), (_, _) {});
    await _frames(tester);
    expect(log, ['listen']);
  }

  testWidgets('sign-out stops the queries before it clears anything', (
    tester,
  ) async {
    await pumpApp(tester);
    final result = container.read(authTransitionProvider).signOut();
    await _frames(tester);
    expect(await result, isTrue);

    expect(log, [
      'listen',
      'flush',
      'cancel',
      'signOut',
      'clear cache u1',
      'clear firestore',
    ]);
    expect(find.text('at /'), findsOneWidget);
    expect(container.read(sessionGateProvider), isTrue);
  });

  testWidgets('a cleanup that fails does not undo the sign-out', (
    tester,
  ) async {
    store.clearError = StateError('locked');
    await pumpApp(tester);
    final result = container.read(authTransitionProvider).signOut();
    await _frames(tester);
    expect(await result, isTrue);
    expect(container.read(sessionGateProvider), isTrue);
  });

  /// A container whose every query is a fake that adds its name to [live]
  /// while it is listened to.
  ProviderContainer liveContainer(Set<String> live) {
    Stream<T> query<T>(String name, T value) {
      // Closed by nobody, like a Firestore query: only cancelling ends it.
      // ignore: close_sinks
      late final StreamController<T> controller;
      controller = StreamController<T>(
        onListen: () {
          live.add(name);
          controller.add(value);
        },
        onCancel: () => live.remove(name),
      );
      return controller.stream;
    }

    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        fbAuthProvider.overrideWithValue(auth),
        fbFirestoreProvider.overrideWithValue(db),
        firestoreLocalStoreProvider.overrideWithValue(store),
        localCacheServiceProvider.overrideWithValue(LocalCacheService(null)),
        membershipRepositoryProvider.overrideWithValue(_LiveMembers(query)),
        workspaceRepositoryProvider.overrideWithValue(_LiveWorkspaces(query)),
        authRepositoryProvider.overrideWithValue(_LiveProfile(auth, db, query)),
        invitationRepositoryProvider.overrideWithValue(_LiveInvites(query)),
        notificationRepositoryProvider.overrideWithValue(_LiveInbox(query)),
        activityRepositoryProvider.overrideWithValue(_LiveActivity(query)),
        taskRepositoryProvider.overrideWithValue(_LiveTasks(query)),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('queries kept for screens that are gone are stopped too', () async {
    final live = <String>{};
    final c = liveContainer(live);
    // w2 is not in the user's list, so it is loaded by itself.
    final screen = c.listen(workspaceContextProvider('w2'), (_, _) {});
    await pumpEventQueue(times: 100);
    expect(screen.read().value?.workspace.id, 'w2');
    screen.close();
    await pumpEventQueue();
    expect(live, {
      'ids',
      'workspaces [w1]',
      'workspaces [w2]',
      'members w2',
      'roles w2',
    });

    await c.read(sessionTeardownProvider).closeStreams();
    expect(live, isEmpty);
  });

  for (final onScreen in [true, false]) {
    test('sign-out stops every query, on screen: $onScreen', () async {
      final live = <String>{};
      final c = liveContainer(live);
      final screens = [
        c.listen(currentUserDataProvider, (_, _) {}),
        c.listen(workspacesProvider, (_, _) {}),
        c.listen(myRoleIdsProvider, (_, _) {}),
        c.listen(workspaceContextProvider('w1'), (_, _) {}),
        c.listen(pendingAssignmentsProvider, (_, _) {}),
        c.listen(sentInvitationsProvider('w1'), (_, _) {}),
        c.listen(appNotificationsProvider, (_, _) {}),
        c.listen(myOpenTasksProvider('w1'), (_, _) {}),
        c.listen(assignedByMeOpenTasksProvider('w1'), (_, _) {}),
        c.listen(doneTasksProvider('w1'), (_, _) {}),
        c.listen(taskProvider('t1'), (_, _) {}),
        c.listen(taskActivityProvider('t1'), (_, _) {}),
      ];
      await pumpEventQueue(times: 100);
      expect(live, {
        'profile',
        'ids',
        'role ids',
        'workspaces [w1]',
        'members w1',
        'roles w1',
        'received invites',
        'sent invites w1',
        'notifications',
        'my tasks w1',
        'created tasks w1',
        'done tasks w1',
        'task t1',
        'activity t1',
      });
      if (!onScreen) {
        for (final screen in screens) {
          screen.close();
        }
        await pumpEventQueue();
      }

      await c.read(sessionTeardownProvider).closeStreams();
      expect(live, isEmpty);
    });
  }

  testWidgets('a workspace nobody looks at is let go after five minutes', (
    tester,
  ) async {
    final live = <String>{};
    final c = liveContainer(live);
    final screen = c.listen(workspaceContextProvider('w1'), (_, _) {});
    await _frames(tester);
    screen.close();
    await tester.pump(const Duration(minutes: 4));
    expect(live, contains('members w1'), reason: 'coming back reads nothing');

    await tester.pump(const Duration(minutes: 1));
    await _frames(tester);
    expect(live, {'ids', 'workspaces [w1]'});
  });

  testWidgets('the next sign-in loads data again', (tester) async {
    await pumpApp(tester);
    unawaited(container.read(authTransitionProvider).signOut());
    await _frames(tester);
    log.clear();
    auth.currentUser = FakeUser('u2');
    await _frames(tester);
    expect(log, ['listen']);
    expect(container.read(authStateProvider).value?.uid, 'u2');
  });

  testWidgets('a failed sign-out keeps the data and resumes the queries', (
    tester,
  ) async {
    auth.signOutError = FirebaseAuthException(code: 'internal-error');
    await pumpApp(tester);
    final result = container.read(authTransitionProvider).signOut();
    await _frames(tester);
    expect(await result, isFalse);
    expect(log, ['listen', 'flush', 'cancel', 'signOut', 'listen']);
    expect(container.read(authStateProvider).value?.uid, 'u1');
  });

  testWidgets('changes that never reached the server are reported', (
    tester,
  ) async {
    store.flushed = false;
    await pumpApp(tester);
    final errors = <LateWriteError>[];
    final sub = LateWriteErrors.stream.listen(errors.add);
    addTearDown(sub.cancel);
    unawaited(container.read(authTransitionProvider).signOut());
    await _frames(tester);
    expect(errors.single.operation, 'session.unsynced');
    expect(errors.single.error, isA<UnsyncedChangesDiscardedException>());
  });

  testWidgets('deleting the account closes the session like a sign-out', (
    tester,
  ) async {
    await pumpApp(tester);
    final result = container
        .read(authTransitionProvider)
        .deleteAccount(currentPassword: 'secret');
    await _frames(tester);
    expect(await result, isTrue);
    expect(user.deleted, isTrue);
    expect(log, [
      'listen',
      'flush',
      'cancel',
      'delete user',
      'clear cache u1',
      'clear firestore',
    ]);
    expect(find.text('at /'), findsOneWidget);
  });

  testWidgets('a refused deletion leaves the user where they are', (
    tester,
  ) async {
    await pumpApp(tester);
    Object? error;
    unawaited(
      container
          .read(authTransitionProvider)
          .deleteAccount(currentPassword: 'wrong')
          .then<void>((_) {}, onError: (Object e) => error = e),
    );
    await _frames(tester);
    expect(error, isA<FirebaseAuthException>());
    expect(log, ['listen']);
    expect(find.text('at /today'), findsOneWidget);
  });

  test('the user is announced only once their token is verified', () async {
    addTearDown(container.dispose);
    user.tokenVerified = false;
    user.verifiedOnServer = true;
    container.listen(authStateProvider, (_, next) {
      if (next.value != null) log.add('verified token: ${user.tokenVerified}');
    });
    await container.read(authStateProvider.future);
    await pumpEventQueue();
    expect(log, ['verified token: true']);
  });

  group('FirestoreLocalStore', () {
    test('stops the client before clearing it', () async {
      final firestore = _FakeClient();
      expect(await FirestoreLocalStore(firestore).clear(), isTrue);
      expect(firestore.calls, ['terminate', 'clearPersistence']);
    });

    test('gives up on writes that do not arrive', () async {
      final firestore = _FakeClient(pending: Completer<void>().future);
      expect(
        await FirestoreLocalStore(
          firestore,
        ).flush(timeout: const Duration(milliseconds: 10)),
        isFalse,
      );
    });
  });
}

/// The transition waits for frames, animations and timers in turn. Cancelling
/// a stream also completes futures outside the test's fake clock.
Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

class _FakeStore extends Fake implements FirestoreLocalStore {
  _FakeStore(this._log);

  final List<String> _log;
  bool flushed = true;
  Object? clearError;

  @override
  Future<bool> flush({Duration timeout = Duration.zero}) async {
    _log.add('flush');
    return flushed;
  }

  @override
  Future<bool> clear() async {
    _log.add('clear firestore');
    if (clearError case final error?) throw error;
    return true;
  }
}

typedef _Query = Stream<T> Function<T>(String name, T value);

class _LiveMembers extends Fake implements MembershipRepository {
  _LiveMembers(this._query);

  final _Query _query;

  @override
  Stream<List<String>> watchWorkspaceIds(String userId) =>
      _query('ids', ['w1']);

  @override
  Stream<Map<String, String?>> watchMyRoleIds(String userId) =>
      _query('role ids', {'w1': 'r1'});

  @override
  Stream<List<WorkspaceMemberModel>> watchWorkspaceMembers(
    String workspaceId,
  ) => _query('members $workspaceId', []);
}

class _LiveWorkspaces extends Fake implements WorkspaceRepository {
  _LiveWorkspaces(this._query);

  final _Query _query;

  @override
  Stream<List<WorkspaceModel>> watchWorkspacesByIds(List<String> ids) =>
      _query('workspaces $ids', [
        for (final id in ids)
          WorkspaceModel(
            id: id,
            name: id,
            color: '#7C3AED',
            createdAt: DateTime(2026),
          ),
      ]);

  @override
  Stream<Map<String, dynamic>> watchRolePermissions(
    String workspaceId, {
    List<String>? among,
  }) => _query('roles $workspaceId', {
    'r1': {'people_add': true},
  });
}

class _LiveProfile extends AuthRepository {
  _LiveProfile(super.auth, super.firestore, this._query);

  final _Query _query;

  @override
  Stream<UserModel?> watchUserData(String uid) => _query('profile', null);
}

class _LiveInvites extends Fake implements InvitationRepository {
  _LiveInvites(this._query);

  final _Query _query;

  @override
  Stream<List<PendingAssignmentModel>> watchPendingAssignments(String email) =>
      _query('received invites', []);

  @override
  Stream<List<PendingAssignmentModel>> watchSentInvitations(
    String workspaceId,
  ) => _query('sent invites $workspaceId', []);
}

class _LiveInbox extends Fake implements NotificationRepository {
  _LiveInbox(this._query);

  final _Query _query;

  @override
  Stream<List<AppNotificationModel>> watchNotifications(
    String userId, {
    int limit = 1,
  }) => _query('notifications', []);
}

class _LiveActivity extends Fake implements ActivityRepository {
  _LiveActivity(this._query);

  final _Query _query;

  @override
  Stream<List<TaskActivity>> watch(String taskId, {int limit = 1}) =>
      _query('activity $taskId', []);
}

class _LiveTasks extends Fake implements TaskRepository {
  _LiveTasks(this._query);

  final _Query _query;

  @override
  Stream<List<TaskModel>> watchMyOpenTasks(String workspaceId, String userId) =>
      _query('my tasks $workspaceId', []);

  @override
  Stream<List<TaskModel>> watchCreatedOpenTasks(
    String workspaceId,
    String userId,
  ) => _query('created tasks $workspaceId', []);

  @override
  Stream<DoneTasksPage> watchDoneTasks(
    String workspaceId,
    String userId, {
    int limit = 1,
  }) => _query(
    'done tasks $workspaceId',
    const DoneTasksPage(tasks: [], hasMore: false),
  );

  @override
  Stream<TaskModel?> watchTask(String taskId) => _query('task $taskId', null);
}

class _FakeCache extends LocalCacheService {
  _FakeCache(this._log) : super(null);

  final List<String> _log;

  @override
  Future<void> clearForUser(String uid) async {
    // Slow, so that not waiting for it would show in the order.
    await Future<void>.delayed(const Duration(milliseconds: 20));
    _log.add('clear cache $uid');
  }
}

class _FakeClient extends Fake implements FirebaseFirestore {
  _FakeClient({Future<void>? pending}) : _pending = pending ?? Future.value();

  final Future<void> _pending;
  final calls = <String>[];

  @override
  Future<void> waitForPendingWrites() => _pending;

  @override
  Future<void> terminate() async => calls.add('terminate');

  @override
  Future<void> clearPersistence() async => calls.add('clearPersistence');
}
