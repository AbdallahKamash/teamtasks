import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// An icon-only button with a target of at least 48 × 48 dp.
///
/// [label] is both the semantic label and the tooltip. When [selected] the
/// button is filled with ink and reports the selected state.
class TTIconButton extends StatelessWidget {
  const TTIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.variant = TTButtonVariant.ghost,
    this.selected = false,
    this.size = TTButtonSize.md,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final TTButtonVariant variant;
  final bool selected;
  final TTButtonSize size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      // The label is already on the button; twice would be read twice.
      excludeFromSemantics: true,
      child: TextButton(
        onPressed: withSelectionHaptic(onPressed),
        clipBehavior: Clip.none,
        style: ttButtonStyle(
          context,
          variant: selected ? TTButtonVariant.primary : variant,
          enabled: onPressed != null,
          minimumSize: Size.square(size.height),
          padding: EdgeInsets.zero,
        ),
        child: Semantics(
          label: label,
          // Null when off, so that plain buttons are not read as unselected.
          selected: selected ? true : null,
          child: Icon(
            icon,
            size: switch (size) {
              TTButtonSize.sm => AppIconSizes.sm,
              TTButtonSize.md => AppIconSizes.md,
              TTButtonSize.lg => AppIconSizes.lg,
            },
          ),
        ),
      ),
    );
  }
}
