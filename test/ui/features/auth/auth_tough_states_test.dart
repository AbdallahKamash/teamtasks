import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';

import '../../../helpers/pump_app.dart';
import '../workspace/tough_looks.dart';
import 'auth_fixture.dart';

/// The states of the auth screens that take the most room.
void main() {
  Future<void> close(WidgetTester tester, AuthHarness h) async {
    await tester.pumpWidget(const SizedBox());
    h.container.dispose();
    await tester.pump(const Duration(minutes: 6));
  }

  for (final look in kToughLooks) {
    group(look.name, () {
      Future<AuthHarness> open(WidgetTester tester, String path) async {
        final h = AuthHarness();
        if (path == '/verify') h.repository.currentUser = unverifiedUser();
        if (path == '/start') {
          h.repository.currentUser = verifiedUser();
          h.invitations = () => Stream.value(kInvitations);
        }
        await h.pump(
          tester,
          path,
          locale: look.locale,
          textScale: look.scale,
          size: look.size,
          keyboard: path == '/welcome' || path == '/start' ? 0 : look.keyboard,
        );
        return h;
      }

      Finder primary() =>
          find.byWidgetPredicate((w) => w is TTButton && w.expand).first;

      for (final (path, fields) in [
        ('/sign-in', ['sara@example.com', 'secret12']),
        ('/sign-up', ['Sara', 'sara@example.com', 'secret12']),
      ]) {
        testWidgets('$path: empty, then refused', (tester) async {
          final h = await open(tester, path);
          await tester.ensureVisible(primary());
          await tester.pump();
          await tester.tap(primary());
          await h.settle(tester);
          await tester.expectReachable(primary(), look);

          h.repository.error = FirebaseAuthException(
            code: 'network-request-failed',
          );
          for (final (i, text) in fields.indexed) {
            await tester.enterText(find.byType(TextField).at(i), text);
          }
          await tester.pump();
          await tester.ensureVisible(primary());
          await tester.pump();
          await tester.tap(primary());
          await h.settle(tester);
          await tester.expectReachable(find.byType(TextField).first, look);
          await tester.expectReachable(primary(), look);
          await close(tester, h);
        });
      }

      testWidgets('/forgot-password: sent', (tester) async {
        final h = await open(tester, '/forgot-password');
        await tester.enterText(find.byType(TextField), 'sara@example.com');
        await tester.pump();
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await h.settle(tester);
        expect(h.repository.resets, ['sara@example.com']);
        await tester.expectReachable(find.byType(TTButton).last, look);
        await close(tester, h);
      });

      for (final path in ['/welcome', '/verify', '/start']) {
        testWidgets('$path: everything in reach', (tester) async {
          final h = await open(tester, path);
          for (final button in find.byType(TTButton).evaluate().toList()) {
            await tester.expectReachable(
              find.byElementPredicate((e) => e == button),
              look,
            );
          }
          await close(tester, h);
        });
      }
    });
  }

  for (final (path, stops) in [
    ('/sign-in', 5),
    ('/sign-up', 5),
    ('/forgot-password', 2),
  ]) {
    testWidgets('$path: Tab goes from the top down', (tester) async {
      final h = AuthHarness();
      await h.pump(tester, path, size: const Size(412, 1100));
      await tester.expectTabFollowsReading(stops: stops);
      await close(tester, h);
    });
  }

  for (final theme in kThemeMatrix) {
    testWidgets('mistakes and a sent link in ${theme.name}', (tester) async {
      for (final path in ['/sign-in', '/sign-up', '/forgot-password']) {
        final h = AuthHarness();
        await h.pump(
          tester,
          path,
          locale: theme.locale,
          brightness: theme.brightness,
          size: const Size(412, 1100),
        );
        final submit = find
            .byWidgetPredicate((w) => w is TTButton && w.expand)
            .first;
        await tester.tap(submit);
        await h.settle(tester);
        await expectMeetsA11yGuidelines(tester);
        if (path == '/forgot-password') {
          await tester.enterText(find.byType(TextField), 'sara@example.com');
          await tester.pump();
          await tester.tap(submit);
          await h.settle(tester);
          expect(h.repository.resets, isNotEmpty);
          await expectMeetsA11yGuidelines(tester);
        }
        await close(tester, h);
      }
    });
  }
}
