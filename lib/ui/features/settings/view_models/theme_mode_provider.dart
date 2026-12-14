import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';

part 'theme_mode_provider.g.dart';

/// Persisted user preference for Light / Dark / System theme mode.
@Riverpod(keepAlive: true)
class AppThemeMode extends _$AppThemeMode {
  @override
  ThemeMode build() {
    final raw = ref
        .read(sharedPreferencesProvider)
        .getString(SharedPrefKeys.themeMode);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final serialized = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    try {
      await ref
          .read(sharedPreferencesProvider)
          .setString(SharedPrefKeys.themeMode, serialized);
    } catch (_) {}
  }
}
