import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/session_providers.dart';
import 'package:teamtasks/data/repositories/auth_repository.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/router/auth_transition.dart';
import 'package:teamtasks/ui/features/auth/views/verify_email_screen.dart';
import 'package:teamtasks/ui/features/auth/views/welcome_screen.dart';

import 'router_harness.dart';

/// [AuthTransition] with the real router: it waits for the places the redirect
/// really leads to.
void main() {
  late RouterHarness h;

  AuthTransition transition() => h.container.read(authTransitionProvider);

  /// Frames, and the real event loop: cancelled streams complete futures
  /// outside the fake clock.
  Future<void> run(WidgetTester tester, {int frames = 40}) async {
    for (var i = 0; i < frames; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('sign-in arrives inside the app without waiting in vain', (
    tester,
  ) async {
    h = RouterHarness();
    await h.pump(tester);
    bool? ran;
    transition()
        .signIn(() async => h.signIn(TestUser()))
        .then((value) => ran = value)
        .ignore();
    // Less than the time-out of a location that never comes.
    await run(tester, frames: 14);
    expect(ran, isTrue);
    expect(h.location, '/today');
  });

  for (final (from, workspaces, landsOn) in [
    ('/', [kWorkspace], '/today'),
    ('/', <WorkspaceModel>[], '/start'),
    ('/tasks/abc', [kWorkspace], '/tasks/abc'),
  ]) {
    testWidgets('verifying reports arriving at $landsOn', (tester) async {
      final user = TestUser(emailVerified: false);
      h = RouterHarness(user: user);
      await h.pump(tester, at: from);
      await h.loadWorkspaces(tester, workspaces);
      expect(find.byType(VerifyEmailScreen), findsOneWidget);
      user.emailVerified = true;
      bool? arrived;
      transition().enterApp().then((value) => arrived = value).ignore();
      await run(tester, frames: 14);
      expect(arrived, isTrue);
      expect(h.location, landsOn);
    });
  }

  testWidgets('signing out ends on the welcome screen', (tester) async {
    h = RouterHarness(user: TestUser());
    final teardown = _NoTeardown();
    await h.pump(
      tester,
      at: '/inbox',
      overrides: [
        authRepositoryProvider.overrideWithValue(
          AuthRepository(_EndsSession(h.auth), FakeFirebaseFirestore()),
        ),
        // Has its own tests. The harness replaces the providers it closes.
        sessionTeardownProvider.overrideWithValue(teardown),
      ],
    );
    await h.loadWorkspaces(tester);
    final done = transition().signOut();
    await run(tester);
    expect(await done, isTrue);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(teardown.steps, ['flush', 'close', 'clear u1', 'reopen']);
    // Nothing to come back to: the next user is somebody else.
    expect(h.location, '/welcome');
  });
}

class _NoTeardown extends Fake implements SessionTeardown {
  final steps = <String>[];

  @override
  Future<void> flushWrites() async => steps.add('flush');

  @override
  Future<void> closeStreams() async => steps.add('close');

  @override
  Future<void> clearLocalData(String uid) async => steps.add('clear $uid');

  @override
  void reopen() => steps.add('reopen');
}

class _EndsSession extends TestAuth {
  _EndsSession(this._session) : super(_session.currentUser);

  final TestAuth _session;

  @override
  Future<void> signOut() async {
    currentUser = null;
    _session.currentUser = null;
    _session.changes.add(null);
  }
}
