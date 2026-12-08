import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';

enum FieldType { password, email, text }

class MyTextField extends StatefulWidget {
  const MyTextField({
    super.key,
    required this.hintText,
    this.labelText,
    this.prefixIcon,
    this.fieldType = .text,
    this.controller,
    this.focusNode,
    this.autofillHints,
    this.hasError = false,
    this.errorTick = 0,
    this.onChanged,
    this.textInputAction,
    this.onSubmitted,
    this.autofocus = false,
  });

  final String hintText;
  final String? labelText;
  final IconData? prefixIcon;
  final FieldType fieldType;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final Iterable<String>? autofillHints;

  /// Tints the field red.
  final bool hasError;

  /// Bump this while [hasError] is true to shake the field again.
  final int errorTick;

  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  @override
  State<MyTextField> createState() => _MyTextFieldState();
}

class _MyTextFieldState extends State<MyTextField>
    with SingleTickerProviderStateMixin {
  late bool _obscureText;
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  );

  @override
  void initState() {
    super.initState();
    _obscureText = widget.fieldType == .password;
  }

  @override
  void didUpdateWidget(covariant MyTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hasError &&
        (!oldWidget.hasError || widget.errorTick != oldWidget.errorTick)) {
      if (!MediaQuery.disableAnimationsOf(context)) {
        _shake.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ambientDir = Directionality.of(context);
    final isRtl = ambientDir == TextDirection.rtl;
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;
    final errorColor = semantic.danger;
    final border = OutlineInputBorder(
      borderSide: widget.hasError
          ? BorderSide(color: errorColor.withValues(alpha: 0.8), width: 1.4)
          : BorderSide(color: semantic.borderSubtle),
      borderRadius: BorderRadius.circular(AppRadii.md),
    );

    final isBiDiLtrInput = widget.fieldType != .text;
    final resolvedTextDir = isBiDiLtrInput ? TextDirection.ltr : ambientDir;
    final resolvedTextAlign = isBiDiLtrInput
        ? (isRtl ? TextAlign.right : TextAlign.left)
        : TextAlign.start;

    return AnimatedBuilder(
      animation: _shake,
      builder: (context, child) {
        final t = _shake.value;
        final dx = math.sin(t * math.pi * 6) * 9 * (1 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: TextFormField(
        textAlign: resolvedTextAlign,
        textDirection: resolvedTextDir,
        controller: widget.controller,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        obscureText: _obscureText,
        autofillHints: widget.autofillHints,
        onChanged: widget.onChanged,
        textInputAction: widget.textInputAction,
        onFieldSubmitted: widget.onSubmitted,
        autocorrect: widget.fieldType == .text,
        enableSuggestions: widget.fieldType == .text,
        cursorColor: scheme.primary,
        keyboardType: widget.fieldType == .password
            ? TextInputType.visiblePassword
            : widget.fieldType == .email
            ? TextInputType.emailAddress
            : .text,
        style: TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        decoration: InputDecoration(
          labelText: widget.labelText,
          hintText: widget.hintText,
          hintTextDirection: ambientDir,
          alignLabelWithHint: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 16,
          ),
          hintStyle: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w400,
            color: widget.hasError
                ? errorColor.withValues(alpha: 0.8)
                : semantic.textMuted,
          ),
          filled: true,
          fillColor: widget.hasError
              ? errorColor.withValues(alpha: 0.08)
              : scheme.surface,
          enabledBorder: border,
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: widget.hasError ? errorColor : scheme.primary,
              width: 1.8,
            ),
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          prefixIcon: widget.prefixIcon != null
              ? Icon(
                  widget.prefixIcon,
                  color: widget.hasError ? errorColor : semantic.textMuted,
                  size: 20,
                )
              : null,
          suffixIcon: widget.fieldType == .password
              ? IconButton(
                  tooltip: _obscureText
                      ? l10n.authShowPasswordTooltip
                      : l10n.authHidePasswordTooltip,
                  icon: Icon(
                    _obscureText
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: semantic.textMuted,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() => _obscureText = !_obscureText);
                  },
                )
              : null,
        ),
        validator: (val) => val == null || val.isEmpty
            ? l10n.authFieldEnterHint(widget.labelText ?? widget.hintText)
            : null,
      ),
    );
  }
}
