import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// A task's priority as one to four ruler ticks of rising height.
///
/// Unfilled ticks keep their place, so the mark has the same width at every
/// level. Only [TaskPriority.veryUrgent] is drawn in signal, unless [muted].
///
/// The ticks rise in the reading direction: to the right in left-to-right
/// layouts, to the left in right-to-left ones. The mark is a small bar chart
/// read from the start edge, so the tallest tick is always the last one read.
/// This differs from the status dial, which pictures a clock and never mirrors.
class PriorityMark extends StatelessWidget {
  const PriorityMark({
    super.key,
    required this.priority,
    this.showLabel = false,
    this.height = 14,
    this.muted = false,
  });

  final TaskPriority priority;

  /// Whether the priority name is written after the ticks.
  final bool showLabel;

  /// Height of the tallest tick. The mark is as wide as it is high.
  /// With a label it follows the text size.
  final double height;

  /// Draws the filled ticks in tertiary text colour and never in signal, for a
  /// task that needs nobody any more.
  final bool muted;

  static const int tickCount = 4;

  /// How many of the [tickCount] ticks are filled for [priority].
  static int ticksOf(TaskPriority priority) => switch (priority) {
    TaskPriority.normal => 1,
    TaskPriority.suggestion => 2,
    TaskPriority.urgent => 3,
    TaskPriority.veryUrgent => 4,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final signal = priority == TaskPriority.veryUrgent && !muted;
    final name = priority.localizedLabel(context.l10n);
    final side = showLabel
        ? MediaQuery.textScalerOf(context).scale(height)
        : height;
    final mark = CustomPaint(
      size: Size.square(side),
      painter: _TicksPainter(
        filled: ticksOf(priority),
        fill: muted
            ? colors.textTertiary
            : signal
            ? colors.signal
            : colors.textPrimary,
        rest: colors.lineStrong,
        direction: Directionality.of(context),
      ),
    );

    if (!showLabel) return Semantics(label: name, image: true, child: mark);

    final style = context.type.label;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpace.x2,
      children: [
        ExcludeSemantics(child: mark),
        Flexible(
          child: Text(
            name,
            style: signal ? style.copyWith(color: colors.signalText) : style,
          ),
        ),
      ],
    );
  }
}

class _TicksPainter extends CustomPainter {
  const _TicksPainter({
    required this.filled,
    required this.fill,
    required this.rest,
    required this.direction,
  });

  final int filled;
  final Color fill;
  final Color rest;
  final TextDirection direction;

  /// Tick heights in reading order, as fractions of the mark's height.
  static const _heights = [0.4, 0.6, 0.8, 1.0];

  @override
  void paint(Canvas canvas, Size size) {
    // Ticks and the gaps between them are equally wide.
    final unit = size.width / (2 * PriorityMark.tickCount - 1);
    for (var i = 0; i < PriorityMark.tickCount; i++) {
      final start = 2 * unit * i;
      final height = size.height * _heights[i];
      canvas.drawRect(
        Rect.fromLTWH(
          direction == TextDirection.ltr ? start : size.width - start - unit,
          size.height - height,
          unit,
          height,
        ),
        Paint()..color = i < filled ? fill : rest,
      );
    }
  }

  @override
  bool shouldRepaint(_TicksPainter oldDelegate) =>
      oldDelegate.filled != filled ||
      oldDelegate.fill != fill ||
      oldDelegate.rest != rest ||
      oldDelegate.direction != direction;
}
