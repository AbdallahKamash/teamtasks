import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/settings/views/widgets/settings_page.dart';

import 'settings_harness.dart';

Future<SettingsHarness> _submit(
  WidgetTester tester, {
  String current = 'secret',
  String next = 'better12',
  void Function(SettingsUser user)? setUp,
}) async {
  final h = SettingsHarness();
  setUp?.call(h.user);
  await h.pump(tester, AppRoutes.settingsPassword);
  await tester.enterText(fieldNamed('Current password'), current);
  await tester.enterText(fieldNamed('New password'), next);
  await tester.tap(find.byType(TTButton));
  await tester.pumpAndSettle();
  return h;
}

/// The error under the field called [label].
Finder _errorOf(String label, String message) => find.descendant(
  of: find.ancestor(of: fieldNamed(label), matching: find.byType(TTTextField)),
  matching: find.text(message),
);

void main() {
  testWidgets('changes it, says so and goes back', (tester) async {
    final h = await _submit(tester);
    expect(h.user.password, 'better12');
    expect(h.location, AppRoutes.settings);
    expect(find.text('Password changed'), findsOneWidget);
  });

  testWidgets('empty and short passwords never reach the server', (
    tester,
  ) async {
    final h = await _submit(tester, current: '', next: 'abc');
    expect(
      _errorOf('Current password', h.l10n.acctPasswordRequiredMessage),
      findsOneWidget,
    );
    expect(
      _errorOf('New password', h.l10n.validationPasswordTooShortMessage),
      findsOneWidget,
    );
    expect(h.user.calls, isEmpty);
  });

  testWidgets('a wrong current password, until it is corrected', (
    tester,
  ) async {
    final h = await _submit(tester, current: 'nope');
    final error = _errorOf('Current password', h.l10n.acctWrongPasswordMessage);
    expect(error, findsOneWidget);
    await tester.enterText(fieldNamed('Current password'), 'secret');
    await tester.pumpAndSettle();
    expect(error, findsNothing);
  });

  testWidgets('the same password again', (tester) async {
    final h = await _submit(tester, next: 'secret');
    expect(
      _errorOf('New password', h.l10n.acctSamePasswordMessage),
      findsOneWidget,
    );
  });

  testWidgets('a password the server finds weak', (tester) async {
    final h = await _submit(
      tester,
      setUp: (user) =>
          user.passwordError = FirebaseAuthException(code: 'weak-password'),
    );
    expect(
      _errorOf('New password', h.l10n.authWeakPasswordMessage),
      findsOneWidget,
    );
  });

  for (final code in [
    'too-many-requests',
    'requires-recent-login',
    'network-request-failed',
  ]) {
    testWidgets('$code is explained above the button', (tester) async {
      final h = await _submit(
        tester,
        setUp: (user) => user.networkError = FirebaseAuthException(code: code),
      );
      final message = switch (code) {
        'too-many-requests' => h.l10n.authTooManyRequestsMessage,
        'requires-recent-login' => h.l10n.acctSignInAgainMessage,
        _ => h.l10n.acctNeedsConnectionMessage,
      };
      expect(find.widgetWithText(InlineError, message), findsOneWidget);
      expect(h.location, AppRoutes.settingsPassword);
    });
  }

  testWidgets('password managers know which field is which', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settingsPassword);
    Iterable<String>? hints(String label) =>
        tester.widget<TextField>(fieldNamed(label)).autofillHints;
    expect(hints('Current password'), [AutofillHints.password]);
    expect(hints('New password'), [AutofillHints.newPassword]);
    expect(find.widgetWithIcon(TTIconButton, AppIcons.eye), findsNWidgets(2));
  });

  testWidgets('an account without a password gets an explanation', (
    tester,
  ) async {
    final h = SettingsHarness(user: SettingsUser(methods: ['google.com']));
    await h.pump(tester, AppRoutes.settingsPassword);
    expect(find.text('This account has no password'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });
}
