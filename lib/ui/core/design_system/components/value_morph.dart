import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// Draws [value], and moves to a new one through everything in between. The
/// first value never moves.
///
/// Under reduced motion the old picture fades into the new one instead.
class ValueMorph<T extends Object> extends StatefulWidget {
  const ValueMorph({
    super.key,
    required this.value,
    required this.lerp,
    required this.builder,
    this.animate = true,
    this.onChangeEnd,
  });

  final T value;
  final T Function(T a, T b, double t) lerp;

  /// Must give the same size for every value.
  final Widget Function(BuildContext context, T value) builder;

  /// Whether a change is shown at all, or at once.
  final bool animate;

  /// Called when a change has been shown in full. Not for a change that
  /// another one interrupts.
  final VoidCallback? onChangeEnd;

  @override
  State<ValueMorph<T>> createState() => _ValueMorphState<T>();
}

class _ValueMorphState<T extends Object> extends State<ValueMorph<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: 1,
  );
  late T _from = widget.value;
  late T _to = widget.value;
  bool _fades = false;

  T get _shown => _fades || _controller.value == 1
      ? _to
      : widget.lerp(
          _from,
          _to,
          AppMotion.standard.transform(_controller.value),
        );

  @override
  void didUpdateWidget(ValueMorph<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value == _to) return;
    _from = _shown;
    _to = widget.value;
    if (!widget.animate) {
      _controller.value = 1;
      widget.onChangeEnd?.call();
      return;
    }
    _fades = AppMotion.reduced(context);
    _controller.duration = _fades ? AppMotion.fast : AppMotion.base;
    _controller.forward(from: 0).then((_) {
      if (mounted) widget.onChangeEnd?.call();
    }).ignore();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final picture = widget.builder(context, _shown);
        if (!_fades || _controller.value == 1) return picture;
        return Stack(
          children: [
            Opacity(
              opacity: 1 - _controller.value,
              child: widget.builder(context, _from),
            ),
            Opacity(opacity: _controller.value, child: picture),
          ],
        );
      },
    ),
  );
}
