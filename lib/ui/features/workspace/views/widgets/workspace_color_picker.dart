import 'dart:async';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/app_dialog.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';

const List<Color> kWorkspacePresetColors = [
  Colors.purple,
  Colors.blue,
  Colors.green,
  Colors.orange,
  Colors.red,
  Colors.pink,
  Colors.teal,
  Colors.indigo,
];

/// Accessible color swatch grid + HSV picker dialog shared by workspace forms.
class WorkspaceColorPicker extends StatelessWidget {
  const WorkspaceColorPicker({
    super.key,
    required this.selectedColor,
    required this.onColorSelected,
    this.enabled = true,
  });

  final Color selectedColor;
  final ValueChanged<Color> onColorSelected;
  final bool enabled;

  bool _matchesColor(Color a, Color b) =>
      ColorUtils.colorToHex(a) == ColorUtils.colorToHex(b);

  void _openDialog(BuildContext context) {
    final l10n = context.l10n;
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(AppHaptics.selection());
    Color picked = selectedColor;
    unawaited(
      showAppDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.colorPickerTitle, textAlign: TextAlign.center),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: picked,
              onColorChanged: (color) => picked = color,
              enableAlpha: false,
              displayThumbColor: true,
              labelTypes: const [],
              pickerAreaHeightPercent: 0.8,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.cancelLabel),
            ),
            FilledButton(
              onPressed: () {
                unawaited(AppHaptics.selection());
                onColorSelected(picked);
                Navigator.of(dialogContext).pop();
              },
              child: Text(l10n.applyLabel),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final matchesPreset = kWorkspacePresetColors.any(
      (c) => _matchesColor(c, selectedColor),
    );

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        ...kWorkspacePresetColors.map((color) {
          final isSelected = _matchesColor(color, selectedColor);
          return Semantics(
            button: true,
            selected: isSelected,
            label: l10n.workspaceColorLabel,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              onTap: enabled
                  ? () {
                      unawaited(AppHaptics.selection());
                      onColorSelected(color);
                    }
                  : null,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: isSelected
                      ? Border.all(color: scheme.onSurface, width: 3)
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.28),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: isSelected
                    ? const Icon(Icons.check_rounded, color: Colors.white)
                    : null,
              ),
            ),
          );
        }),
        Semantics(
          button: true,
          selected: !matchesPreset,
          label: l10n.colorPickerCustomLabel,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            onTap: enabled ? () => _openDialog(context) : null,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: const SweepGradient(
                  colors: [
                    Colors.red,
                    Colors.orange,
                    Colors.yellow,
                    Colors.green,
                    Colors.blue,
                    Colors.indigo,
                    Colors.purple,
                    Colors.red,
                  ],
                ),
                shape: BoxShape.circle,
                border: !matchesPreset
                    ? Border.all(color: scheme.onSurface, width: 3)
                    : null,
              ),
              child: Icon(
                !matchesPreset ? Icons.check_rounded : Icons.colorize_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
