import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';
import 'settings_harness.dart';

const _screens = {
  'settings': (AppRoutes.settings, false),
  'profile': (AppRoutes.settingsProfile, false),
  'password': (AppRoutes.settingsPassword, false),
  'delete': (AppRoutes.settingsDeleteAccount, false),
  'delete, blocked': (AppRoutes.settingsDeleteAccount, true),
};

void main() {
  for (final MapEntry(key: name, value: (path, blocked)) in _screens.entries) {
    SettingsHarness harness() =>
        SettingsHarness()..blocks = blocked ? kBlocks : const [];

    for (final c in kThemeMatrix) {
      testWidgets('$name, ${c.name}: accessible, fits', (tester) async {
        // Tall enough to check the whole page at once.
        await harness().pump(
          tester,
          path,
          locale: c.locale,
          brightness: c.brightness,
          size: const Size(412, 1400),
        );
        expectNoLayoutErrors(tester);
        await expectMeetsA11yGuidelines(tester);
      });
    }

    testWidgets('$name: Arabic at 200% on a small phone', (tester) async {
      await harness().pump(
        tester,
        path,
        locale: kArabic,
        textScale: 2,
        size: TestSizes.smallPhone,
        keyboard: path == AppRoutes.settings ? 0 : 300,
      );
      expectNoLayoutErrors(tester);
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -4000),
      );
      await tester.pumpAndSettle();
      expectNoLayoutErrors(tester);
      final last = path == AppRoutes.settings
          ? find.text('حذف الحساب')
          : find.byType(TTButton).last;
      expect(last.hitTestable(), findsOneWidget);
    });

    testWidgets('$name keeps a reading column on wide screens', (tester) async {
      await harness().pump(tester, path, size: TestSizes.desktop);
      expectNoLayoutErrors(tester);
      final column = tester.getRect(
        find
            .descendant(
              of: find.byType(SingleChildScrollView).first,
              matching: find.byType(Column),
            )
            .first,
      );
      expect(column.width, lessThanOrEqualTo(720));
      expect(column.center.dx, 640);
    });

    testWidgets('$name lines its bar up with the column', (tester) async {
      await harness().pump(tester, path, size: TestSizes.tablet);
      final bar = find.byType(TTTopBar);
      final back = find.descendant(
        of: bar,
        matching: find.byIcon(AppIcons.back),
      );
      // The settings themselves are the first page here: nothing to go back to.
      final first = path == AppRoutes.settings
          ? find.descendant(of: bar, matching: find.byType(Text))
          : back;
      const column = (840 - AppBreakpoints.readingMaxWidth) / 2;
      final margin = AppBreakpoints.margin(tester.element(first));
      expect(tester.getTopLeft(first).dx, column + margin);
    });
  }
}
