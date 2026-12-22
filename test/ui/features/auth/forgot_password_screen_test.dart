import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/features/auth/views/sign_in_screen.dart';

import 'auth_fixture.dart';

void main() {
  late AuthHarness h;
  setUp(() => h = AuthHarness());

  Future<void> send(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), 'sara@example.com');
    await h.tap(tester, 'Send reset link');
  }

  bool canResend(WidgetTester tester) =>
      tester.widget<TTButton>(h.button('Resend link')).onPressed != null;

  testWidgets('checks the address first', (tester) async {
    await h.pump(tester, '/forgot-password');
    await tester.enterText(find.byType(TextField), 'sara');
    await h.tap(tester, 'Send reset link');
    expect(find.text(h.l10n.authInvalidEmailMessage), findsOneWidget);
    expect(h.repository.resets, isEmpty);
  });

  for (final code in [null, 'user-not-found']) {
    testWidgets('the confirmation is the same for ${code ?? 'an account'}', (
      tester,
    ) async {
      if (code != null) {
        h.repository.error = FirebaseAuthException(code: code);
      }
      await h.pump(tester, '/forgot-password');
      await send(tester);
      expect(
        find.text(
          'If \u2066sara@example.com\u2069 has an account, a link to reset '
          'its password is on the way.',
        ),
        findsOneWidget,
      );
      expect(find.byType(TTBanner), findsNothing);
      expect(canResend(tester), isFalse);
    });
  }

  testWidgets('can resend after 30 seconds', (tester) async {
    await h.pump(tester, '/forgot-password');
    await send(tester);
    expect(find.textContaining('0:30'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('0:29'), findsOneWidget);
    for (var i = 0; i < 29; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(
      find.textContaining('You can resend in').hitTestable(),
      findsNothing,
    );
    expect(canResend(tester), isTrue);

    await h.tap(tester, 'Resend link');
    expect(h.repository.resets, hasLength(2));
    expect(canResend(tester), isFalse);
    expect(find.text('Request sent again.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('being offline is an error, not a confirmation', (tester) async {
    h.repository.error = FirebaseAuthException(code: 'network-request-failed');
    await h.pump(tester, '/forgot-password');
    await send(tester);
    expect(find.byType(TTBanner), findsOneWidget);
    expect(h.button('Send reset link'), findsOneWidget);
  });

  testWidgets('leads back to the form and to signing in', (tester) async {
    await h.pump(tester, '/forgot-password');
    await send(tester);
    await h.tap(tester, 'Use another email');
    expect(find.text('sara@example.com'), findsOneWidget);
    await h.tap(tester, 'Send reset link');
    await h.tap(tester, 'Back to sign in');
    expect(find.byType(SignInScreen), findsOneWidget);
  });
}
