import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// One index numeral of the Today screen.
@immutable
class TodayNumeral {
  const TodayNumeral({
    required this.count,
    required this.caption,
    required this.semanticLabel,
    required this.onTap,
    this.needsAttention = false,
  });

  /// Null while it is loading.
  final int? count;
  final String caption;

  /// The count in words: "3 overdue".
  final String semanticLabel;

  /// Null when there is nothing to go to.
  final VoidCallback? onTap;

  /// Draws a count above zero in the signal colour.
  final bool needsAttention;
}

/// Large figures side by side, each with its caption beneath, flush to the
/// start margin.
///
/// The columns are as wide as their text. When large text leaves too little
/// room, the captions wrap between words; when even single words do not fit
/// side by side, the row is scaled down rather than clipped.
class TodayNumerals extends StatelessWidget {
  const TodayNumerals({super.key, required this.numerals});

  final List<TodayNumeral> numerals;

  /// Above this text scale the space between the columns goes to the captions.
  static const double _tightScale = 1.3;

  @override
  Widget build(BuildContext context) {
    final tight = MediaQuery.textScalerOf(context).scale(10) > 10 * _tightScale;
    final gap = tight ? AppSpace.x4 : AppSpace.x10;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppBreakpoints.margin(context),
        AppSpace.x4,
        AppBreakpoints.margin(context),
        AppSpace.x6,
      ),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        heightFactor: 1,
        child: LayoutBuilder(
          builder: (context, constraints) => FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.topStart,
            child: _WordWidth(
              width: constraints.maxWidth,
              child: _LayoutTable(
                defaultColumnWidth: const IntrinsicColumnWidth(),
                children: [
                  TableRow(
                    children: [
                      for (final (i, numeral) in numerals.indexed)
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            end: i == numerals.length - 1 ? 0 : gap,
                          ),
                          child: _Numeral(numeral),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A table used for its column widths only. A screen reader is not told of a
/// table, a row and cells, and finds each numeral where it is drawn: the cells
/// of a real table are reported elsewhere when the page reads right to left.
class _LayoutTable extends Table {
  _LayoutTable({super.defaultColumnWidth, super.children});

  @override
  RenderTable createRenderObject(BuildContext context) => _RenderLayoutTable(
    columns: children.isNotEmpty ? children.first.children.length : 0,
    rows: children.length,
    defaultColumnWidth: defaultColumnWidth,
    textDirection: Directionality.of(context),
    configuration: createLocalImageConfiguration(context),
  );
}

class _RenderLayoutTable extends RenderTable {
  _RenderLayoutTable({
    super.columns,
    super.rows,
    super.defaultColumnWidth,
    required super.textDirection,
    required super.configuration,
  });

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..role = SemanticsRole.none
      ..isSemanticBoundary = false
      ..explicitChildNodes = false;
  }

  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) => node.updateWith(
    config: config,
    childrenInInversePaintOrder: children.toList(),
  );
}

/// Lays [child] out in [width], or in more when its longest words need it.
class _WordWidth extends SingleChildRenderObjectWidget {
  const _WordWidth({required this.width, required super.child});

  final double width;

  @override
  _RenderWordWidth createRenderObject(BuildContext context) =>
      _RenderWordWidth(width);

  @override
  void updateRenderObject(BuildContext context, _RenderWordWidth box) =>
      box.width = width;
}

class _RenderWordWidth extends RenderProxyBox {
  _RenderWordWidth(this._width);

  double _width;
  set width(double value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

  BoxConstraints get _inner => BoxConstraints(
    maxWidth: math.max(
      _width,
      child!.getMinIntrinsicWidth(double.infinity).ceilToDouble(),
    ),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      child!.getDryLayout(_inner);

  @override
  void performLayout() {
    child!.layout(_inner, parentUsesSize: true);
    size = child!.size;
  }
}

class _Numeral extends StatelessWidget {
  const _Numeral(this.numeral);

  static const double _minTarget = 48;

  final TodayNumeral numeral;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final count = numeral.count;
    final signal = numeral.needsAttention && (count ?? 0) > 0;

    final figure = Text(
      // Two digits, so that the columns stay put as the counts change.
      '${count ?? 0}'.padLeft(2, '0'),
      maxLines: 1,
      softWrap: false,
      style: type.display.tabular.copyWith(
        color: signal ? colors.signalText : null,
      ),
    );
    final content = ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: _minTarget,
        minHeight: _minTarget,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (count == null) _Placeholder(child: figure) else figure,
          Text(numeral.caption, style: type.label),
        ],
      ),
    );
    if (count == null) return ExcludeSemantics(child: content);

    return Semantics(
      container: true,
      button: true,
      enabled: numeral.onTap != null,
      label: numeral.semanticLabel,
      child: TTTappable(
        borderRadius: AppShape.controlRadius,
        focusOffset: TTFocusRing.outside,
        onTap: numeral.onTap,
        child: ExcludeSemantics(child: content),
      ),
    );
  }
}

/// A block in the place of the figure, with exactly its size.
class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Visibility.maintain(visible: false, child: child),
      Positioned.fill(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.x2),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: context.colors.surfaceSunken,
              borderRadius: AppShape.controlRadius,
            ),
          ),
        ),
      ),
    ],
  );
}
