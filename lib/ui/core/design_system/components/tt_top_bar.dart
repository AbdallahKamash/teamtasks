import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// The screen's title bar, flush to the start margin and without a shadow. A
/// hairline appears under it only while content is scrolled beneath.
///
/// [TTTopBar.large] is a sliver for primary screens. [TTTopBar.small] goes in
/// `Scaffold.appBar` on detail screens.
class TTTopBar extends StatelessWidget implements PreferredSizeWidget {
  /// A sliver: the title starts large under the actions and collapses into the
  /// bar on scroll. [bottom], such as tabs, stays pinned under the bar.
  const TTTopBar.large({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.leading,
    this.bottom,
  }) : quiet = false,
       reading = false,
       _large = true;

  /// The last of [actions] ends on the margin with its glyph, label or box.
  /// Pass a [TTButton] itself, not wrapped, to have it recognised.
  ///
  /// [leading] is a back button when the route can pop. Pass a
  /// `SizedBox.shrink()` to show none.
  ///
  /// Set [quiet] on a page whose own heading is its title, and [reading] above
  /// a `TTPage(reading: true)`.
  const TTTopBar.small({
    super.key,
    required this.title,
    this.actions = const [],
    this.leading,
    this.quiet = false,
    this.reading = false,
  }) : subtitle = null,
       bottom = null,
       _large = false;

  static const double minHeight = 56;

  /// The blank space around the glyph of an icon button, taken off the margin
  /// so that the glyph, not its target, sits on it.
  static const double iconInset = (48 - AppIconSizes.md) / 2;

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget? leading;
  final Widget? bottom;

  /// Sets the title small and in secondary text, like the running head of a
  /// book.
  final bool quiet;

  /// Keeps the content of the bar in the reading column, which is centred on
  /// wide windows, instead of on the margins of the page.
  final bool reading;
  final bool _large;

  /// The most the small bar may take: two title lines in Arabic at 200% text.
  /// `Scaffold` lays the bar out loosely under this limit and puts the body
  /// right below its real height.
  @override
  Size get preferredSize => const Size.fromHeight(176);

  @override
  Widget build(BuildContext context) => _large
      ? _LargeTopBar(
          title: title,
          subtitle: subtitle,
          actions: actions,
          leading: leading,
          bottom: bottom,
        )
      : _SmallTopBar(
          title: title,
          actions: actions,
          leading: leading,
          quiet: quiet,
          reading: reading,
        );
}

SystemUiOverlayStyle _overlayStyle(BuildContext context) =>
    Theme.of(context).appBarTheme.systemOverlayStyle ??
    (Theme.of(context).brightness == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark);

/// One row of leading, title and actions, on the page margins.
class _Bar extends StatelessWidget {
  const _Bar({
    required this.leading,
    required this.title,
    required this.actions,
  });

  final Widget? leading;
  final Widget title;
  final List<Widget> actions;

  /// The blank space at the end of the last action, taken off the margin so
  /// that what is seen of it sits there: the glyph of an icon button, the
  /// label of a ghost button, the box of any other.
  double get _endInset => switch (actions.lastOrNull) {
    null => 0,
    TTButton(variant: TTButtonVariant.ghost, :final size) =>
      size.horizontalPadding,
    TTButton() => 0,
    _ => TTTopBar.iconInset,
  };

  @override
  Widget build(BuildContext context) {
    final margin = AppBreakpoints.margin(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: TTTopBar.minHeight),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: leading == null ? margin : margin - TTTopBar.iconInset,
          end: margin - _endInset,
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: AppSpace.x1),
            ],
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.x2),
                child: title,
              ),
            ),
            if (actions.isNotEmpty) const SizedBox(width: AppSpace.x2),
            ...actions,
          ],
        ),
      ),
    );
  }
}

class _SmallTopBar extends StatefulWidget {
  const _SmallTopBar({
    required this.title,
    required this.actions,
    required this.leading,
    required this.quiet,
    required this.reading,
  });

