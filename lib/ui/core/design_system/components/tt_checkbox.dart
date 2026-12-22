import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// A labelled checkbox. The whole row is the target.
class TTCheckbox extends StatefulWidget {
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

  @override
  State<TTCheckbox> createState() => _TTCheckboxState();
}

class _TTCheckboxState extends State<TTCheckbox>
    with SingleTickerProviderStateMixin {
  static const BorderRadius _radius = BorderRadius.all(
    Radius.circular(AppSpace.x1),
  );

  /// How much of the check mark is drawn.
  late final AnimationController _check = AnimationController(
    vsync: this,
    duration: AppMotion.fast,
    value: 1,
  );

  @override
  void didUpdateWidget(TTCheckbox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value && !oldWidget.value) _check.forward(from: 0).ignore();
  }

  @override
  void dispose() {
    _check.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final value = widget.value;
    final onChanged = widget.onChanged;
    final enabled = onChanged != null;
    final ink = enabled ? colors.textPrimary : colors.lineStrong;
    final mark = Icon(
      AppIcons.check,
      size: AppIconSizes.sm,
      color: colors.canvas,
    );
    return TTControlRow(
      checked: value,
      label: widget.label,
      subtitle: widget.subtitle,
      padding: widget.padding,
      onTap: enabled ? () => onChanged(!value) : null,
      leading: AnimatedContainer(
        duration: AppMotion.fast,
        width: AppIconSizes.md,
        height: AppIconSizes.md,
        decoration: BoxDecoration(
          color: value ? ink : ink.withValues(alpha: 0),
          borderRadius: _radius,
          border: Border.all(color: value ? ink : colors.lineStrong, width: 2),
        ),
        child: !value
            ? null
            : AppMotion.reduced(context)
            ? FadeTransition(opacity: _check, child: mark)
            : ClipRect(clipper: _Drawn(_check), child: mark),
      ),
    );
  }
}

/// Uncovers the check mark the way a hand writes it: from its left end, in
/// Arabic too.
class _Drawn extends CustomClipper<Rect> {
  _Drawn(this.progress) : super(reclip: progress);

  final Animation<double> progress;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(
    0,
    0,
    size.width * AppMotion.standard.transform(progress.value),
    size.height,
  );

  @override
  bool shouldReclip(_Drawn oldClipper) => oldClipper.progress != progress;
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
