import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';

import '../../../helpers/pump_app.dart';
import '../workspace/tough_looks.dart';
import 'settings_harness.dart';

/// The states of the settings screens that take the most room.
void main() {
  for (final look in kToughLooks) {
    group(look.name, () {
      Future<SettingsHarness> open(
        WidgetTester tester,
        String path, {
        bool blocked = false,
      }) async {
        final h = SettingsHarness()..blocks = blocked ? kBlocks : const [];
        await h.pump(
          tester,
          path,
          locale: look.locale,
          textScale: look.scale,
          size: look.size,
          keyboard: path == AppRoutes.settings || blocked ? 0 : look.keyboard,
        );
        if (path != AppRoutes.settings && !blocked) {
          tester.openKeyboard(look.keyboard);
          await tester.pumpAndSettle();
        }
        return h;
      }

      testWidgets('settings', (tester) async {
        final h = await open(tester, AppRoutes.settings);
        await tester.expectReachable(
          find.text(h.l10n.shellDeleteAccount),
          look,
        );
      });

      testWidgets('the profile', (tester) async {
        await open(tester, AppRoutes.settingsProfile);
        await tester.expectReachable(find.byType(TextField).first, look);
        await tester.expectReachable(find.byType(TTButton).last, look);
      });

      testWidgets('a password, with mistakes', (tester) async {
        await open(tester, AppRoutes.settingsPassword);
        final button = find.byType(TTButton).last;
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
        await tester.expectReachable(find.byType(TextField).first, look);
        await tester.expectReachable(button, look);
      });

      testWidgets('deleting the account, ready and blocked', (tester) async {
        await open(tester, AppRoutes.settingsDeleteAccount, blocked: true);
        await tester.expectReachable(find.byType(TTButton).last, look);
        await tester.pumpWidget(const SizedBox());

        final h = await open(tester, AppRoutes.settingsDeleteAccount);
        await tester.expectReachable(find.byType(TTButton).last, look);
        await tester.enterText(find.byType(TextField).first, 'secret');
        await tester.enterText(
          find.byType(TextField).last,
          h.l10n.stgDeleteWord,
        );
        await tester.pumpAndSettle();
        await tester.expectReachable(find.byType(TTButton).last, look);
      });
    });
  }

  for (final path in [
    AppRoutes.settingsPassword,
    AppRoutes.settingsProfile,
    AppRoutes.settingsDeleteAccount,
  ]) {
    testWidgets('$path: Tab goes from the top down', (tester) async {
      await SettingsHarness().pump(tester, path, size: const Size(412, 1400));
      await tester.expectTabFollowsReading(stops: 3);
    });
  }

  for (final theme in kThemeMatrix) {
    testWidgets('mistakes and an open way out in ${theme.name}', (
      tester,
    ) async {
      for (final path in [
        AppRoutes.settingsPassword,
        AppRoutes.settingsDeleteAccount,
      ]) {
        final h = SettingsHarness();
        await h.pump(
          tester,
          path,
          locale: theme.locale,
          brightness: theme.brightness,
          size: const Size(412, 1400),
        );
        if (path == AppRoutes.settingsPassword) {
          await tester.tap(find.byType(TTButton).last);
        } else {
          await tester.enterText(find.byType(TextField).first, 'secret');
          await tester.enterText(
            find.byType(TextField).last,
            h.l10n.stgDeleteWord,
          );
        }
        await tester.pumpAndSettle();
        expectNoLayoutErrors(tester);
        await expectMeetsA11yGuidelines(tester);
        await tester.pumpWidget(const SizedBox());
      }
    });
  }
}