  final String title;
  final List<Widget> actions;
  final Widget? leading;
  final bool quiet;
  final bool reading;

  @override
  State<_SmallTopBar> createState() => _SmallTopBarState();
}

class _SmallTopBarState extends State<_SmallTopBar> {
  ScrollNotificationObserverState? _observer;
  bool _scrolledUnder = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _observer?.removeListener(_onScroll);
    _observer = ScrollNotificationObserver.maybeOf(context)
      ?..addListener(_onScroll);
  }

  @override
  void dispose() {
    _observer?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll(ScrollNotification notification) {
    if (notification is! ScrollUpdateNotification || notification.depth != 0) {
      return;
    }
    if (notification.metrics.axis != Axis.vertical) return;
    final scrolledUnder = notification.metrics.extentBefore > 0;
    if (scrolledUnder != _scrolledUnder) {
      setState(() => _scrolledUnder = scrolledUnder);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final canPop = ModalRoute.canPopOf(context) ?? false;
    final leading =
        widget.leading ??
        (canPop
            ? TTIconButton(
                icon: AppIcons.back,
                label: context.l10n.backTooltip,
                onPressed: () => Navigator.maybePop(context),
              )
            : null);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _overlayStyle(context),
      child: Material(
        color: colors.canvas,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: _scrolledUnder
                    ? colors.line
                    : colors.line.withValues(alpha: 0),
              ),
            ),
          ),
          child: SafeArea(
            bottom: false,
            // As tall as its row; Scaffold allows up to preferredSize.
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: widget.reading
                      ? AppBreakpoints.readingMaxWidth
                      : double.infinity,
                ),
                child: _Bar(
                  leading: leading,
                  actions: widget.actions,
                  title: Semantics(
                    header: true,
                    child: Text(
                      widget.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: widget.quiet
                          ? type.label.copyWith(color: colors.textSecondary)
                          : type.title,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LargeTopBar extends StatefulWidget {
  const _LargeTopBar({
    required this.title,
    required this.subtitle,
    required this.actions,
    required this.leading,
    required this.bottom,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget? leading;
  final Widget? bottom;

  @override
  State<_LargeTopBar> createState() => _LargeTopBarState();
}

class _LargeTopBarState extends State<_LargeTopBar>
    with SingleTickerProviderStateMixin {
  /// 0 with the large title in full view, 1 when it is gone under the bar. Set
  /// by the render object while it lays out; the fades listen to it directly.
  late final AnimationController _collapse = AnimationController(vsync: this);

  /// The titles trade places late and never show together, so that a screen
  /// reader finds one of them at any time.
  static const double _handover = 0.8;
  late final Animation<double> _largeOpacity = _collapse.drive(
    Tween(
      begin: 1.0,
      end: 0.0,
    ).chain(CurveTween(curve: const Interval(_handover / 2, _handover))),
  );
  late final Animation<double> _smallOpacity = _collapse.drive(
    CurveTween(curve: const Interval(_handover, 1)),
  );

  @override
  void dispose() {
    _collapse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final colors = context.colors;
    final margin = AppBreakpoints.margin(context);

    return _CollapsingHeader(
      collapse: _collapse,
      canvas: colors.canvas,
      line: colors.line,
      bar: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _overlayStyle(context),
        child: SafeArea(
          bottom: false,
          left: false,
          right: false,
          child: _Bar(
            leading: widget.leading,
            actions: widget.actions,
            title: FadeTransition(
              opacity: _smallOpacity,
              child: Semantics(
                header: true,
                child: _FittingTitle(widget.title),
              ),
            ),
          ),
        ),
      ),
      large: FadeTransition(
        opacity: _largeOpacity,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: margin,
            end: margin,
            bottom: AppSpace.x4,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                header: true,
                child: Text(widget.title, style: type.display),
              ),
              if (widget.subtitle != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.x1),
                  child: Text(
                    widget.subtitle!,
                    style: type.body.copyWith(color: colors.textSecondary),
                  ),
                ),
            ],
          ),
        ),
      ),
      bottom: widget.bottom,
    );
  }
}

