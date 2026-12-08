import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/features/settings/view_models/theme_mode_provider.dart';

void main() {
  group('AppTheme & AppThemeMode', () {
    test('light and dark themes expose AppSemanticColors and enable splash', () {
      final light = AppTheme.light;
      final dark = AppTheme.dark;

      expect(light.brightness, Brightness.light);
      expect(dark.brightness, Brightness.dark);
      expect(light.extension<AppSemanticColors>(), AppSemanticColors.light);
      expect(dark.extension<AppSemanticColors>(), AppSemanticColors.dark);
      expect(light.splashFactory, isNot(NoSplash.splashFactory));
      expect(dark.splashFactory, isNot(NoSplash.splashFactory));
    });

    test('AppThemeMode loads and persists ThemeMode via SharedPreferences', () async {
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
    });
  });
}
