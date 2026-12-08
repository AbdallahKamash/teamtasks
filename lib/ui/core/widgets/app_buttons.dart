import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';

/// Primary CTA button with built-in loading state, ripple, and >=48dp height.
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;
    final child = isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          )
        : Text(label);

    return SizedBox(
      width: double.infinity,
      child: icon != null && !isLoading
          ? FilledButton.icon(
              onPressed: effectiveOnPressed,
              icon: Icon(icon, size: 20),
              label: child,
            )
          : FilledButton(
              onPressed: effectiveOnPressed,
              child: child,
            ),
    );
  }
}

/// Secondary outlined button with built-in loading state and >=48dp height.
class AppOutlinedButton extends StatelessWidget {
  const AppOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.foregroundColor,
    this.borderColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final Color? foregroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;
    final style = OutlinedButton.styleFrom(
      foregroundColor: foregroundColor,
      side: borderColor != null ? BorderSide(color: borderColor!) : null,
    );
    final child = isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: foregroundColor ?? Theme.of(context).colorScheme.primary,
            ),
          )
        : Text(label);

    return SizedBox(
      width: double.infinity,
      child: icon != null && !isLoading
          ? OutlinedButton.icon(
              onPressed: effectiveOnPressed,
              style: style,
              icon: Icon(icon, size: 20),
              label: child,
            )
          : OutlinedButton(
              onPressed: effectiveOnPressed,
              style: style,
              child: child,
            ),
    );
  }
}

/// Outlined destructive button styled with the theme's danger token.
class AppDangerButton extends StatelessWidget {
  const AppDangerButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final danger = context.semanticColors.danger;
    return AppOutlinedButton(
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      icon: icon,
      foregroundColor: danger,
      borderColor: danger,
    );
  }
}
