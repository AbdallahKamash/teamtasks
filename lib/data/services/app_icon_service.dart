import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_icon_service.g.dart';

/// The home screen icons a person can choose between.
enum AppIconStyle { light, dark }

/// Reads and changes the app's icon on the home screen.
///
/// Only Android has this. An Android launcher draws an icon once and keeps it,
/// so it cannot follow dark mode by itself; iOS swaps the icon itself. The
/// other end of the channel is `MainActivity.kt`.
class AppIconService {
  const AppIconService({
    MethodChannel channel = const MethodChannel('teamtasks/app_icon'),
  }) : _channel = channel;

  final MethodChannel _channel;

  /// The icon in use, or null where the icon cannot be chosen.
  Future<AppIconStyle?> current() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      final id = await _channel.invokeMethod<String>('get');
      return AppIconStyle.values.asNameMap()[id];
    } on MissingPluginException {
      return null; // An Android build without the native side (tests).
    } on PlatformException {
      return null;
    }
  }

  /// Android closes the app as the icon changes: the entry it was opened from
  /// is switched off. Throws a [PlatformException] when the system refuses.
  Future<void> choose(AppIconStyle style) =>
      _channel.invokeMethod<void>('set', style.name);
}

@Riverpod(keepAlive: true)
AppIconService appIconService(Ref ref) => const AppIconService();
