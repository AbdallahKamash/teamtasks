import 'package:material_ui/material_ui.dart';

/// Durations and curves. Exits run at [fast].
abstract final class AppMotion {
  /// Press, toggle, and every exit.
  static const Duration fast = Duration(milliseconds: 120);

  /// Enter, list insert, sheet, and a status glyph changing.
  static const Duration base = Duration(milliseconds: 200);

  /// Screen-level transition.
  static const Duration slow = Duration(milliseconds: 320);

  static const Curve standard = Curves.easeInOutCubicEmphasized;
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;

  /// Whether the system asks for less motion. iOS "Reduce Motion" sets only
  /// `reduceMotion`; Android's "Remove animations" sets `disableAnimations`.
  static bool reduced(BuildContext context) =>
      (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
      (MediaQuery.maybeReduceMotionOf(context) ?? false);

  /// [duration], or its reduced-motion replacement: [fast] for a transition
  /// (to be shown as a fade), zero for anything already that short.
  static Duration resolve(BuildContext context, Duration duration) {
    if (!reduced(context)) return duration;
    return duration > fast ? fast : Duration.zero;
  }
}
