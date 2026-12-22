import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

/// The app's haptic vocabulary.
///
/// | Call          | Meaning                    | Used by                       |
/// |---------------|----------------------------|-------------------------------|
/// | [selection]   | a control took the touch   | buttons, rows, chips, tabs,   |
/// |               | or a choice changed        | segments, switch, checkbox,   |
/// |               |                            | radio, menu items, a swipe    |
/// |               |                            | that is ready to run, a       |
/// |               |                            | `StatusGlyph` that asks for it|
/// | [light]       | a form was turned down     | a submit with invalid fields  |
/// | [medium]      | something was made         | a new task, a new workspace   |
/// | [success]     | it worked                  | `TTSnackbar.success`          |
/// | [warning]     | this cannot be taken back  | confirming a destructive      |
/// |               |                            | `showTTConfirm`               |
/// | [error]       | it did not work            | `TTSnackbar.error`            |
///
/// One gesture gives one haptic. A control that calls back through [around]
/// leaves it to the callback when that gives one of its own. Changes nobody
/// touched the screen for, such as a value arriving from the server, give none.
///
/// Every call is safe anywhere: it does nothing on the web, and nothing when
/// the platform has no such feedback. The platform follows the user's settings.
abstract final class AppHaptics {
  /// How many were asked for, to tell whether a callback gave one.
  static int _given = 0;

  static Future<void> selection() => _give(HapticFeedback.selectionClick);

  static Future<void> light() => _give(HapticFeedback.lightImpact);

  static Future<void> medium() => _give(HapticFeedback.mediumImpact);

  static Future<void> success() => _give(HapticFeedback.successNotification);

  static Future<void> warning() => _give(HapticFeedback.warningNotification);

  static Future<void> error() => _give(HapticFeedback.errorNotification);

  /// Runs [action] for a touch, with [selection] unless it gives a haptic of
  /// its own right away.
  static void around(void Function() action) {
    final before = _given;
    try {
      action();
    } finally {
      if (_given == before) unawaited(selection());
    }
  }

  static Future<void> _give(Future<void> Function() feedback) async {
    _given++;
    if (kIsWeb) return;
    try {
      await feedback();
    } catch (_) {
      // Feedback only: there is nothing to tell the user or to do about it.
    }
  }
}
