import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/live_message.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

enum TTBannerTone { info, caution, signal, positive, offline }

/// A full-width strip about the state of the screen or the app. It stays until
/// that state ends or the person dismisses it.
class TTBanner extends StatelessWidget {
  const TTBanner({
    super.key,
    required this.message,
    this.tone = TTBannerTone.info,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
    this.icon,
  }) : assert((actionLabel == null) == (onAction == null));

  static const double _minHeight = 48;

  final String message;
  final TTBannerTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onDismiss;

  /// Replaces the tone's own icon.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final margin = AppBreakpoints.margin(context);
    final (background, foreground, toneIcon) = switch (tone) {
      TTBannerTone.info => (
        colors.surfaceSunken,
        colors.textPrimary,
        AppIcons.info,
      ),
      TTBannerTone.caution => (
        colors.cautionSubtle,
        colors.caution,
        AppIcons.warning,
      ),
      TTBannerTone.signal => (
        colors.signalSubtle,
        colors.signalText,
        AppIcons.error,
      ),
      TTBannerTone.positive => (
        colors.positiveSubtle,
        colors.positive,
        AppIcons.check,
      ),
      TTBannerTone.offline => (
        colors.cautionSubtle,
        colors.caution,
        AppIcons.offline,
      ),
    };

    final style = context.type.label.copyWith(color: foreground);
    final line =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    // The height of a one-line banner. The icon is centred in it, which keeps
    // it beside the first line when the message wraps.
    final firstRow = math.max(_minHeight, line + 2 * AppSpace.x3);
    final text = Padding(
      padding: EdgeInsets.symmetric(vertical: (firstRow - line) / 2),
      child: LiveMessage(
        message: message,
        assertive: tone == TTBannerTone.signal,
        child: Text(message, style: style),
      ),
    );
    final action = actionLabel == null
        ? null
        : TTButton(
            label: actionLabel!,
            onPressed: onAction,
            variant: TTButtonVariant.ghost,
            size: TTButtonSize.sm,
          );
    // Beside the text there would be no room left for the text.
    final actionBelow =
        action != null &&
        context.windowClass == WindowClass.compact &&
        (onDismiss != null || MediaQuery.textScalerOf(context).scale(10) > 13);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: ColoredBox(
        color: background,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: _minHeight,
            minWidth: double.infinity,
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: margin,
              end: onDismiss != null
                  ? margin - (48 - AppIconSizes.md) / 2
                  : action != null && !actionBelow
                  ? margin - TTButtonSize.sm.horizontalPadding
                  : margin,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: firstRow,
                  child: Icon(
                    icon ?? toneIcon,
                    size: AppIconSizes.md,
                    color: foreground,
                  ),
                ),
                const SizedBox(width: AppSpace.x3),
                Expanded(
                  child: actionBelow
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            text,
                            // Undoes the button's padding, so that its label
                            // lines up with the message.
                            Transform.translate(
                              offset: Offset(
                                (context.isRtl ? 1 : -1) *
                                    TTButtonSize.sm.horizontalPadding,
                                -AppSpace.x2,
                              ),
                              child: action,
                            ),
                          ],
                        )
                      : text,
                ),
                if (action != null && !actionBelow) ...[
                  const SizedBox(width: AppSpace.x2),
                  action,
                ],
                if (onDismiss != null)
                  TTIconButton(
                    icon: AppIcons.close,
                    label: context.l10n.dsLayoutDismiss,
                    onPressed: onDismiss,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
