import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// One option of a [TTSegmented].
class TTSegment<T> {
  const TTSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// A choice between two to four options of equal width. The selected one is
/// filled with ink.
class TTSegmented<T> extends StatelessWidget {
  const TTSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.semanticLabel,
  }) : assert(
         segments.length >= 2 && segments.length <= 4,
         'Use TTSelect for more than four options.',
       );

  final List<TTSegment<T>> segments;
  final T selected;

  /// Null disables every segment. Not called for the segment already selected.
  final ValueChanged<T>? onChanged;

  /// Names the group for screen readers.
  final String? semanticLabel;

  static const double _minHeight = 48;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: AppShape.controlRadius,
          border: Border.all(
            color: onChanged == null ? colors.line : colors.lineStrong,
          ),
        ),
        child: ClipRRect(
          borderRadius: AppShape.controlRadius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _minHeight),
            // Every segment is as tall as the tallest label.
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, segment) in segments.indexed)
                    Expanded(child: _segment(context, segment, index)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _segment(BuildContext context, TTSegment<T> segment, int index) {
    final colors = context.colors;
    final enabled = onChanged != null;
    final isSelected = segment.value == selected;
    final (fill, ink) = switch ((isSelected, enabled)) {
      (true, true) => (colors.textPrimary, colors.canvas),
      (true, false) => (colors.line, colors.textTertiary),
      (false, true) => (
        colors.textPrimary.withValues(alpha: 0),
        colors.textPrimary,
      ),
      (false, false) => (colors.line.withValues(alpha: 0), colors.textTertiary),
    };
    // A rule separates two unselected neighbours; the fill does it otherwise.
    final ruled =
        index > 0 && !isSelected && segments[index - 1].value != selected;

    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: enabled,
        selected: isSelected,
        inMutuallyExclusiveGroup: true,
        child: TTTappable(
          onTap: enabled
              ? () {
                  if (!isSelected) onChanged!(segment.value);
                }
              : null,
          haptic: !isSelected,
          color: fill,
          overlayInk: ink,
          focusColor: ink,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: ruled ? BorderSide(color: colors.line) : BorderSide.none,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.x2,
                vertical: AppSpace.x2,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (segment.icon != null) ...[
                    Icon(segment.icon, size: AppIconSizes.sm, color: ink),
                    const SizedBox(width: AppSpace.x1),
                  ],
                  Flexible(
                    child: Text(
                      segment.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: context.type.label.copyWith(color: ink),
                    ),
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
