import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// A row on the ruled sheet: full width, flush to the start margin, closed by a
/// hairline that starts where the title starts.
///
/// The row is one semantics node. An interactive [trailing] keeps its own.
class TTListRow extends StatefulWidget {
  const TTListRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.meta,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.selected = false,
    this.showDivider = true,
    this.dense = false,
    this.semanticLabel,
    this.margin,
  });

  static const double oneLineHeight = 56;
  static const double twoLineHeight = 72;
  static const double denseHeight = 48;

  /// Above this text scale [meta] moves under the title, which would otherwise
  /// be squeezed into a column a few letters wide.
  static const double _stackedMetaScale = 1.5;

  final Widget? leading;

  /// Wraps to two lines when it is a plain [Text].
  final Widget title;
  final Widget? subtitle;

  /// Small text on the end edge, such as a date.
  final Widget? meta;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool selected;
  final bool showDivider;

  /// Lowers the minimum height to 48, or 56 with a subtitle.
  final bool dense;

  /// Replaces what the leading, title, subtitle and meta would read as.
  final String? semanticLabel;

  /// Start and end padding. Defaults to the page margin; pass 0 inside a
  /// container that already applies it, such as a sheet.
  final double? margin;

  @override
  State<TTListRow> createState() => _TTListRowState();
}

class _TTListRowState extends State<TTListRow> {
  bool _focused = false;

  double get _minHeight => switch ((widget.subtitle != null, widget.dense)) {
    (true, false) => TTListRow.twoLineHeight,
    (true, true) || (false, false) => TTListRow.oneLineHeight,
    (false, true) => TTListRow.denseHeight,
  };

  Widget _described(Widget child) =>
      widget.semanticLabel == null ? child : ExcludeSemantics(child: child);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final margin = widget.margin ?? AppBreakpoints.margin(context);
    final tappable = widget.onTap != null || widget.onLongPress != null;
    final stackMeta =
        MediaQuery.textScalerOf(context).scale(10) >
        10 * TTListRow._stackedMetaScale;

    final title = DefaultTextStyle(
      style: type.body,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      child: widget.title,
    );
    final meta = widget.meta == null
        ? null
        : DefaultTextStyle(
            style: type.caption.tabular,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: widget.meta!,
          );

    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (meta == null || stackMeta)
          title
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(child: title),
              const SizedBox(width: AppSpace.x3),
              meta,
            ],
          ),
        if (widget.subtitle != null)
          DefaultTextStyle(
            style: type.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            child: widget.subtitle!,
          ),
        if (meta != null && stackMeta) meta,
      ],
    );

    final content = Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: margin),
      child: Row(
        children: [
          if (widget.leading != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpace.x3),
              child: _described(widget.leading!),
            ),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: widget.showDivider
                    ? Border(bottom: BorderSide(color: colors.line))
                    : null,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: _minHeight),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpace.x2,
                        ),
                        child: _described(text),
                      ),
                    ),
                    if (widget.trailing != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: AppSpace.x3,
                        ),
                        child: widget.trailing,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      container: true,
      button: tappable ? true : null,
      selected: widget.selected ? true : null,
      label: widget.semanticLabel,
      child: TTFocusRing(
        focused: _focused,
        offset: TTFocusRing.inside,
        child: AnimatedContainer(
          duration: AppMotion.resolve(context, AppMotion.fast),
          color: widget.selected
              ? colors.surfaceSunken
              : colors.surfaceSunken.withValues(alpha: 0),
          child: Material(
            type: MaterialType.transparency,
            child: tappable
                ? InkWell(
                    onTap: withSelectionHaptic(widget.onTap),
                    onLongPress: widget.onLongPress,
                    onFocusChange: (focused) =>
                        setState(() => _focused = focused),
                    mouseCursor: WidgetStateMouseCursor.clickable,
                    splashFactory: NoSplash.splashFactory,
                    overlayColor: ttOverlay(colors.textPrimary),
                    child: content,
                  )
                : content,
          ),
        ),
      ),
    );
  }
}
