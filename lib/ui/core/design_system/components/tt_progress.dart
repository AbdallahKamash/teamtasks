import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// Determinate progress, from 0 to 1, in ink on a line-coloured track.
///
/// The bar fills from the start edge. The ring fills clockwise from 12 o'clock
/// in both directions, like the status dial.
class TTProgress extends StatelessWidget {
  /// A thin bar as wide as its parent.
  const TTProgress.bar({super.key, required this.value, this.semanticLabel})
    : _ringSize = null;

  /// A ring [size] in diameter.
  const TTProgress.ring({
    super.key,
    required this.value,
    double size = 16,
    this.semanticLabel,
  }) : _ringSize = size;

  /// Values outside 0 to 1 are clamped; NaN (0 of 0) counts as 0.
  final double value;

  /// What is progressing. The percentage is announced separately.
  final String? semanticLabel;

  final double? _ringSize;

  static const double _barHeight = 3;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final target = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    final ringSize = _ringSize;
    return Semantics(
      container: true,
      label: semanticLabel,
      // Rounded down, so 100% means finished.
      value: '${(target * 100 + 1e-9).floor()}%',
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: target),
        duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.base,
        curve: AppMotion.enter,
        builder: (context, shown, _) => ringSize == null
            ? SizedBox(
                height: _barHeight,
                width: double.infinity,
                child: ColoredBox(
                  color: colors.line,
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: shown,
                    child: ColoredBox(color: colors.textPrimary),
                  ),
                ),
              )
            : CustomPaint(
                size: Size.square(ringSize),
                painter: _RingPainter(
                  value: shown,
                  ink: colors.textPrimary,
                  track: colors.line,
                ),
              ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.value,
    required this.ink,
    required this.track,
  });

  final double value;
  final Color ink;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = math.max(2.0, size.shortestSide / 8);
    final face = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (size.shortestSide - stroke) / 2,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawOval(face, paint..color = track);
    if (value > 0) {
      canvas.drawArc(
        face,
        -math.pi / 2,
        value * 2 * math.pi,
        false,
        paint..color = ink,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.ink != ink ||
      oldDelegate.track != track;
}
