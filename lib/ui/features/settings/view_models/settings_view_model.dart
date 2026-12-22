import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/session_providers.dart';
import 'package:teamtasks/ui/features/settings/view_models/theme_mode_provider.dart';

part 'settings_view_model.g.dart';

@riverpod
class SettingsViewModel extends _$SettingsViewModel {
  @override
  ThemeMode build() => ref.watch(appThemeModeProvider);

  Future<void> setThemeMode(ThemeMode mode) =>
      ref.read(appThemeModeProvider.notifier).setThemeMode(mode);

  /// Whether signing out now would lose changes. Gives queued changes a few
  /// seconds to reach the server first; answers at once when there are none.
  Future<bool> hasUnsyncedChanges() async =>
      !await ref.read(firestoreLocalStoreProvider).flush();
}
