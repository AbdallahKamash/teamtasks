import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/session_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/data/services/firestore_local_store.dart';
import 'package:teamtasks/data/services/late_write_errors.dart';
import 'package:teamtasks/data/services/local_cache_service.dart';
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
      initialLocation: '/home',
      redirect: (_, state) =>
          auth.currentUser == null && state.matchedLocation != '/' ? '/' : null,
      routes: [
        for (final path in ['/', '/home'])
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
    expect(find.text('at /home'), findsOneWidget);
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

  @override
  Future<bool> flush({Duration timeout = Duration.zero}) async {
    _log.add('flush');
    return flushed;
  }

  @override
  Future<bool> clear() async {
    _log.add('clear firestore');
    return true;
  }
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
