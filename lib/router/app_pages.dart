import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransition, CupertinoRouteTransitionMixin;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:teamtasks/router/auth_curtain.dart';
import 'package:teamtasks/router/motion.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// A page over the shell or over another page.
///
/// - On compact widths a shared axis: the page slides in from the end edge,
///   the one below it slides out towards the start edge. iOS and macOS use the
///   platform's own transition for that.
/// - On wider windows, where a slide would cross half a desk, a quick fade.
/// - With reduced motion a short fade everywhere.
///
/// The back gesture of iOS and the predictive back of Android work with each.
Page<void> pushPage(BuildContext context, GoRouterState state, Widget child) =>
    PushedPage<void>(
      key: state.pageKey,
      name: state.matchedLocation,
      child: child,
    );

/// See [pushPage]. The width and the motion setting are read while the page
/// moves, not when it is made: another kind of page for another width would be
/// another route, and turning the phone would lose what was typed.
class PushedPage<T> extends Page<T> {
  const PushedPage({required this.child, super.key, super.name});

  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) =>
      switch (Theme.of(context).platform) {
        TargetPlatform.iOS ||
        TargetPlatform.macOS when !kIsWeb => _CupertinoPushedRoute<T>(this),
        _ => _PushedRoute<T>(this),
      };
}

enum _Move {
  sharedAxis,
  fade,
  reducedFade;

  static _Move of(BuildContext context) {
    if (AppMotion.reduced(context)) return reducedFade;
    return context.windowClass == WindowClass.compact ? sharedAxis : fade;
  }
}

/// Keeps the durations in step with the window; the controller is made only
/// once.
mixin _TimedRoute<T> on PageRoute<T> {
  Duration _enter(_Move move);
  Duration _exit(_Move move);

  _Move get _move => _Move.of(navigator!.context);

  @override
  Duration get transitionDuration => _enter(_move);

  @override
  Duration get reverseTransitionDuration => _exit(_move);

  @override
  bool didPop(T? result) {
    controller?.reverseDuration = reverseTransitionDuration;
    return super.didPop(result);
  }
}

/// The iOS and macOS route. It is always built by the Cupertino transition,
/// which owns the back gesture; when the page should fade, that transition is
/// held still except while a finger moves the page.
class _CupertinoPushedRoute<T> extends PageRoute<T>
    with CupertinoRouteTransitionMixin<T>, _TimedRoute<T> {
  _CupertinoPushedRoute(PushedPage<T> page) : super(settings: page);

  @override
  Widget buildContent(BuildContext context) =>
      (settings as PushedPage<T>).child;

  @override
  String? get title => null;

  @override
  bool get maintainState => true;

  @override
  Duration _enter(_Move move) => switch (move) {
    _Move.sharedAxis => CupertinoRouteTransitionMixin.kTransitionDuration,
    _Move.fade => RouteMotion.fadeEnter,
    _Move.reducedFade => RouteMotion.reducedFade,
  };

  @override
  Duration _exit(_Move move) => switch (move) {
    // The curve of the platform covers most of the way in a third of it.
    _Move.sharedAxis => RouteMotion.cupertinoExit,
    _Move.fade => RouteMotion.fadeExit,
    _Move.reducedFade => RouteMotion.reducedFade,
  };

  @override
  DelegatedTransitionBuilder get delegatedTransition => _below;

  static Widget? _below(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    bool allowSnapshotting,
    Widget? child,
  ) => _Move.of(context) == _Move.sharedAxis
      ? CupertinoPageTransition.delegatedTransition(
          context,
          animation,
          secondaryAnimation,
          allowSnapshotting,
          child,
        )
      : child;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final follow =
        popGestureInProgress || _Move.of(context) == _Move.sharedAxis;
    return FadeTransition(
      opacity: follow ? kAlwaysCompleteAnimation : animation,
      child: CupertinoRouteTransitionMixin.buildPageTransitions<T>(
        this,
        context,
        follow ? animation : kAlwaysCompleteAnimation,
        follow ? secondaryAnimation : kAlwaysDismissedAnimation,
        child,
      ),
    );
  }
}

