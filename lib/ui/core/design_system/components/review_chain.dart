import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/status_glyph.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// One stop of a [ReviewChain].
@immutable
class ChainStop {
  const ChainStop({
    required this.label,
    this.person,
    required this.glyphStatus,
  });

  final String label;

  /// Who is responsible at this stop.
  final String? person;

  /// The dial shown while this is the current stop. Earlier stops show a
  /// completed dial and later ones an empty ring.
  final TaskStatus glyphStatus;
}

/// The stops a task passes through, on one hairline in reading order.
///
/// Labels wrap to two lines. A phone has about 80 dp per stop, which at large
/// text sizes is narrower than a single word, so wrapping alone would break or
/// cut words. When the stops no longer fit side by side the row scrolls
/// instead, opening at the current stop.
///
/// Screen readers get one sentence for the whole chain.
class ReviewChain extends StatefulWidget {
  const ReviewChain({
    super.key,
    required this.stops,
    required this.currentIndex,
  }) : assert(currentIndex >= 0);

  final List<ChainStop> stops;
  final int currentIndex;

  @override
  State<ReviewChain> createState() => _ReviewChainState();
}

class _ReviewChainState extends State<ReviewChain> {
  final _scroll = ScrollController();

  /// Where the current stop starts, or null while everything fits.
  double? _currentOffset;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  String _summary(BuildContext context) {
    final stop = widget.stops[widget.currentIndex];
    final step = widget.currentIndex + 1;
    final total = widget.stops.length;
    final person = stop.person?.trim() ?? '';
    final l10n = context.l10n;
    if (person.isEmpty) return l10n.dsDataChainStep(step, total, stop.label);
    return stop.glyphStatus.isCompleted
        ? l10n.dsDataChainStepDone(step, total, stop.label, person)
        : l10n.dsDataChainStepWaiting(step, total, stop.label, person);
  }

  /// Scrolls to the current stop once laid out, when its position changed.
  void _reveal(double? offset) {
    if (offset == _currentOffset) return;
    _currentOffset = offset;
    if (offset == null) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(math.min(offset, _scroll.position.maxScrollExtent));
    });
  }

  @override
  Widget build(BuildContext context) {
    assert(widget.currentIndex < widget.stops.length);
    return Semantics(
      container: true,
      label: _summary(context),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final needed = _neededWidths(context, constraints.maxWidth);
          final widths = _fit(needed, constraints.maxWidth);
          final scrolls = widths == null;
          final columns = widths ?? needed;
          _reveal(
            scrolls
                ? columns.take(widget.currentIndex).fold<double>(0, _sum)
                : null,
          );

          final row = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < widget.stops.length; i++)
                SizedBox(width: columns[i], child: _stop(context, i)),
            ],
          );
          return scrolls
              ? SingleChildScrollView(
                  controller: _scroll,
                  scrollDirection: Axis.horizontal,
                  child: row,
                )
              : row;
        },
      ),
    );
  }

  static double _sum(double a, double b) => a + b;

  /// The width each stop needs to show its texts in two unbroken lines,
  /// including the gap after it. Never more than [available].
  List<double> _neededWidths(BuildContext context, double available) {
    final type = context.type;
    final last = widget.stops.length - 1;
    return [
      for (final (i, stop) in widget.stops.indexed)
        math.min(
          available,
          math.max(
                _twoLineWidth(context, stop.label, type.bodyStrong),
                _twoLineWidth(context, stop.person ?? '', type.caption),
              ) +
              (i == last ? 0 : _gap),
        ),
    ];
  }

  /// Column widths that fill [available]: equal ones, so the dials are evenly
  /// spaced, or if a stop is too wide for that, what each needs plus an equal
  /// share of the rest. Null when the stops do not fit.
  static List<double>? _fit(List<double> needed, double available) {
    if (!available.isFinite) return null;
    final spare = available - needed.fold<double>(0, _sum);
    if (spare < 0) return null;
    final equal = available / needed.length;
    if (needed.every((width) => width <= equal)) {
      return List.filled(needed.length, equal);
    }
    return [for (final width in needed) width + spare / needed.length];
  }

  static double _twoLineWidth(
    BuildContext context,
    String text,
    TextStyle style,
  ) {
    if (text.isEmpty) return _glyphSize;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: _maxLines,
    )..layout();
    // The minimum intrinsic width is the longest word.
    var width = painter.minIntrinsicWidth.ceilToDouble();
    final oneLine = painter.maxIntrinsicWidth.ceilToDouble();
    while (width < oneLine) {
      painter.layout(maxWidth: width);
      if (!painter.didExceedMaxLines) break;
      width += AppSpace.x1;
    }
    painter.dispose();
    return math.max(width, _glyphSize);
  }

  static const double _glyphSize = AppIconSizes.md;
  static const double _gap = AppSpace.x2;
  static const int _maxLines = 2;

  Widget _stop(BuildContext context, int index) {
    final colors = context.colors;
    final type = context.type;
    final stop = widget.stops[index];
    final person = stop.person?.trim() ?? '';
    final isLast = index == widget.stops.length - 1;
    final position = index.compareTo(widget.currentIndex);
    final status = switch (position) {
      < 0 => TaskStatus.completed,
      0 => stop.glyphStatus,
      _ => TaskStatus.assigned,
    };
    final labelStyle = switch (position) {
      < 0 => type.body.copyWith(color: colors.textSecondary),
      0 => type.bodyStrong,
      _ => type.body.copyWith(color: colors.textTertiary),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The line runs between the dials, never behind them: it would show
        // through an empty ring.
        Row(
          children: [
            StatusGlyph(status: status, size: _glyphSize, semanticLabel: ''),
            if (!isLast)
              Expanded(
                child: SizedBox(
                  height: 1,
                  child: ColoredBox(color: colors.lineStrong),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.x2),
        Padding(
          padding: EdgeInsetsDirectional.only(end: isLast ? 0 : _gap),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stop.label,
                maxLines: _maxLines,
                overflow: TextOverflow.ellipsis,
                style: labelStyle,
              ),
              if (person.isNotEmpty)
                Text(
                  person,
                  maxLines: _maxLines,
                  overflow: TextOverflow.ellipsis,
                  style: position == 0
                      ? type.caption.copyWith(color: colors.textSecondary)
                      : type.caption,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
