import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';

enum FieldType { password, email, text }

class MyTextField extends StatefulWidget {
  const MyTextField({
    super.key,
    required this.hintText,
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
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;
    final errorColor = semantic.danger;
    final border = OutlineInputBorder(
      borderSide: widget.hasError
          ? BorderSide(color: errorColor.withValues(alpha: 0.8), width: 1.4)
          : BorderSide(color: semantic.borderSubtle),
      borderRadius: BorderRadius.circular(AppRadii.md),
    );

    return AnimatedBuilder(
      animation: _shake,
      builder: (context, child) {
        final t = _shake.value;
        final dx = math.sin(t * math.pi * 6) * 9 * (1 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: TextFormField(
        textAlign: widget.fieldType == .text ? .start : .end,
        textDirection: widget.fieldType == .text ? .rtl : .ltr,
        controller: widget.controller,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        obscureText: _obscureText,
        autofillHints: widget.autofillHints,
        onChanged: widget.onChanged,
        textInputAction: widget.textInputAction,
        onFieldSubmitted: widget.onSubmitted,
        autocorrect: widget.fieldType == .text,
        cursorColor: scheme.primary,
        cursorHeight: 24,
        keyboardType: widget.fieldType == .password
            ? TextInputType.visiblePassword
            : widget.fieldType == .email
            ? TextInputType.emailAddress
            : .text,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: TextStyle(
            fontSize: 15,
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
          suffixIcon: widget.fieldType == .password
              ? IconButton(
                  tooltip: _obscureText
                      ? 'إظهار كلمة المرور'
                      : 'إخفاء كلمة المرور',
                  icon: Icon(
                    _obscureText ? Icons.visibility : Icons.visibility_off,
                    color: semantic.textMuted,
                  ),
                  onPressed: () {
                    setState(() => _obscureText = !_obscureText);
                  },
                )
              : null,
        ),
        validator: (val) =>
            val == null || val.isEmpty ? 'أدخل ${widget.hintText}' : null,
      ),
    );
  }
}