/// The route of every other platform. Android's predictive back moves the page
/// while the user drags; at other times that transition is held still and the
/// page moves by [_Move].
class _PushedRoute<T> extends PageRoute<T> with _TimedRoute<T> {
  _PushedRoute(PushedPage<T> page) : super(settings: page);

  static const _predictiveBack = PredictiveBackPageTransitionsBuilder(
    allowSnapshotting: false,
    fallbackColor: Colors.transparent,
  );

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration _enter(_Move move) => switch (move) {
    _Move.sharedAxis => RouteMotion.axisEnter,
    _Move.fade => RouteMotion.fadeEnter,
    _Move.reducedFade => RouteMotion.reducedFade,
  };

  @override
  Duration _exit(_Move move) => switch (move) {
    _Move.sharedAxis => RouteMotion.axisExit,
    _Move.fade => RouteMotion.fadeExit,
    _Move.reducedFade => RouteMotion.reducedFade,
  };

  @override
  DelegatedTransitionBuilder get delegatedTransition => _below;

  /// Moves the page under this one, whatever kind of route it has.
  static Widget? _below(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    bool allowSnapshotting,
    Widget? child,
  ) {
    // A dragged page shows the one below as it will be.
    final moves =
        _Move.of(context) == _Move.sharedAxis &&
        !Navigator.of(context).userGestureInProgress;
    return ColoredBox(
      // The page above is not opaque yet when this one has faded out.
      color: secondaryAnimation.isDismissed
          ? Colors.transparent
          : context.colors.canvas,
      child: _AxisTransition(
        animation: moves ? secondaryAnimation : kAlwaysDismissedAnimation,
        opacity: RouteMotion.axisFadeOut,
        travel: -RouteMotion.axisTravel,
        entering: false,
        child: child!,
      ),
    );
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => Semantics(
    scopesRoute: true,
    explicitChildNodes: true,
    child: (settings as PushedPage<T>).child,
  );

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final move = _Move.of(context);
    final dragged = popGestureInProgress;
    final page = _predictiveBack.buildTransitions<T>(
      this,
      context,
      dragged ? animation : kAlwaysCompleteAnimation,
      kAlwaysDismissedAnimation,
      child,
    );
    return _below(
      context,
      animation,
      secondaryAnimation,
      allowSnapshotting,
      _AxisTransition(
        animation: dragged ? kAlwaysCompleteAnimation : animation,
        opacity: move == _Move.sharedAxis
            ? RouteMotion.axisFadeIn
            : Curves.linear,
        travel: move == _Move.sharedAxis ? RouteMotion.axisTravel : 0,
        entering: true,
        child: page,
      ),
    )!;
  }
}

/// Fades [child] and shifts it along the reading direction by [travel] dp:
/// from there to its place when [entering], from its place to there otherwise.
class _AxisTransition extends StatelessWidget {
  const _AxisTransition({
    required this.animation,
    required this.opacity,
    required this.travel,
    required this.entering,
    required this.child,
  });

  final Animation<double> animation;
  final Curve opacity;
  final double travel;
  final bool entering;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sign = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    return FadeTransition(
      opacity: animation.drive(
        Tween<double>(
          begin: entering ? 0 : 1,
          end: entering ? 1 : 0,
        ).chain(CurveTween(curve: opacity)),
      ),
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final t = RouteMotion.axisCurve.transform(animation.value);
          return Transform.translate(
            offset: Offset(sign * travel * (entering ? 1 - t : t), 0),
            child: child,
          );
        },
        child: child,
      ),
    );
  }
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
  final bool reduce = AppMotion.reduced(context);
  final Duration duration = AuthCurtain.isCovered
      ? Duration.zero
      : (reduce ? RouteMotion.reducedFade : RouteMotion.rootEnter);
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
