import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// A labelled checkbox. The whole row is the target.
class TTCheckbox extends StatelessWidget {
  const TTCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.subtitle,
    this.padding = TTControlRow.defaultPadding,
  });

  final bool value;

  /// Null disables the row.
  final ValueChanged<bool>? onChanged;
  final String label;
  final String? subtitle;
  final EdgeInsetsGeometry padding;

  static const BorderRadius _radius = BorderRadius.all(
    Radius.circular(AppSpace.x1),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onChanged != null;
    final ink = enabled ? colors.textPrimary : colors.lineStrong;
    return TTControlRow(
      checked: value,
      label: label,
      subtitle: subtitle,
      padding: padding,
      onTap: enabled ? () => onChanged!(!value) : null,
      leading: AnimatedContainer(
        duration: AppMotion.resolve(context, AppMotion.fast),
        width: AppIconSizes.md,
        height: AppIconSizes.md,
        decoration: BoxDecoration(
          color: value ? ink : ink.withValues(alpha: 0),
          borderRadius: _radius,
          border: Border.all(color: value ? ink : colors.lineStrong, width: 2),
        ),
        child: value
            ? Icon(AppIcons.check, size: AppIconSizes.sm, color: colors.canvas)
            : null,
      ),
    );
  }
}

/// The full-width row behind the checkbox, switch and radio: one tap target
/// and one semantics node. State the role with [checked] or [toggled].
class TTControlRow extends StatelessWidget {
  const TTControlRow({
    super.key,
    required this.label,
    required this.onTap,
    this.subtitle,
    this.leading,
    this.trailing,
    this.checked,
    this.toggled,
    this.exclusive,
    this.haptic = true,
    this.padding = defaultPadding,
  });

  static const EdgeInsetsGeometry defaultPadding = EdgeInsets.symmetric(
    vertical: AppSpace.x2,
  );

  static const double _minHeight = 48;

  final String label;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;
  final bool? checked;
  final bool? toggled;

  /// Whether the row is one choice of a group.
  final bool? exclusive;

  /// See [TTTappable.haptic].
  final bool haptic;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final enabled = onTap != null;
    return MergeSemantics(
      child: Semantics(
        enabled: enabled,
        checked: checked,
        toggled: toggled,
        inMutuallyExclusiveGroup: exclusive,
        child: TTTappable(
          onTap: onTap,
          haptic: haptic,
          borderRadius: AppShape.controlRadius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _minHeight),
            child: Padding(
              padding: padding,
              child: Row(
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: AppSpace.x3),
                  ],
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: type.body.copyWith(
                            color: enabled
                                ? colors.textPrimary
                                : colors.textTertiary,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: type.label.copyWith(
                              color: enabled
                                  ? colors.textSecondary
                                  : colors.textTertiary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: AppSpace.x3),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
