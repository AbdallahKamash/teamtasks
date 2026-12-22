import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/value_morph.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';

/// What the dial shows, independent of colour.
///
/// Each value runs from 0 to 1, so a shape can also be a moment between two
/// statuses. [StatusGlyph.shapeOf] gives the resting shapes, and the painter
/// draws from nothing else.
@immutable
class DialShape {
  const DialShape({this.sweep = 0, this.tick = 0, this.slash = 0});

  /// How much of the dial is filled, clockwise from 12 o'clock.
  final double sweep;

  /// How much of the tick is drawn.
  final double tick;

  /// How much of the diagonal stroke is drawn, and how far the dial has turned
  /// from ink to signal.
  final double slash;

  static DialShape lerp(DialShape a, DialShape b, double t) => DialShape(
    sweep: lerpDouble(a.sweep, b.sweep, t)!,
    tick: lerpDouble(a.tick, b.tick, t)!,
    slash: lerpDouble(a.slash, b.slash, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is DialShape &&
      other.sweep == sweep &&
      other.tick == tick &&
      other.slash == slash;

  @override
  int get hashCode => Object.hash(sweep, tick, slash);

  @override
  String toString() => 'DialShape(sweep: $sweep, tick: $tick, slash: $slash)';
}

/// A task's status as a clock dial that fills up.
///
/// Drawn for 12 to 32 dp. The fill always runs clockwise from 12 o'clock: a
/// clock does not mirror, so the glyph is the same in both directions.
class StatusGlyph extends StatelessWidget {
  const StatusGlyph({
    super.key,
    required this.status,
    this.size = 16,
    this.animate = true,
    this.hapticOnChange = false,
    this.semanticLabel,
  });

  final TaskStatus status;

  /// Diameter of the dial.
  final double size;

  /// Whether the dial sweeps to a new [status]. When the system asks for
  /// reduced motion it fades instead.
  final bool animate;

  /// Whether a change is felt as well, once the dial has arrived. Leave it off
  /// where the action itself already gives a haptic.
  final bool hapticOnChange;

  /// Replaces the localised status name for screen readers. Pass an empty
  /// string when a visible label beside the glyph already says it.
  final String? semanticLabel;

  /// The shape [status] rests in.
  static DialShape shapeOf(TaskStatus status) => switch (status) {
    TaskStatus.assigned => const DialShape(),
    TaskStatus.submittedForReview => const DialShape(sweep: 0.25),
    TaskStatus.underReview => const DialShape(sweep: 0.5),
    TaskStatus.completed => const DialShape(sweep: 1, tick: 1),
    TaskStatus.rejected => const DialShape(slash: 1),
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dial = ValueMorph<DialShape>(
      value: shapeOf(status),
      lerp: DialShape.lerp,
      animate: animate,
      onChangeEnd: hapticOnChange ? AppHaptics.selection : null,
      builder: (context, shape) => CustomPaint(
        size: Size.square(size),
        painter: DialPainter(
          shape: shape,
          ink: colors.textPrimary,
          signal: colors.signal,
          paper: colors.canvas,
        ),
      ),
    );

    final label = semanticLabel ?? status.localizedLabel(context.l10n);
    if (label.isEmpty) return ExcludeSemantics(child: dial);
    // Not marked as an image: that would make the row it is in one, too.
    return Semantics(label: label, child: dial);
  }
}

/// Paints a [DialShape] in the shortest side of the canvas, centred.
class DialPainter extends CustomPainter {
  const DialPainter({
    required this.shape,
    required this.ink,
    required this.signal,
    required this.paper,
  });

  final DialShape shape;
  final Color ink;
  final Color signal;
  final Color paper;

  static const double _minStroke = 1.5;

  /// The line thickness of a dial of the given [diameter].
  static double strokeFor(double diameter) =>
      math.max(_minStroke, diameter * 0.1);

  // The tick's corners, as fractions of the diameter from the top left.
  static const _tickStart = Offset(0.29, 0.52);
  static const _tickCorner = Offset(0.44, 0.67);
  static const _tickEnd = Offset(0.715, 0.36);

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.shortestSide;
    final stroke = strokeFor(d);
    final center = size.center(Offset.zero);
    final radius = (d - stroke) / 2;
    final color = Color.lerp(ink, signal, shape.slash)!;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    // The fill runs under the ring, so no seam shows between the two.
    final face = Rect.fromCircle(center: center, radius: radius);
    final fill = Paint()..color = color;
    if (shape.sweep >= 1) {
      canvas.drawCircle(center, radius, fill);
    } else if (shape.sweep > 0) {
      canvas.drawArc(face, -math.pi / 2, shape.sweep * 2 * math.pi, true, fill);
    }
    canvas.drawCircle(center, radius, line);

    if (shape.slash > 0) {
      final reach = Offset.fromDirection(math.pi / 4, radius);
      canvas.drawLine(
        center - reach,
        center - reach + reach * (2 * shape.slash),
        line,
      );
    }

    if (shape.tick > 0) {
      final origin = center - Offset(d / 2, d / 2);
      final path = Path()
        ..moveTo(origin.dx + _tickStart.dx * d, origin.dy + _tickStart.dy * d)
        ..lineTo(origin.dx + _tickCorner.dx * d, origin.dy + _tickCorner.dy * d)
        ..lineTo(origin.dx + _tickEnd.dx * d, origin.dy + _tickEnd.dy * d);
      final metric = path.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * shape.tick),
        Paint()
          ..color = paper
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
    }
  }

  @override
  bool shouldRepaint(DialPainter oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.ink != ink ||
      oldDelegate.signal != signal ||
      oldDelegate.paper != paper;
}

/// A [StatusGlyph] followed by the status name. Both follow the text size.
class StatusLabel extends StatelessWidget {
  const StatusLabel({super.key, required this.status});

  final TaskStatus status;

  @override
  Widget build(BuildContext context) {
    final style = context.type.label;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpace.x2,
      children: [
        StatusGlyph(
          status: status,
          size: MediaQuery.textScalerOf(context).scale(AppIconSizes.sm),
          semanticLabel: '',
        ),
        Flexible(
          child: Text(
            status.localizedLabel(context.l10n),
            style: status == TaskStatus.rejected
                ? style.copyWith(color: context.colors.signalText)
                : style,
          ),
        ),
      ],
    );
  }
}
