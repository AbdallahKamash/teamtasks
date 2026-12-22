import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_checkbox.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// A labelled switch for a setting that applies at once. The whole row is the
/// target.
class TTSwitch extends StatelessWidget {
  const TTSwitch({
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

  static const double _trackWidth = 44;
  static const double _trackHeight = 24;
  static const double _thumb = 16;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onChanged != null;
    final duration = AppMotion.resolve(context, AppMotion.fast);
    final on = enabled ? colors.textPrimary : colors.lineStrong;
    return TTControlRow(
      toggled: value,
      label: label,
      subtitle: subtitle,
      padding: padding,
      onTap: enabled ? () => onChanged!(!value) : null,
      trailing: AnimatedContainer(
        duration: duration,
        width: _trackWidth,
        height: _trackHeight,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.x1),
        decoration: BoxDecoration(
          color: value ? on : colors.surfaceSunken,
          borderRadius: AppShape.pillRadius,
          border: Border.all(color: value ? on : colors.lineStrong),
        ),
        child: AnimatedAlign(
          duration: duration,
          curve: AppMotion.standard,
          alignment: value
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: AnimatedContainer(
            duration: duration,
            width: _thumb,
            height: _thumb,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value
                  ? colors.canvas
                  : (enabled ? colors.textSecondary : colors.lineStrong),
            ),
          ),
        ),
      ),
    );
  }
}
