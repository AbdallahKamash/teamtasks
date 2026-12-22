import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/workspace_plate.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/color_picker/workspace_palette.dart';

/// Picks the colour of a workspace plate: one named swatch per colour, a check
/// on the chosen one.
class WorkspaceColorField extends StatelessWidget {
  const WorkspaceColorField({
    super.key,
    required this.value,
    required this.onChanged,
    this.current,
  });

  final Color value;

  /// Null disables the swatches.
  final ValueChanged<Color>? onChanged;

  /// The colour the workspace has now. It gets a swatch of its own when the
  /// palette does not have it, as with one picked in an earlier version.
  final Color? current;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.workspaceColorLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpace.x2,
        children: [
          ExcludeSemantics(
            child: Text(l10n.workspaceColorLabel, style: context.type.label),
          ),
          Wrap(
            spacing: AppSpace.x1,
            runSpacing: AppSpace.x1,
            children: [
              for (final (color, label) in [
                if (current case final current?
                    when !WorkspaceColor.contains(current))
                  (current, l10n.wspColorCurrent),
                for (final entry in WorkspaceColor.values)
                  (entry.color, entry.label(l10n)),
              ])
                _Swatch(
                  color: color,
                  label: label,
                  isSelected: isSameColor(color, value),
                  onTap: onChanged == null ? null : () => onChanged!(color),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  static const double _target = 48;

  /// The ring and the paper between it and the colour.
  static const double _ring = 2;

  final Color color;
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        label: label,
        checked: isSelected,
        inMutuallyExclusiveGroup: true,
        enabled: onTap != null,
        child: TTTappable(
          borderRadius: AppShape.containerRadius,
          focusRadius: AppShape.container,
          focusOffset: TTFocusRing.outside,
          onTap: onTap,
          child: AnimatedContainer(
            duration: AppMotion.resolve(context, AppMotion.fast),
            width: _target,
            height: _target,
            padding: const EdgeInsets.all(_ring),
            decoration: BoxDecoration(
              borderRadius: AppShape.containerRadius,
              border: Border.all(
                color: isSelected
                    ? context.colors.textPrimary
                    : context.colors.textPrimary.withValues(alpha: 0),
                width: _ring,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: AppShape.controlRadius,
              ),
              child: isSelected
                  ? Icon(
                      AppIcons.check,
                      size: AppIconSizes.md,
                      color: WorkspacePlate.foregroundFor(color),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
