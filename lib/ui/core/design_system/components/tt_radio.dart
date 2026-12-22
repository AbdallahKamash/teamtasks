import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_checkbox.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// One labelled choice of a group. It is on when [value] equals [groupValue].
/// The whole row is the target.
class TTRadio<T> extends StatelessWidget {
  const TTRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    required this.label,
    this.subtitle,
    this.padding = TTControlRow.defaultPadding,
  });

  final T value;
  final T? groupValue;

  /// Null disables the row.
  final ValueChanged<T>? onChanged;
  final String label;
  final String? subtitle;
  final EdgeInsetsGeometry padding;

  static const double _dot = 10;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onChanged != null;
    final selected = value == groupValue;
    final duration = AppMotion.resolve(context, AppMotion.fast);
    final ink = enabled ? colors.textPrimary : colors.lineStrong;
    return TTControlRow(
      checked: selected,
      exclusive: true,
      haptic: !selected,
      label: label,
      subtitle: subtitle,
      padding: padding,
      onTap: enabled ? () => onChanged!(value) : null,
      leading: AnimatedContainer(
        duration: duration,
        width: AppIconSizes.md,
        height: AppIconSizes.md,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? ink : colors.lineStrong,
            width: 2,
          ),
        ),
        child: AnimatedContainer(
          duration: duration,
          width: _dot,
          height: _dot,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? ink : ink.withValues(alpha: 0),
          ),
        ),
      ),
    );
  }
}
