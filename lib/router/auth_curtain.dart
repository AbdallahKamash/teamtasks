import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:teamtasks/router/motion.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

enum CurtainReveal { enterApp, exitApp }

abstract final class AuthCurtain {
  static _AuthCurtainHostState? _host;

  static bool get isCovered => _host?._c.isCompleted ?? false;

  static Future<void> cover() => _host?._cover() ?? Future<void>.value();

  static Future<void> reveal(CurtainReveal kind) =>
      _host?._reveal(kind) ?? Future<void>.value();
}

class AuthCurtainHost extends StatefulWidget {
  const AuthCurtainHost({super.key, required this.child});

  final Widget child;

  @override
  State<AuthCurtainHost> createState() => _AuthCurtainHostState();
}

class _AuthCurtainHostState extends State<AuthCurtainHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: RouteMotion.curtainCover,
    reverseDuration: RouteMotion.curtainReveal,
  );
  bool _blocking = false;
  bool _spinner = false;
  double _scaleFrom = 1.0;
  Timer? _spinnerTimer;

  bool get _reduce => AppMotion.reduced(context);

  @override
  void initState() {
    super.initState();
    AuthCurtain._host = this;
  }

  @override
  void dispose() {
    if (identical(AuthCurtain._host, this)) AuthCurtain._host = null;
    _spinnerTimer?.cancel();
    _c.dispose();
    super.dispose();
  }

  Future<void> _cover() async {
    _spinnerTimer?.cancel();
    setState(() {
      _blocking = true;
      _scaleFrom = 1.0;
    });
    _spinnerTimer = Timer(RouteMotion.curtainSpinnerDelay, () {
      if (mounted && _blocking) setState(() => _spinner = true);
    });
    if (_reduce) {
      _c.value = 1;
      return;
    }
    try {
      await _c.animateTo(1, curve: RouteMotion.curtainCoverCurve).orCancel;
    } on TickerCanceled {
      // Host disposed mid-cover.
    }
  }

  Future<void> _reveal(CurtainReveal kind) async {
    _spinnerTimer?.cancel();
    setState(() {
      _spinner = false;
      _scaleFrom = kind == CurtainReveal.enterApp
          ? RouteMotion.enterScaleFrom
          : RouteMotion.exitScaleFrom;
    });
    if (_reduce) {
      _c.value = 0;
    } else {
      try {
        await _c.animateBack(0, curve: RouteMotion.curtainRevealCurve).orCancel;
      } on TickerCanceled {
        return;
      }
    }
    if (mounted) {
      setState(() {
        _blocking = false;
        _scaleFrom = 1.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final Widget curtain = IgnorePointer(
      ignoring: !_blocking,
      child: AbsorbPointer(
        child: BlockSemantics(
          blocking: _blocking,
          child: FadeTransition(
            opacity: _c,
            child: ColoredBox(
              color: theme.scaffoldBackgroundColor,
              child: _spinner
                  ? const Center(child: CircularProgressIndicator.adaptive())
                  : const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        ScaleTransition(
          scale: _c.drive(Tween<double>(begin: 1.0, end: _scaleFrom)),
          child: widget.child,
        ),
        AnimatedBuilder(
          animation: _c,
          builder: (context, child) =>
              Offstage(offstage: _c.isDismissed && !_blocking, child: child),
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: isDark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark,
            child: curtain,
          ),
        ),
      ],
    );
  }
}
