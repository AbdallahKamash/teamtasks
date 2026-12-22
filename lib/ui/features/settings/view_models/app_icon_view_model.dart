import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/services/app_icon_service.dart';

part 'app_icon_view_model.g.dart';

/// The home screen icon in use. Null where it cannot be chosen, and Settings
/// then leaves the choice out.
@riverpod
class AppIconViewModel extends _$AppIconViewModel {
  @override
  Future<AppIconStyle?> build() => ref.watch(appIconServiceProvider).current();

  /// Whether the icon is now [style]. Shows the new choice at once and goes
  /// back to the old one when the system refuses.
  Future<bool> choose(AppIconStyle style) async {
    final before = state.value;
    if (before == null) return false;
    if (before == style) return true;
    state = AsyncData(style);
    try {
      await ref.read(appIconServiceProvider).choose(style);
      return true;
    } on PlatformException {
      if (ref.mounted) state = AsyncData(before);
      return false;
    } on MissingPluginException {
      if (ref.mounted) state = AsyncData(before);
      return false;
    }
  }
}
