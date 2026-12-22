import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/features/auth/views/sign_in_screen.dart';
import 'package:teamtasks/ui/features/auth/views/sign_up_screen.dart';
import 'package:teamtasks/ui/features/auth/views/welcome_screen.dart';

import '../../../router/router_harness.dart';
import 'auth_fixture.dart';

void main() {
  const from = '?from=%2Ftasks%2Fabc';

  testWidgets('both actions keep the deep link, and back returns here', (
    tester,
  ) async {
    final h = AuthHarness();
    await h.pump(tester, '/welcome$from');

    await h.tap(tester, 'Create account');
    expect(find.byType(SignUpScreen), findsOneWidget);
    expect(h.location, '/sign-up$from');

    // The two forms replace each other.
    await h.tap(tester, 'Sign in');
    expect(find.byType(SignInScreen), findsOneWidget);
    expect(h.location, '/sign-in$from');

    await tester.binding.handlePopRoute();
    await h.settle(tester);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(h.location, '/welcome$from');
  });

  testWidgets('back from a form opened by its link leads here', (tester) async {
    final h = AuthHarness();
    await h.pump(tester, '/sign-in$from');
    await tester.binding.handlePopRoute();
    await h.settle(tester);
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(h.location, '/welcome$from');
  });

  testWidgets('a target outside the app is not carried along', (tester) async {
    final h = AuthHarness();
    await h.pump(tester, '/welcome?from=https%3A%2F%2Fevil.com');
    await h.tap(tester, 'Sign in');
    expect(h.location, '/sign-in');
  });

  testWidgets('the language switches at once, both ways', (tester) async {
    final h = AuthHarness();
    await h.pump(tester, '/welcome');
    TextDirection direction() =>
        Directionality.of(tester.element(find.text('TeamTasks')));
    expect(direction(), TextDirection.ltr);

    await h.tap(tester, 'العربية');
    expect(direction(), TextDirection.rtl);
    expect(find.text('إنشاء حساب'), findsOneWidget);

    await h.tap(tester, 'English');
    expect(direction(), TextDirection.ltr);
  });

  testWidgets('a deep link survives the way through the real router', (
    tester,
  ) async {
    final h = RouterHarness();
    await h.pump(tester, at: '/tasks/abc');
    expect(find.byType(WelcomeScreen), findsOneWidget);
    await tester.tap(find.text('Sign in'));
    await h.settle(tester);
    expect(find.byType(SignInScreen), findsOneWidget);

    h.signIn(TestUser());
    await h.settle(tester);
    await h.loadWorkspaces(tester);
    expect(h.location, '/tasks/abc');
  });
}
