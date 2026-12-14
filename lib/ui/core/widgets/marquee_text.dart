import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Smoothly scrolls overflowing single-line text in the ambient
/// [Directionality] while honoring [MediaQuery.textScalerOf] and
/// [MediaQuery.disableAnimationsOf].
class MarqueeText extends StatefulWidget {
  const MarqueeText({
    super.key,
    required this.text,
    required this.style,
    this.gap = 24,
    this.scrollDuration = const Duration(seconds: 8),
    this.pauseDuration = const Duration(seconds: 4),
  });

  final String text;
  final TextStyle style;
  final double gap;
  final Duration scrollDuration;
  final Duration pauseDuration;

  @override
  State<MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<MarqueeText>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late final AnimationController _animController = AnimationController(
    vsync: this,
    duration: widget.scrollDuration,
  )..addListener(_onTick);

  Timer? _pauseTimer;
  double _textWidth = 0;
  double _boxWidth = 0;
  int _cycleToken = 0;
  bool _running = false;

  bool get _shouldScroll => _textWidth > _boxWidth && _boxWidth > 0;

  void _onTick() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final target = (_animController.value * (_textWidth + widget.gap)).clamp(
      0.0,
      maxScroll,
    );
    _scrollController.jumpTo(target);
  }

  void _resetCycle() {
    _cycleToken++;
    _pauseTimer?.cancel();
    _pauseTimer = null;
    _running = false;
    _animController.stop();
    _animController.value = 0;
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  @override
  void didUpdateWidget(covariant MarqueeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollDuration != widget.scrollDuration) {
      _animController.duration = widget.scrollDuration;
    }
    if (oldWidget.text != widget.text || oldWidget.style != widget.style) {
      _resetCycle();
    }
  }

  @override
  void dispose() {
    _cycleToken++;
    _pauseTimer?.cancel();
    _animController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  double _measureText(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: widget.style),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    return painter.width;
  }

  void _scheduleCycleIfNeeded() {
    if (_running || !_shouldScroll || !mounted) return;
    _running = true;
    final token = _cycleToken;
    unawaited(_runOnce(token));
  }

  Future<void> _runOnce(int token) async {
    while (mounted && _running && token == _cycleToken && _shouldScroll) {
      try {
        await _animController.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted || token != _cycleToken) return;

      final completer = Completer<void>();
      _pauseTimer?.cancel();
      _pauseTimer = Timer(widget.pauseDuration, () {
        if (!completer.isCompleted) completer.complete();
      });
      await completer.future;
      if (!mounted || token != _cycleToken) return;

      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    }
    if (token == _cycleToken) _running = false;
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      if (_running) _resetCycle();
      return Text(
        widget.text,
        style: widget.style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    _textWidth = _measureText(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        _boxWidth = constraints.maxWidth;
        if (_shouldScroll) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _scheduleCycleIfNeeded();
          });
        } else if (_running) {
          _resetCycle();
        }

        if (!_shouldScroll) {
          return Text(
            widget.text,
            style: widget.style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
        }

        return ClipRect(
          child: SingleChildScrollView(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            child: Row(
              children: [
                Text(widget.text, style: widget.style, softWrap: false),
                SizedBox(width: widget.gap),
                Text(widget.text, style: widget.style, softWrap: false),
              ],
            ),
          ),
        );
      },
    );
  }
}
