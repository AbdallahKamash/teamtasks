import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

enum TTTagTone {
  neutral,

  /// Only for what needs the reader; at most one signal element per row.
  signal,
  positive,
  caution,
}

/// A small, non-interactive label on a quiet background.
class TTTag extends StatelessWidget {
  const TTTag({
    super.key,
    required this.label,
    this.icon,
    this.tone = TTTagTone.neutral,
  });

  final String label;
  final IconData? icon;
  final TTTagTone tone;

  static const double _verticalPadding = 2;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (background, foreground) = switch (tone) {
      TTTagTone.neutral => (colors.surfaceSunken, colors.textSecondary),
      TTTagTone.signal => (colors.signalSubtle, colors.signalText),
      TTTagTone.positive => (colors.positiveSubtle, colors.positive),
      TTTagTone.caution => (colors.cautionSubtle, colors.caution),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppShape.controlRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.x2,
          vertical: _verticalPadding,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpace.x1,
          children: [
            if (icon != null)
              Icon(
                icon,
                size: AppIconSizes.sm,
                color: foreground,
                applyTextScaling: true,
              ),
            Flexible(
              child: Text(
                label,
                style: context.type.caption.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