/// The collapsed title on one line. Large text beside several actions leaves
/// less room than even a short word needs, so it is set smaller to fit, down to
/// the size of a heading at 100%.
class _FittingTitle extends StatelessWidget {
  const _FittingTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final scaler = MediaQuery.textScalerOf(context);
    final style = DefaultTextStyle.of(context).style
        .merge(type.title)
        .merge(
          MediaQuery.boldTextOf(context)
              ? const TextStyle(fontWeight: FontWeight.bold)
              : null,
        );
    final full = scaler.scale(style.fontSize!);
    final smallest = math.min(full, type.heading.fontSize!);
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(
            text: title,
            style: style.copyWith(fontSize: full),
          ),
          textDirection: Directionality.of(context),
          locale: Localizations.maybeLocaleOf(context),
          maxLines: 1,
        )..layout();
        final width = painter.width;
        painter.dispose();
        final size = width <= constraints.maxWidth
            ? full
            // A little less: glyph widths are rounded.
            : math.max(
                smallest,
                (full * constraints.maxWidth / width).floorToDouble(),
              );
        return Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textScaler: TextScaler.noScaling,
          style: style.copyWith(fontSize: size),
        );
      },
    );
  }
}

enum _HeaderSlot { bar, large, bottom }

/// A pinned sliver made of [bar], [large] and [bottom], each as tall as it
/// wants to be. Scrolling slides [large] under [bar] and then pins the rest.
///
/// Flutter's own persistent headers need their extents up front, which this
/// one cannot know: they depend on wrapping, script and text scale.
class _CollapsingHeader
    extends SlottedMultiChildRenderObjectWidget<_HeaderSlot, RenderBox> {
  const _CollapsingHeader({
    required this.collapse,
    required this.canvas,
    required this.line,
    required this.bar,
    required this.large,
    required this.bottom,
  });

  final AnimationController collapse;
  final Color canvas;
  final Color line;
  final Widget bar;
  final Widget large;
  final Widget? bottom;

  @override
  Iterable<_HeaderSlot> get slots => _HeaderSlot.values;

  @override
  Widget? childForSlot(_HeaderSlot slot) => switch (slot) {
    _HeaderSlot.bar => bar,
    _HeaderSlot.large => large,
    _HeaderSlot.bottom => bottom,
  };

  @override
  _RenderCollapsingHeader createRenderObject(BuildContext context) =>
      _RenderCollapsingHeader(collapse: collapse, canvas: canvas, line: line);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderCollapsingHeader renderObject,
  ) {
    renderObject
      ..canvasColor = canvas
      ..lineColor = line;
  }
}

