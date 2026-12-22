import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/features/auth/views/first_run_screen.dart';
import 'package:teamtasks/ui/features/auth/views/sign_in_screen.dart';
import 'package:teamtasks/ui/features/auth/views/verify_email_screen.dart';
import 'package:teamtasks/ui/features/auth/views/welcome_screen.dart';
import 'package:teamtasks/ui/features/notifications/views/inbox_screen.dart';
import 'package:teamtasks/ui/features/shell/views/not_found_screen.dart';
import 'package:teamtasks/ui/features/tasks/views/task_detail_screen.dart';
import 'package:teamtasks/ui/features/tasks/views/task_form_screen.dart';
import 'package:teamtasks/ui/features/tasks/views/tasks_screen.dart';
import 'package:teamtasks/ui/features/today/views/today_screen.dart';

import 'router_harness.dart';

void main() {
  testWidgets('a deep link survives sign-in on a pushed screen', (
    tester,
  ) async {
    final h = RouterHarness();
    await h.pump(tester, at: '/tasks/t1');
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(h.location, '/welcome?from=%2Ftasks%2Ft1');

    h.router.push(AppRoutes.signIn).ignore();
    await h.settle(tester);
    expect(find.byType(SignInScreen), findsOneWidget);

    h.signIn(TestUser());
    await h.settle(tester);
    await h.loadWorkspaces(tester);
    expect(find.byType(TaskDetailScreen), findsOneWidget);
    expect(find.byType(SignInScreen, skipOffstage: false), findsNothing);
    expect(h.visited, isNot(contains('/start')));
  });

  testWidgets('a deep link survives verification', (tester) async {
    final h = RouterHarness();
    await h.pump(tester, at: '/tasks?tab=done');
    final user = TestUser(emailVerified: false);
    h.signIn(user);
    await h.settle(tester);
    expect(find.byType(VerifyEmailScreen), findsOneWidget);

    user.emailVerified = true;
    h.router.refresh();
    await h.settle(tester);
    await h.loadWorkspaces(tester);
    expect(
      tester.widget<TasksScreen>(find.byType(TasksScreen)).tab,
      TasksTab.done,
    );
  });

  testWidgets('signing in never passes through /start while loading', (
    tester,
  ) async {
    final h = RouterHarness();
    await h.pump(tester);
    h.signIn(TestUser());
    await h.settle(tester);
    expect(h.location, '/today');
    await h.loadWorkspaces(tester);
    expect(find.byType(TodayScreen), findsOneWidget);
    expect(h.visited, isNot(contains('/start')));
  });

  testWidgets('a failed list does not go to /start', (tester) async {
    final h = RouterHarness(user: TestUser());
    await h.pump(tester);
    h.workspaces.addError(Exception('offline'));
    await h.settle(tester);
    expect(h.location, '/today');
  });

  testWidgets('an empty list goes to /start until there is a workspace', (
    tester,
  ) async {
    final h = RouterHarness(user: TestUser());
    await h.pump(tester);
    await h.loadWorkspaces(tester, []);
    expect(find.byType(FirstRunScreen), findsOneWidget);

    h.router.push(AppRoutes.workspaceNew).ignore();
    await h.settle(tester);
    expect(h.location, '/workspaces/new');

    await h.loadWorkspaces(tester);
    expect(find.byType(TodayScreen), findsOneWidget);
  });

  testWidgets('a pushed task goes back to where it was opened', (tester) async {
    final h = RouterHarness(user: TestUser());
    await h.pump(tester, at: '/inbox');
    await h.loadWorkspaces(tester);
    h.router.push(AppRoutes.taskDetail('t1')).ignore();
    await h.settle(tester);
    expect(find.byType(TaskDetailScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await h.settle(tester);
    expect(h.location, '/inbox');
    expect(find.byType(InboxScreen), findsOneWidget);
  });

  testWidgets('a task opened by a deep link goes back to the list', (
    tester,
  ) async {
    final h = RouterHarness(user: TestUser());
    await h.pump(tester, at: '/tasks/t1/edit');
    await h.loadWorkspaces(tester);
    expect(
      tester.widget<TaskFormScreen>(find.byType(TaskFormScreen)).taskId,
      't1',
    );
    h.router.pop();
    await h.settle(tester);
    expect(find.byType(TaskDetailScreen), findsOneWidget);
    h.router.pop();
    await h.settle(tester);
    expect(find.byType(TasksScreen), findsOneWidget);
  });

  testWidgets('"new" is a form, not a task', (tester) async {
    final h = RouterHarness(user: TestUser());
    await h.pump(tester, at: AppRoutes.taskNew);
    expect(
      tester.widget<TaskFormScreen>(find.byType(TaskFormScreen)).taskId,
      isNull,
    );
  });

  testWidgets('every path of the route map has a screen', (tester) async {
    final h = RouterHarness(user: TestUser());
    await h.pump(tester);
    await h.loadWorkspaces(tester);
    for (final path in [
      AppRoutes.workspaceEdit('w1'),
      AppRoutes.workspaceMembers('w1'),
      AppRoutes.workspaceRoles('w1'),
      AppRoutes.settings,
      AppRoutes.settingsProfile,
      AppRoutes.settingsPassword,
      AppRoutes.settingsDeleteAccount,
      AppRoutes.workspace,
    ]) {
      h.router.go(path);
      await h.settle(tester);
      expect(h.location, path);
      expect(find.byType(NotFoundScreen), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('old paths open their replacement', (tester) async {
    final h = RouterHarness(user: TestUser());
    await h.pump(tester, at: '/history');
    await h.loadWorkspaces(tester);
    expect(h.location, '/tasks?tab=done');
    h.router.go('/invitations/i1');
    await h.settle(tester);
    expect(h.location, '/inbox');
    h.router.go('/workspace/w1/scheme');
    await h.settle(tester);
    expect(h.location, '/workspaces/w1/roles');
  });

  testWidgets('an unknown path offers a way back', (tester) async {
    final h = RouterHarness(user: TestUser());
    await h.pump(tester, at: '/nowhere/at/all');
    await h.loadWorkspaces(tester);
    expect(find.byType(NotFoundScreen), findsOneWidget);
    await tester.tap(find.text('Go to the start page'));
    await h.settle(tester);
    expect(h.location, '/today');
  });
}
