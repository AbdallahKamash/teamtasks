import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// Timings of the route, curtain and tab transitions. Design-system motion
/// tokens are in `AppMotion`.
abstract final class RouteMotion {
  static const Duration rootEnter = Duration(milliseconds: 340);
  static const Curve rootFade = Interval(0.0, 0.65, curve: Curves.easeOut);
  static const Curve rootScale = Curves.easeOutCubic;
  static const double enterScaleFrom = 0.96;
  static const double exitScaleFrom = 1.04;

  static const Duration curtainCover = Duration(milliseconds: 160);
  static const Curve curtainCoverCurve = Curves.easeOutCubic;
  static const Duration curtainReveal = Duration(milliseconds: 280);
  static const Curve curtainRevealCurve = Curves.easeOutCubic;
  static const Duration curtainSpinnerDelay = Duration(milliseconds: 400);
  static const Duration settleTimeout = Duration(milliseconds: 800);

  static const Duration tabSwitch = Duration(milliseconds: 220);
  static const Curve tabOut = Interval(0.0, 0.35, curve: Curves.easeInCubic);
  static const Curve tabIn = Interval(0.35, 1.0, curve: Curves.easeOutCubic);
  static const double tabScaleFrom = 0.98;

  // A page pushed over the shell. Going back is quicker than going there.
  static const Duration axisEnter = AppMotion.slow;
  static const Duration axisExit = AppMotion.base;
  static const Duration cupertinoExit = Duration(milliseconds: 380);
  static const Curve axisCurve = AppMotion.standard;

  /// How far the two pages travel, in dp.
  static const double axisTravel = 30;

  /// The old page is gone before the new one shows, so that their texts are
  /// never on top of each other.
  static const Curve axisFadeOut = Interval(0, 0.3, curve: AppMotion.exit);
  static const Curve axisFadeIn = Interval(0.3, 1, curve: AppMotion.enter);

  static const Duration fadeEnter = AppMotion.base;
  static const Duration fadeExit = AppMotion.fast;

  /// What every transition becomes when the system asks for less motion.
  static const Duration reducedFade = AppMotion.fast;
}
