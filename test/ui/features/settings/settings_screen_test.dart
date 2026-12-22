import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/features/settings/app_version.dart';
import 'package:teamtasks/ui/features/settings/view_models/theme_mode_provider.dart';
import 'package:teamtasks/ui/features/settings/views/settings_screen.dart';

import '../../../helpers/pump_app.dart';
import 'settings_harness.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the theme changes at once and is remembered', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settings);
    expect(Theme.of(h.context(tester)).brightness, Brightness.light);

    await _tap(tester, find.text('Dark'));
    expect(h.container.read(appThemeModeProvider), ThemeMode.dark);
    expect(Theme.of(h.context(tester)).brightness, Brightness.dark);
    expect(h.prefs.getString(SharedPrefKeys.themeMode), 'dark');
  });

  testWidgets('the language and direction change at once', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settings);
    expect(Directionality.of(h.context(tester)), TextDirection.ltr);

    await _tap(tester, find.text('العربية'));
    expect(Directionality.of(h.context(tester)), TextDirection.rtl);
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(h.prefs.getString(SharedPrefKeys.localeMode), 'ar');

    await _tap(tester, find.text('English'));
    expect(Directionality.of(h.context(tester)), TextDirection.ltr);
  });

  testWidgets('neither the theme nor the language moves the page', (
    tester,
  ) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settings, size: const Size(412, 500));
    final scroll = find.byType(SingleChildScrollView).first;
    await tester.drag(scroll, const Offset(0, -260));
    await tester.pumpAndSettle();
    double offset() => tester
        .state<ScrollableState>(
          find.descendant(of: scroll, matching: find.byType(Scrollable)).first,
        )
        .position
        .pixels;
    final page = tester.state(find.byType(Scaffold));
    expect(offset(), greaterThan(100));

    for (final choice in [h.l10n.themeDark, h.l10n.languageArabic]) {
      await tester.ensureVisible(find.text(choice));
      await tester.pumpAndSettle();
      final before = offset();
      await tester.tap(find.text(choice));
      await tester.pumpAndSettle();
      expect(offset(), closeTo(before, 1), reason: choice);
      // The same page, not a new one in its place.
      expect(tester.state(find.byType(Scaffold)), same(page));
    }
  });

  testWidgets('shows who is signed in and the version', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settings, locale: kArabic);
    expect(find.text('Sara Ali'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('sara@studio.com')).textDirection,
      TextDirection.ltr,
    );
    expect(find.text(appVersionText), findsOneWidget);
  });

  testWidgets('works while the profile loads, and without one', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settings, loadProfile: false);
    await tester.pump();
    expect(find.byType(TTSkeletonGroup), findsOneWidget);
    expect(find.widgetWithText(TTButton, 'Sign out'), findsOneWidget);

    h.profile.addError(Exception('refused'));
    await tester.pumpAndSettle();
    expect(find.text('Sara Ali'), findsOneWidget);
  });

  testWidgets('rows open their screens', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settings);
    for (final (label, route) in [
      ('Sara Ali', AppRoutes.settingsProfile),
      ('Profile', AppRoutes.settingsProfile),
      ('Change password', AppRoutes.settingsPassword),
      ('Design gallery', AppRoutes.designGallery),
      ('Delete account', AppRoutes.settingsDeleteAccount),
    ]) {
      await _tap(tester, find.text(label));
      expect(h.location, route);
      h.router.pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('the licence page opens in the app theme', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settings);
    await tester.ensureVisible(find.text('Open-source licences'));
    await tester.tap(find.text('Open-source licences'));
    // It loads for ever in a test, so there is no settling.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('release builds have no design gallery', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settings);
    expect(find.text('Design gallery'), findsOneWidget);
    h.router.go(AppRoutes.workspace);
    await tester.pumpAndSettle();
    Navigator.of(h.context(tester))
        .push(
          MaterialPageRoute<void>(
            builder: (_) => const SettingsScreen(showDesignGallery: false),
          ),
        )
        .ignore();
    await tester.pumpAndSettle();
    expect(find.text('Open-source licences'), findsOneWidget);
    expect(find.text('Design gallery'), findsNothing);
  });

  group('signing out', () {
    final button = find.widgetWithText(TTButton, 'Sign out');

    testWidgets('goes straight through when all is synced', (tester) async {
      final h = SettingsHarness();
      await h.pump(tester, AppRoutes.settings);
      await _tap(tester, button);
      expect(h.transition.signOuts, 1);
    });

    testWidgets('asks first when changes would be lost', (tester) async {
      final h = SettingsHarness()..store.synced = false;
      await h.pump(tester, AppRoutes.settings);
      await _tap(tester, button);
      expect(h.transition.signOuts, 0);

      await _tap(tester, find.text('Cancel'));
      expect(h.transition.signOuts, 0);

      await _tap(tester, button);
      await _tap(tester, find.text('Sign out anyway'));
      expect(h.transition.signOuts, 1);
    });
  });
}
