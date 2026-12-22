import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/pump_app.dart';
import 'auth_fixture.dart';

const _screens = [
  '/welcome',
  '/sign-in',
  '/sign-up',
  '/forgot-password',
  '/verify',
  '/start',
];

/// Every auth screen in every theme, direction and size it must survive.
void main() {
  Future<AuthHarness> open(
    WidgetTester tester,
    String path, {
    Locale locale = kEnglish,
    Brightness brightness = Brightness.light,
    double textScale = 1,
    Size size = TestSizes.phone,
    double keyboard = 0,
  }) async {
    final h = AuthHarness();
    if (path == '/verify') h.repository.currentUser = unverifiedUser();
    if (path == '/start') {
      h.repository.currentUser = verifiedUser();
      h.invitations = () => Stream.value(kInvitations);
    }
    await h.pump(
      tester,
      path,
      locale: locale,
      brightness: brightness,
      textScale: textScale,
      size: size,
      keyboard: keyboard,
    );
    return h;
  }

  Future<void> close(WidgetTester tester, AuthHarness h) async {
    await tester.pumpWidget(const SizedBox());
    h.container.dispose();
    await tester.pump(const Duration(minutes: 6));
  }

  for (final path in _screens) {
    for (final theme in kThemeMatrix) {
      testWidgets('$path in ${theme.name}', (tester) async {
        final h = await open(
          tester,
          path,
          locale: theme.locale,
          brightness: theme.brightness,
        );
        expectNoLayoutErrors(tester);
        await expectMeetsA11yGuidelines(tester);
        await close(tester, h);
      });
    }

    testWidgets('$path in large Arabic text over the keyboard', (tester) async {
      final h = await open(
        tester,
        path,
        locale: kArabic,
        textScale: 2,
        size: TestSizes.smallPhone,
        keyboard: 300,
      );
      expectNoLayoutErrors(tester);
      final last = find.byType(TextButton).last;
      await tester.ensureVisible(last);
      await tester.pump();
      expect(tester.getBottomLeft(last).dy, lessThanOrEqualTo(440));
      expectNoLayoutErrors(tester);
      await close(tester, h);
    });

    for (final size in [
      TestSizes.tablet,
      TestSizes.desktop,
      const Size(740, 360),
    ]) {
      testWidgets('$path at $size', (tester) async {
        final h = await open(tester, path, size: size);
        expectNoLayoutErrors(tester);
        await close(tester, h);
      });
    }
  }
}
