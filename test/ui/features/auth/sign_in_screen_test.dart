import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/auth/views/forgot_password_screen.dart';

import '../../../helpers/pump_app.dart';
import 'auth_fixture.dart';

void main() {
  late AuthHarness h;
  setUp(() => h = AuthHarness());

  final email = find.byType(TextField).at(0);
  final password = find.byType(TextField).at(1);

  bool focused(WidgetTester tester, Finder field) =>
      tester.widget<TextField>(field).focusNode!.hasFocus;

  Future<void> fill(WidgetTester tester) async {
    await tester.enterText(email, ' sara@example.com ');
    await tester.enterText(password, 'secret12');
  }

  testWidgets('submitting nothing names both fields and goes to the first', (
    tester,
  ) async {
    await h.pump(tester, '/sign-in');
    await h.tap(tester, 'Sign in');
    expect(find.text('Enter your email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(focused(tester, email), isTrue);
    expect(h.repository.calls, isEmpty);

    await tester.enterText(email, 'sara@example.com');
    await h.tap(tester, 'Sign in');
    expect(find.text('Enter your email.'), findsNothing);
    expect(focused(tester, password), isTrue);
  });

  testWidgets('a malformed email is pointed out on leaving the field, and no '
      'longer once corrected', (tester) async {
    await h.pump(tester, '/sign-in');
    const message = 'Make sure it looks like name@example.com.';

    await tester.showKeyboard(email);
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(focused(tester, password), isTrue);
    expect(find.text('Enter your email.'), findsNothing, reason: 'untouched');

    await tester.enterText(email, 'sara@');
    expect(find.text(message), findsNothing, reason: 'still typing');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(find.text(message), findsOneWidget);

    // The message follows the language.
    await h.tap(tester, 'العربية');
    expect(find.text(message), findsNothing);
    expect(find.text(h.l10n.authInvalidEmailMessage), findsOneWidget);

    await tester.enterText(email, 'sara@example.com');
    await tester.pump();
    expect(find.text(h.l10n.authInvalidEmailMessage), findsNothing);
  });

  for (final (code, message) in [
    ('wrong-password', 'The email or password is incorrect.'),
    ('too-many-requests', 'Too many attempts'),
    ('network-request-failed', 'No connection'),
    ('user-disabled', 'Account disabled'),
  ]) {
    testWidgets('$code is explained above the form', (tester) async {
      h.repository.error = FirebaseAuthException(code: code);
      await h.pump(tester, '/sign-in');
      await fill(tester);
      await h.tap(tester, 'Sign in');

      final banner = tester.widget<TTBanner>(find.byType(TTBanner));
      expect(banner.tone, TTBannerTone.signal);
      expect(banner.message, contains(message));
      expect(
        tester.getBottomLeft(find.byType(TTBanner)).dy,
        lessThan(tester.getTopLeft(email).dy),
      );
      if (code == 'wrong-password') expect(focused(tester, email), isTrue);
      expect(h.transition.signedIn, 0);

      // The next attempt starts clean.
      h.repository
        ..error = null
        ..hold = Completer();
      await h.tap(tester, 'Sign in');
      expect(find.byType(TTBanner), findsNothing);
      h.repository.hold!.complete();
      await h.settle(tester);
    });
  }

  testWidgets('a failure slides in once and keeps its room from the start', (
    tester,
  ) async {
    h.repository.error = FirebaseAuthException(code: 'wrong-password');
    await h.pump(tester, '/sign-in');
    await fill(tester);
    await tester.tap(h.button('Sign in'));
    final banner = find.byType(TTBanner);
    for (var i = 0; i < 10 && banner.evaluate().isEmpty; i++) {
      await tester.pump();
    }
    final field = tester.getTopLeft(email).dy;
    final from = tester.getTopLeft(banner).dy;
    await h.settle(tester);
    expect(tester.getTopLeft(banner).dy, greaterThan(from));
    expect(tester.getTopLeft(email).dy, field);
    final announced =
        tester.takeAnnouncements().isNotEmpty ||
        tester
            .getSemantics(banner)
            .getSemanticsData()
            .flagsCollection
            .isLiveRegion;
    expect(announced, isTrue);
  });

  testWidgets('stays busy until the app has taken over', (tester) async {
    final arriving = h.transition.arriving = Completer();
    await h.pump(tester, '/sign-in');
    await fill(tester);
    await h.tap(tester, 'Sign in');
    expect(h.transition.signedIn, 1);
    expect(tester.widget<TTButton>(h.button('Sign in')).loading, isTrue);
    arriving.complete();
    await h.settle(tester);
  });

  testWidgets('signs in through the transition, disabled meanwhile', (
    tester,
  ) async {
    h.repository.hold = Completer();
    await h.pump(tester, '/sign-in');
    await fill(tester);
    await tester.showKeyboard(password);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    final submit = find.byWidgetPredicate((w) => w is TTButton && w.expand);
    expect(tester.widget<TTButton>(submit).loading, isTrue);
    expect(tester.widget<TextField>(email).enabled, isFalse);
    expect(tester.widget<TextField>(password).enabled, isFalse);
    expect(h.transition.signedIn, 0);

    h.repository.hold!.complete();
    await h.settle(tester);
    expect(h.repository.calls, ['signIn sara@example.com secret12']);
    expect(h.transition.signedIn, 1);
  });

  testWidgets('a failure after leaving the screen is still reported', (
    tester,
  ) async {
    h.repository
      ..hold = Completer()
      ..error = FirebaseAuthException(code: 'network-request-failed');
    await h.pump(tester, '/sign-in');
    await fill(tester);
    await h.tap(tester, 'Sign in');
    h.router.go('/welcome');
    await h.settle(tester);
    h.repository.hold!.complete();
    await h.settle(tester);
    expect(find.textContaining('No connection'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('the fields work with password managers and reveal', (
    tester,
  ) async {
    await h.pump(tester, '/sign-in');
    expect(tester.widget<TextField>(email).autofillHints, [
      AutofillHints.email,
    ]);
    expect(
      tester.widget<TextField>(email).keyboardType,
      TextInputType.emailAddress,
    );
    expect(tester.widget<TextField>(password).autofillHints, [
      AutofillHints.password,
    ]);
    expect(tester.widget<TextField>(password).obscureText, isTrue);
    await tester.tap(find.byIcon(AppIcons.eye));
    await tester.pump();
    expect(tester.widget<TextField>(password).obscureText, isFalse);
  });

  testWidgets('forgot password starts with the typed email', (tester) async {
    await h.pump(tester, '/sign-in?from=%2Finbox');
    await tester.enterText(email, 'sara@example.com');
    await h.tap(tester, 'Forgot password?');
    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
    // An address does not belong in a URL.
    expect(h.location, '/forgot-password?from=%2Finbox');
    expect(find.text('sara@example.com'), findsOneWidget);
  });

  testWidgets('the button is within reach over the keyboard in large Arabic', (
    tester,
  ) async {
    await h.pump(
      tester,
      '/sign-in',
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
      keyboard: 300,
    );
    await fill(tester);
    await h.tap(tester, h.l10n.authSignInButton);
    expect(h.transition.signedIn, 1);
    expectNoLayoutErrors(tester);
  });
}
