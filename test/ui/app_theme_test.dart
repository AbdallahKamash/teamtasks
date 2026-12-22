import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/main.dart';
import 'package:teamtasks/ui/core/design_system/theme/app_theme.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/settings/view_models/theme_mode_provider.dart';

void main() {
  group('AppTheme & AppThemeMode', () {
    const arabic = Locale('ar');
    for (final (name, theme, colors) in [
      ('light', AppTheme.light(arabic), AppColors.light),
      ('dark', AppTheme.dark(arabic), AppColors.dark),
    ]) {
      group(name, () {
        test('carries the colour and type tokens', () {
          expect(theme.extension<AppColors>(), same(colors));
          expect(theme.extension<AppType>(), isNotNull);
        });

        test('primary is ink and signal is only the error colour', () {
          final scheme = theme.colorScheme;
          expect(scheme.primary, colors.textPrimary);
          expect(scheme.onPrimary, colors.canvas);
          expect(scheme.error, colors.signal);
          expect(scheme.outline, colors.lineStrong);
          expect(scheme.outlineVariant, colors.line);
          for (final role in [
            scheme.primaryContainer,
            scheme.secondary,
            scheme.secondaryContainer,
            scheme.tertiary,
            scheme.tertiaryContainer,
            scheme.surfaceTint,
          ]) {
            expect(role, isNot(colors.signal));
          }
        });

        test('nothing is raised at rest', () {
          expect(theme.appBarTheme.elevation, 0);
          expect(theme.appBarTheme.scrolledUnderElevation, 0);
          expect(theme.cardTheme.elevation, 0);
          expect(theme.floatingActionButtonTheme.elevation, 0);
          expect(theme.navigationBarTheme.elevation, 0);
          expect(
            theme.filledButtonTheme.style!.elevation!.resolve(const {}),
            0,
          );
        });

        test('app bar is start-aligned and sets the system bar icons', () {
          expect(theme.appBarTheme.centerTitle, isFalse);
          final overlay = theme.appBarTheme.systemOverlayStyle!;
          final icons = theme.brightness == Brightness.dark
              ? Brightness.light
              : Brightness.dark;
          expect(overlay.statusBarIconBrightness, icons);
          expect(overlay.systemNavigationBarIconBrightness, icons);
          expect(overlay.statusBarBrightness, theme.brightness);
        });

        test('selection, sheet and scrollbar come from the tokens', () {
          expect(theme.textSelectionTheme.cursorColor, colors.textPrimary);
          expect(theme.bottomSheetTheme.showDragHandle, isTrue);
          expect(theme.bottomSheetTheme.modalBarrierColor, colors.scrim);
          expect(
            theme.scrollbarTheme.radius,
            const Radius.circular(AppShape.pill),
          );
        });

        test('buttons draw a focus ring', () {
          for (final style in [
            theme.filledButtonTheme.style!,
            theme.outlinedButtonTheme.style!,
            theme.textButtonTheme.style!,
            theme.iconButtonTheme.style!,
          ]) {
            final ring = style.side!.resolve({WidgetState.focused})!;
            expect(ring.color, colors.focus);
            expect(ring.width, 2);
            // Starts 2 dp outside the control's edge.
            expect(ring.strokeInset, -2);
          }
        });
      });
    }

    testWidgets('a selected chip label is legible on its ink fill', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(const Locale('ar')),
          home: Scaffold(
            body: Column(
              children: [
                FilterChip(
                  label: const Text('on'),
                  selected: true,
                  onSelected: (_) {},
                ),
                FilterChip(label: const Text('off'), onSelected: (_) {}),
              ],
            ),
          ),
        ),
      );
      Color? labelColor(String text) =>
          DefaultTextStyle.of(tester.element(find.text(text))).style.color;
      expect(labelColor('on'), AppColors.light.canvas);
      expect(labelColor('off'), AppColors.light.textPrimary);
    });

    test('each locale gets its own type metrics', () {
      final ar = AppTheme.light(const Locale('ar')).textTheme;
      final en = AppTheme.light(const Locale('en')).textTheme;
      expect(ar.bodyMedium!.fontSize, 16);
      expect(en.bodyMedium!.fontSize, 15);
      expect(ar.bodyMedium!.fontFamily, AppFonts.arabic);
      expect(en.bodyMedium!.fontFamily, AppFonts.latin);
    });

    testWidgets(
      'buildFriendlyErrorWidget renders Arabic fallback without throwing',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: kAppLocalizationDelegates,
            theme: AppTheme.light(const Locale('ar')),
            home: buildFriendlyErrorWidget(
              FlutterErrorDetails(exception: StateError('boom')),
            ),
          ),
        );
        expect(find.text('تعذّر عرض هذا الجزء'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('a failed start says so and can be tried again', (
      tester,
    ) async {
      var attempts = 0;
      await tester.pumpWidget(
        StartupFailureApp(
          start: () async {
            attempts++;
            return null;
          },
        ),
      );
      await tester.pumpAndSettle();
      final l10n = lookupAppLocalizations(AppLocalePreference.system.resolve());
      expect(find.text(l10n.acctStartupFailedTitle), findsOneWidget);
      expect(find.text(l10n.acctStartupFailedMessage), findsOneWidget);

      await tester.tap(find.text(l10n.acctStartupRetryButton));
      await tester.pumpAndSettle();
      expect(attempts, 1);
      // Still failing: the screen stays and the button works again.
      await tester.tap(find.text(l10n.acctStartupRetryButton));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(tester.takeException(), isNull);
    });

    test(
      'AppLocaleMode loads and persists AppLocalePreference via SharedPreferences',
      () async {
        SharedPreferences.setMockInitialValues({
          SharedPrefKeys.localeMode: 'en',
        });
        final prefs = await SharedPreferences.getInstance();

        final container = ProviderContainer.test(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);

        expect(
          container.read(appLocaleModeProvider),
          AppLocalePreference.english,
        );
        expect(container.read(effectiveLocaleProvider), const Locale('en'));

        await container
            .read(appLocaleModeProvider.notifier)
            .setLocaleMode(AppLocalePreference.arabic);

        expect(
          container.read(appLocaleModeProvider),
          AppLocalePreference.arabic,
        );
        expect(container.read(effectiveLocaleProvider), const Locale('ar'));
        expect(prefs.getString(SharedPrefKeys.localeMode), 'ar');
      },
    );

    test(
      'AppThemeMode loads and persists ThemeMode via SharedPreferences',
      () async {
        SharedPreferences.setMockInitialValues({
          SharedPrefKeys.themeMode: 'dark',
        });
        final prefs = await SharedPreferences.getInstance();

        final container = ProviderContainer.test(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);

        expect(container.read(appThemeModeProvider), ThemeMode.dark);

        await container
            .read(appThemeModeProvider.notifier)
            .setThemeMode(ThemeMode.light);

        expect(container.read(appThemeModeProvider), ThemeMode.light);
        expect(prefs.getString(SharedPrefKeys.themeMode), 'light');
      },
    );
  });
}
