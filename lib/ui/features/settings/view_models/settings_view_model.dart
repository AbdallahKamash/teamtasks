import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/ui/features/settings/view_models/theme_mode_provider.dart';

part 'settings_view_model.g.dart';

@riverpod
class SettingsViewModel extends _$SettingsViewModel {
  @override
  ThemeMode build() => ref.watch(appThemeModeProvider);

  Future<void> setThemeMode(ThemeMode mode) =>
      ref.read(appThemeModeProvider.notifier).setThemeMode(mode);
}
