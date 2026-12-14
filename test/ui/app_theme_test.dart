import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/main.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/settings/view_models/theme_mode_provider.dart';

void main() {
  group('AppTheme & AppThemeMode', () {
    test(
      'light and dark themes configure semantic, selection, sheet, and scrollbar tokens',
      () {
        final light = AppTheme.light;
        final dark = AppTheme.dark;

        expect(light.brightness, Brightness.light);
        expect(dark.brightness, Brightness.dark);
        expect(light.extension<AppSemanticColors>(), AppSemanticColors.light);
        expect(dark.extension<AppSemanticColors>(), AppSemanticColors.dark);
        expect(light.splashFactory, isNot(NoSplash.splashFactory));
        expect(dark.splashFactory, isNot(NoSplash.splashFactory));
        expect(light.textSelectionTheme.cursorColor, light.colorScheme.primary);
        expect(dark.textSelectionTheme.cursorColor, dark.colorScheme.primary);
        expect(light.bottomSheetTheme.showDragHandle, isTrue);
        expect(dark.bottomSheetTheme.showDragHandle, isTrue);
        expect(
          light.scrollbarTheme.radius,
          const Radius.circular(AppRadii.pill),
        );
        expect(AppTheme.fontFamilyForLocale(const Locale('ar')), 'Alexandria');
        expect(AppTheme.fontFamilyForLocale(const Locale('en')), 'Poppins');
        expect(
          AppTheme.lightFor(
            const Locale('en'),
          ).textTheme.bodyMedium?.fontFamily,
          'Poppins',
        );
        expect(
          AppTheme.darkFor(
            const Locale('en'),
          ).appBarTheme.titleTextStyle?.fontFamily,
          'Poppins',
        );
      },
    );

    testWidgets(
      'buildFriendlyErrorWidget renders Arabic fallback without throwing',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: kAppLocalizationDelegates,
            theme: AppTheme.light,
            home: buildFriendlyErrorWidget(
              FlutterErrorDetails(exception: StateError('boom')),
            ),
          ),
        );
        expect(find.text('تعذّر عرض هذا الجزء'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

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
