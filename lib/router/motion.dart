import 'package:material_ui/material_ui.dart';

/// Timings of the route, curtain and tab transitions. Design-system motion
/// tokens are in `AppMotion`.
abstract final class RouteMotion {
  static const Duration rootEnter = Duration(milliseconds: 340);
  static const Duration rootEnterReduced = Duration(milliseconds: 140);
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
  static const Duration desktopPage = Duration(milliseconds: 200);
  static const Curve tabOut = Interval(0.0, 0.35, curve: Curves.easeInCubic);
  static const Curve tabIn = Interval(0.35, 1.0, curve: Curves.easeOutCubic);
  static const double tabScaleFrom = 0.98;
}
