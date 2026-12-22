import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/display_formatters.dart';

/// A filter chip. It fills with ink when selected.
///
/// It looks 32 dp tall and takes up the 48 dp it can be tapped in.
class TTChip extends StatelessWidget {
  const TTChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.count,
  });

  final String label;
  final bool selected;

  /// Receives the new state. Null disables the chip.
  final ValueChanged<bool>? onSelected;
  final IconData? icon;

  /// How many items the filter matches.
  final int? count;

  static const double _height = 32;

  /// Longer labels end in an ellipsis. Scales with the text.
  static const double _maxLabelWidth = 200;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final enabled = onSelected != null;
    final ink = !enabled
        ? colors.textTertiary
        : (selected ? colors.canvas : colors.textPrimary);
    final fill = !selected
        ? colors.surfaceSunken
        : (enabled ? colors.textPrimary : colors.line);
    final countText = count == null
        ? null
        : DisplayFormatters.formatCount(count!);

    return TextButton(
      onPressed: enabled
          ? withSelectionHaptic(() => onSelected!(!selected))
          : null,
      clipBehavior: Clip.none,
      style:
          ttButtonStyle(
            context,
            variant: TTButtonVariant.secondary,
            enabled: enabled,
            minimumSize: const Size(_height, _height),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.x3,
              vertical: AppSpace.x1,
            ),
          ).copyWith(
            backgroundColor: WidgetStatePropertyAll(fill),
            foregroundColor: WidgetStatePropertyAll(ink),
            iconColor: WidgetStatePropertyAll(ink),
            overlayColor: ttOverlay(ink),
            textStyle: WidgetStatePropertyAll(type.label),
            side: WidgetStatePropertyAll(
              BorderSide(
                color: selected
                    ? fill
                    : (enabled ? colors.lineStrong : colors.line),
              ),
            ),
          ),
      child: Semantics(
        selected: selected,
        label: countText == null ? label : '$label, $countText',
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AppIconSizes.sm),
                const SizedBox(width: AppSpace.x1),
              ],
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.textScalerOf(
                      context,
                    ).scale(_maxLabelWidth),
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              if (countText != null) ...[
                const SizedBox(width: AppSpace.x2),
                Text(countText, style: type.label.tabular.copyWith(color: ink)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Chips in one line that scrolls sideways. An edge fades while there is more
/// content past it.
///
/// Give it the full width of the page: it applies the page margin itself, so
/// that chips scroll to the edge of the screen.
class TTChipRow extends StatefulWidget {
  const TTChipRow({
    super.key,
    required this.children,
    this.padding,
    this.controller,
  });

  final List<Widget> children;

  /// Defaults to the page margin at both ends.
  final EdgeInsetsGeometry? padding;
  final ScrollController? controller;

  @override
  State<TTChipRow> createState() => TTChipRowState();
}

class TTChipRowState extends State<TTChipRow> {
  static const double _fadeWidth = AppSpace.x8;

  /// Which edges fade now.
  @visibleForTesting
  ({bool start, bool end}) fades = (start: false, end: false);

  bool _update(ScrollMetrics metrics) {
    final next = (
      start: metrics.extentBefore > 0.5,
      end: metrics.extentAfter > 0.5,
    );
    if (next != fades) setState(() => fades = next);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    return NotificationListener<ScrollMetricsNotification>(
      // Reports the first layout and later changes of size or content.
      onNotification: (n) => n.depth == 0 && _update(n.metrics),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (n) => n.depth == 0 && _update(n.metrics),
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (bounds) {
            final edge = bounds.width == 0
                ? 0.0
                : (_fadeWidth / bounds.width).clamp(0.0, 0.5);
            // Only the alpha matters.
            const solid = Colors.black;
            const clear = Colors.transparent;
            return LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: [
                fades.start ? clear : solid,
                solid,
                solid,
                fades.end ? clear : solid,
              ],
              stops: [0, edge, 1 - edge, 1],
            ).createShader(bounds, textDirection: direction);
          },
          child: SingleChildScrollView(
            controller: widget.controller,
            scrollDirection: Axis.horizontal,
            padding:
                widget.padding ??
                EdgeInsets.symmetric(
                  horizontal: AppBreakpoints.margin(context),
                ),
            child: Row(spacing: AppSpace.x2, children: widget.children),
          ),
        ),
      ),
    );
  }
}
