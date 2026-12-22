import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPage;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:teamtasks/router/auth_curtain.dart';
import 'package:teamtasks/router/motion.dart';

bool _isCupertino(BuildContext context) {
  if (kIsWeb) return false;
  final TargetPlatform p = Theme.of(context).platform;
  return p == TargetPlatform.iOS || p == TargetPlatform.macOS;
}

bool _isDesktopOrWeb(BuildContext context) {
  if (kIsWeb) return true;
  final TargetPlatform p = Theme.of(context).platform;
  return p == TargetPlatform.windows || p == TargetPlatform.linux;
}

/// Standard hierarchical page:
/// - iOS / macOS: native Cupertino push (parallax, dim, edge swipe-back)
/// - Android: Material page transition (Zoom)
/// - Web / Desktop: crisp fade-through transition (honoring reduced motion)
Page<void> pushPage(BuildContext context, GoRouterState state, Widget child) {
  if (_isCupertino(context)) {
    return CupertinoPage<void>(
      key: state.pageKey,
      name: state.matchedLocation,
      child: child,
    );
  }
  if (_isDesktopOrWeb(context)) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final duration = reduce ? Duration.zero : RouteMotion.desktopPage;
    return CustomTransitionPage<void>(
      key: state.pageKey,
      name: state.matchedLocation,
      child: child,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (reduce) return child;
        return FadeTransition(
          opacity: animation.drive(CurveTween(curve: Curves.easeOutCubic)),
          child: ScaleTransition(
            scale: animation.drive(
              Tween<double>(
                begin: 0.985,
                end: 1.0,
              ).chain(CurveTween(curve: Curves.easeOutCubic)),
            ),
            child: child,
          ),
        );
      },
    );
  }
  return MaterialPage<void>(
    key: state.pageKey,
    name: state.matchedLocation,
    child: child,
  );
}

enum RootEntrance { forward, backward }

/// Auth-boundary root ('/', '/home', '/verify'). Opaque backdrop from the
/// first frame; content fades + scales in. Zero duration while the curtain
/// covers the screen (orchestrated swaps).
Page<void> rootPage(
  BuildContext context,
  GoRouterState state,
  Widget child, {
  required RootEntrance entrance,
  Color? backdrop,
}) {
  final Color resolvedBackdrop =
      backdrop ?? Theme.of(context).scaffoldBackgroundColor;
  final bool reduce = MediaQuery.disableAnimationsOf(context);
  final Duration duration = AuthCurtain.isCovered
      ? Duration.zero
      : (reduce ? RouteMotion.rootEnterReduced : RouteMotion.rootEnter);
  final double scaleFrom = reduce
      ? 1.0
      : (entrance == RootEntrance.forward
            ? RouteMotion.enterScaleFrom
            : RouteMotion.exitScaleFrom);
  return CustomTransitionPage<void>(
    key: state.pageKey,
    name: state.matchedLocation,
    child: child,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return ColoredBox(
        color: resolvedBackdrop,
        child: FadeTransition(
          opacity: animation.drive(CurveTween(curve: RouteMotion.rootFade)),
          child: ScaleTransition(
            scale: animation.drive(
              Tween<double>(
                begin: scaleFrom,
                end: 1.0,
              ).chain(CurveTween(curve: RouteMotion.rootScale)),
            ),
            child: child,
          ),
        ),
      );
    },
  );
}
