import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

/// Platform-safe tactile haptic feedback helpers for key interactive moments.
abstract final class AppHaptics {
  static Future<void> selection() async {
    if (kIsWeb) return;
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  static Future<void> light() async {
    if (kIsWeb) return;
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  static Future<void> medium() async {
    if (kIsWeb) return;
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }
}