class _RenderCollapsingHeader extends RenderSliver
    with
        SlottedContainerRenderObjectMixin<_HeaderSlot, RenderBox>,
        RenderSliverHelpers {
  _RenderCollapsingHeader({
    required this.collapse,
    required Color canvas,
    required Color line,
  }) : _canvasColor = canvas,
       _lineColor = line;

  final AnimationController collapse;

  Color _canvasColor;
  set canvasColor(Color value) {
    if (value == _canvasColor) return;
    _canvasColor = value;
    markNeedsPaint();
  }

  Color _lineColor;
  set lineColor(Color value) {
    if (value == _lineColor) return;
    _lineColor = value;
    markNeedsPaint();
  }

  RenderBox get _bar => childForSlot(_HeaderSlot.bar)!;
  RenderBox get _large => childForSlot(_HeaderSlot.large)!;
  RenderBox? get _bottom => childForSlot(_HeaderSlot.bottom);

  /// The visible height, before clipping to the viewport.
  double _extent = 0;
  bool _scrolledUnder = false;

  /// In hit-test order: the bar and the bottom lie over the large title. Read
  /// while the slots are still being filled, hence the null checks.
  @override
  Iterable<RenderBox> get children => [
    ?childForSlot(_HeaderSlot.bar),
    ?_bottom,
    ?childForSlot(_HeaderSlot.large),
  ];

  @override
  void setupParentData(RenderObject child) {
    if (child.parentData is! SliverPhysicalParentData) {
      child.parentData = SliverPhysicalParentData();
    }
  }

  double _top(RenderObject child) =>
      (child.parentData! as SliverPhysicalParentData).paintOffset.dy;

  void _place(RenderBox child, double top) =>
      (child.parentData! as SliverPhysicalParentData).paintOffset = Offset(
        0,
        top,
      );

  @override
  void performLayout() {
    assert(constraints.axisDirection == AxisDirection.down);
    final box = constraints.asBoxConstraints();
    double height(RenderBox? child) {
      child?.layout(box, parentUsesSize: true);
      return child?.size.height ?? 0;
    }

    final barHeight = height(_bar);
    final largeHeight = height(_large);
    final bottomHeight = height(_bottom);

    final minExtent = barHeight + bottomHeight;
    final maxExtent = minExtent + largeHeight;
    final shrink = math.min(constraints.scrollOffset, largeHeight);
    _extent = maxExtent - shrink;
    _scrolledUnder = constraints.scrollOffset > largeHeight;

    _place(_bar, 0);
    _place(_large, barHeight - shrink);
    if (_bottom != null) _place(_bottom!, _extent - bottomHeight);

    collapse.value = largeHeight == 0 ? 1 : shrink / largeHeight;

    // While overscrolled at the top, overlap is negative and the header moves
    // with the content.
    final available = math.max(
      0.0,
      constraints.remainingPaintExtent - constraints.overlap,
    );
    final layoutExtent = (maxExtent - constraints.scrollOffset).clamp(
      0.0,
      constraints.remainingPaintExtent,
    );
    geometry = SliverGeometry(
      scrollExtent: maxExtent,
      paintOrigin: constraints.overlap,
      paintExtent: math.min(_extent, available),
      layoutExtent: math.min(layoutExtent, math.min(_extent, available)),
      maxPaintExtent: maxExtent,
      maxScrollObstructionExtent: minExtent,
      cacheExtent: calculateCacheOffset(constraints, from: 0, to: _extent),
      hasVisualOverflow: true,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!geometry!.visible) return;
    final width = constraints.crossAxisExtent;
    final barHeight = _bar.size.height;

    context.canvas.drawRect(
      offset & Size(width, _extent),
      Paint()..color = _canvasColor,
    );
    // Clipped below the bar, not painted under it, so that the title does not
    // show through while the bar's own title fades in.
    context.pushClipRect(
      needsCompositing,
      offset,
      Rect.fromLTRB(0, barHeight, width, math.max(barHeight, _extent)),
      (context, offset) =>
          context.paintChild(_large, offset + Offset(0, _top(_large))),
    );
    context.paintChild(_bar, offset);
    final bottom = _bottom;
    if (bottom != null) {
      context.paintChild(bottom, offset + Offset(0, _top(bottom)));
    }
    if (_scrolledUnder) {
      context.canvas.drawRect(
        Rect.fromLTWH(offset.dx, offset.dy + _extent - 1, width, 1),
        Paint()..color = _lineColor,
      );
    }
  }

  @override
  double childMainAxisPosition(RenderBox child) => _top(child);

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) =>
      (child.parentData! as SliverPhysicalParentData).applyPaintTransform(
        transform,
      );

  @override
  bool hitTestChildren(
    SliverHitTestResult result, {
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) {
    for (final child in children) {
      final top = _top(child);
      if (mainAxisPosition < top ||
          mainAxisPosition >= top + child.size.height) {
        continue;
      }
      if (hitTestBoxChild(
        BoxHitTestResult.wrap(result),
        child,
        mainAxisPosition: mainAxisPosition,
        crossAxisPosition: crossAxisPosition,
      )) {
        return true;
      }
    }
    return false;
  }

  @override
  bool hitTestSelf({
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) => true;

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (geometry != null && geometry!.layoutExtent < _extent) {
      config.addTagForChildren(RenderViewport.excludeFromScrolling);
    }
  }
}
