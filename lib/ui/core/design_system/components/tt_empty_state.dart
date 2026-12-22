import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// Says why there is nothing here and what to do about it: one line icon, one
/// sentence, one action.
class TTEmptyState extends StatelessWidget {
  const TTEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  }) : assert((actionLabel == null) == (onAction == null));

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return TTStateLayout(
      icon: icon,
      iconColor: context.colors.textSecondary,
      title: title,
      message: message,
      action: actionLabel == null
          ? null
          : TTButton(label: actionLabel!, onPressed: onAction),
    );
  }
}

/// The arrangement shared by the empty and the error state.
///
/// Centred only when it is given the whole height of a compact screen.
/// Everywhere else (in a list, or on a wide layout) it starts at the start
/// margin like any other content.
class TTStateLayout extends StatelessWidget {
  const TTStateLayout({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    this.message,
    this.details,
    this.action,
  });

  /// Longer lines are hard to read, most of all centred ones.
  static const double _maxWidth = 440;

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? message;
  final String? details;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final compact = context.windowClass == WindowClass.compact;
    return LayoutBuilder(
      builder: (context, constraints) {
        final centred = compact && constraints.hasBoundedHeight;
        final content = Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppBreakpoints.margin(context),
            vertical: AppSpace.x8,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: _content(context, centred: centred),
          ),
        );
        if (!constraints.hasBoundedHeight) {
          return Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: 1,
            child: content,
          );
        }
        // Scrolls when large text needs more than the screen.
        return SingleChildScrollView(
          primary: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Align(
              alignment: centred
                  ? Alignment.center
                  : AlignmentDirectional.topStart,
              heightFactor: 1,
              child: content,
            ),
          ),
        );
      },
    );
  }

  Widget _content(BuildContext context, {required bool centred}) {
    final colors = context.colors;
    final type = context.type;
    final align = centred ? TextAlign.center : TextAlign.start;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: centred
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Icon(icon, size: AppIconSizes.lg, color: iconColor),
        const SizedBox(height: AppSpace.x3),
        Text(title, style: type.heading, textAlign: align),
        if (message != null) ...[
          const SizedBox(height: AppSpace.x1),
          Text(
            message!,
            style: type.body.copyWith(color: colors.textSecondary),
            textAlign: align,
          ),
        ],
        if (details != null) ...[
          const SizedBox(height: AppSpace.x2),
          Text(details!, style: type.caption, textAlign: align),
        ],
        if (action != null) ...[const SizedBox(height: AppSpace.x5), action!],
      ],
    );
  }
}
