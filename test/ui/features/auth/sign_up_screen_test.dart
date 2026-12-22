import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';

import 'auth_fixture.dart';

void main() {
  late AuthHarness h;
  setUp(() => h = AuthHarness());

  final name = find.byType(TextField).at(0);
  final email = find.byType(TextField).at(1);
  final password = find.byType(TextField).at(2);

  Future<void> fill(WidgetTester tester, {String secret = 'secret12'}) async {
    await tester.enterText(name, 'Sara Ali');
    await tester.enterText(email, 'sara@example.com');
    await tester.enterText(password, secret);
  }

  testWidgets('asks for three things and states the password rule', (
    tester,
  ) async {
    await h.pump(tester, '/sign-up');
    expect(find.byType(TextField), findsNWidgets(3));
    expect(find.text(h.l10n.onbPasswordRule), findsOneWidget);
    expect(
      [
        name,
        email,
        password,
      ].map((f) => tester.widget<TextField>(f).autofillHints!.single),
      [AutofillHints.name, AutofillHints.email, AutofillHints.newPassword],
    );
  });

  testWidgets('a short password is refused before it is sent', (tester) async {
    await h.pump(tester, '/sign-up');
    await fill(tester, secret: 'abc');
    await h.tap(tester, 'Create account');
    expect(find.text('Must be at least 6 characters.'), findsOneWidget);
    expect(tester.widget<TextField>(password).focusNode!.hasFocus, isTrue);
    expect(h.repository.calls, isEmpty);
  });

  testWidgets('creates the account through the transition', (tester) async {
    await h.pump(tester, '/sign-up');
    await fill(tester);
    await h.tap(tester, 'Create account');
    expect(h.repository.calls, ['signUp Sara Ali sara@example.com secret12']);
    expect(h.transition.signedIn, 1);
  });

  testWidgets('an email in use is explained, and kept for signing in', (
    tester,
  ) async {
    h.repository.error = FirebaseAuthException(code: 'email-already-in-use');
    await h.pump(tester, '/sign-up');
    await fill(tester);
    await h.tap(tester, 'Create account');
    expect(
      tester.widget<TTBanner>(find.byType(TTBanner)).message,
      contains('An account already exists with this email.'),
    );
    expect(tester.widget<TextField>(email).focusNode!.hasFocus, isTrue);

    await h.tap(tester, 'Sign in');
    expect(h.location, '/sign-in');
    expect(find.text('sara@example.com'), findsOneWidget);
    expect(find.byType(TTBanner), findsNothing);
  });

  testWidgets('an account created before a failure is reported on the next '
      'screen', (tester) async {
    h.repository
      ..currentUser = unverifiedUser()
      ..error = FirebaseAuthException(code: 'network-request-failed');
    await h.pump(tester, '/sign-up');
    h.transition.onFailure = () => h.router.go('/start');
    await fill(tester);
    await h.tap(tester, 'Create account');
    expect(h.location, '/start');
    expect(find.textContaining('No connection'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });
}
