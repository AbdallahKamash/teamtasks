import 'dart:async';

import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/written_direction.dart';

/// A labelled text input. The label sits above the field and the error below
/// it, so neither ever covers what was typed.
///
/// Inside a `Form` it validates, saves and resets like any other form field.
/// [errorText] shows an error decided elsewhere and wins over [validator].
class TTTextField extends StatefulWidget {
  const TTTextField({
    super.key,
    required this.label,
    this.showLabel = true,
    this.hint,
    this.helper,
    this.errorText,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.prefix,
    this.suffix,
    this.obscure = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.textDirection,
    this.autofillHints,
    this.inputFormatters,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
    this.showCounter = true,
    this.validator,
    this.autovalidateMode,
    this.onChanged,
    this.onSubmitted,
    this.onSaved,
  }) : assert(
         controller == null || initialValue == null,
         'Set the initial text on the controller instead.',
       );

  final String label;

  /// Whether the label is drawn. It is always read by screen readers, so hide
  /// it only when an icon and a hint already say what the field is for.
  final bool showLabel;
  final String? hint;
  final String? helper;
  final String? errorText;
  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final Widget? prefix;
  final Widget? suffix;

  /// Hides the text and adds a button that reveals it.
  final bool obscure;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;

  /// Overrides the direction of the typed text. By default emails, links,
  /// numbers and passwords are left-to-right in every language, and anything
  /// else runs in the direction of its first letter. An empty field follows
  /// the page.
  final TextDirection? textDirection;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final int? minLines;

  /// Null lets the field grow with its text.
  final int? maxLines;
  final int? maxLength;

  /// Whether to show the counter when [maxLength] is set.
  final bool showCounter;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldSetter<String>? onSaved;

  @override
  State<TTTextField> createState() => _TTTextFieldState();
}

class _TTTextFieldState extends State<TTTextField> {
  final _field = GlobalKey<FormFieldState<String>>();
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
  late final String _initialText;
  bool _revealed = false;

  TextEditingController get _controller => widget.controller ?? _ownController!;
  FocusNode get _focusNode => widget.focusNode ?? _ownFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _ownController = TextEditingController(text: widget.initialValue);
    }
    if (widget.focusNode == null) _ownFocusNode = FocusNode();
    _initialText = _controller.text;
    _controller.addListener(_syncFormField);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(TTTextField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      final previous = old.controller ?? _ownController!;
      previous.removeListener(_syncFormField);
      if (widget.controller == null) {
        _ownController = TextEditingController.fromValue(previous.value);
      } else if (old.controller == null) {
        _ownController!.dispose();
        _ownController = null;
      }
      _controller.addListener(_syncFormField);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncFormField();
      });
    }
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocusNode!).removeListener(_onFocusChanged);
      if (widget.focusNode == null) {
        _ownFocusNode = FocusNode();
      } else if (old.focusNode == null) {
        _ownFocusNode!.dispose();
        _ownFocusNode = null;
      }
      _focusNode.addListener(_onFocusChanged);
    }
    if (!widget.obscure) _revealed = false;
  }

  @override
  void dispose() {
    _controller.removeListener(_syncFormField);
    _focusNode.removeListener(_onFocusChanged);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  void _syncFormField() {
    final field = _field.currentState;
    if (field != null && field.value != _controller.text) {
      field.didChange(_controller.text);
    }
  }

  void _onFocusChanged() => setState(() {});

  bool get _isLtrContent {
    if (widget.obscure) return true;
    final type = widget.keyboardType?.index;
    return type != null &&
        const [
          TextInputType.emailAddress,
          TextInputType.url,
          TextInputType.phone,
          TextInputType.number,
          TextInputType.datetime,
          TextInputType.visiblePassword,
        ].any((ltr) => ltr.index == type);
  }

  bool get _isPlainText =>
      widget.obscure || widget.keyboardType == TextInputType.emailAddress;

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      key: _field,
      initialValue: _initialText,
      enabled: widget.enabled,
      forceErrorText: widget.errorText,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      onSaved: widget.onSaved,
      onReset: () => _controller.text = _initialText,
      builder: (field) => TTFieldFrame(
        label: widget.showLabel ? widget.label : null,
        helper: widget.helper,
        errorText: field.errorText,
        announceError: !_announcedByForm(context),
        focused: _focusNode.hasFocus,
        counter: widget.maxLength != null && widget.showCounter
            ? _counter(context)
            : null,
        child: _content(context, hasError: field.hasError),
      ),
    );
  }

  /// `Form.validate` announces its errors itself where the platform supports
  /// announcements; a live region would then be read twice. Errors that arise
  /// any other way are not announced by anyone else.
  bool _announcedByForm(BuildContext context) {
    final mode = widget.autovalidateMode;
    return widget.errorText == null &&
        MediaQuery.supportsAnnounceOf(context) &&
        Form.maybeOf(context) != null &&
        (mode == null || mode == AutovalidateMode.disabled);
  }

  Widget _counter(BuildContext context) => ValueListenableBuilder(
    valueListenable: _controller,
    builder: (context, value, _) => Text(
      '${value.text.characters.length}/${widget.maxLength}',
      style: context.type.caption.tabular,
    ),
  );

  Widget _content(BuildContext context, {required bool hasError}) {
    final colors = context.colors;
    final type = context.type;
    final ambient = Directionality.of(context);
    // Null when the text itself decides.
    final fixed =
        widget.textDirection ?? (_isLtrContent ? TextDirection.ltr : null);
    // The form field rebuilds with every change of the text.
    final direction = fixed ?? writtenDirection(_controller.text) ?? ambient;
    const noBorder = InputBorder.none;

    return Row(
      children: [
        if (widget.prefix case final prefix?)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: AppSpace.x3),
            child: IconTheme.merge(
              data: IconThemeData(
                color: colors.textSecondary,
                size: AppIconSizes.md,
              ),
              child: prefix,
            ),
          ),
        Expanded(
          child: Semantics(
            label: widget.label,
            validationResult: hasError
                ? SemanticsValidationResult.invalid
                : SemanticsValidationResult.none,
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              enabled: widget.enabled,
              readOnly: widget.readOnly,
              autofocus: widget.autofocus,
              obscureText: widget.obscure && !_revealed,
              autocorrect: !_isPlainText,
              enableSuggestions: !_isPlainText,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              textCapitalization: widget.textCapitalization,
              autofillHints: widget.enabled ? widget.autofillHints : null,
              inputFormatters: widget.inputFormatters,
              minLines: widget.obscure ? null : widget.minLines,
              maxLines: widget.obscure ? 1 : widget.maxLines,
              maxLength: widget.maxLength,
              // Drawn by the frame.
              buildCounter:
                  (
                    _, {
                    required currentLength,
                    required isFocused,
                    required maxLength,
                  }) => null,
              textDirection: direction,
              // What is always left-to-right keeps to the start edge of the
              // page. Free text starts where its own script does.
              textAlign: fixed == null || fixed == ambient
                  ? TextAlign.start
                  : (ambient == TextDirection.rtl
                        ? TextAlign.right
                        : TextAlign.left),
              style: type.body.copyWith(
                color: widget.enabled
                    ? colors.textPrimary
                    : colors.textTertiary,
              ),
              decoration: InputDecoration(
                filled: false,
                isDense: true,
                border: noBorder,
                enabledBorder: noBorder,
                disabledBorder: noBorder,
                focusedBorder: noBorder,
                contentPadding: ttFieldContentPadding,
                hintText: widget.hint,
                hintTextDirection: ambient,
                hintStyle: type.body.copyWith(color: colors.textTertiary),
              ),
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
            ),
          ),
        ),
        if (widget.suffix case final suffix?)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpace.x3),
            child: IconTheme.merge(
              data: IconThemeData(
                color: colors.textSecondary,
                size: AppIconSizes.md,
              ),
              child: suffix,
            ),
          ),
        if (widget.obscure)
          TTIconButton(
            icon: _revealed ? AppIcons.eyeOff : AppIcons.eye,
            label: _revealed
                ? context.l10n.authHidePasswordTooltip
                : context.l10n.authShowPasswordTooltip,
            onPressed: widget.enabled
                ? () => setState(() => _revealed = !_revealed)
                : null,
          ),
      ],
    );
  }
}

/// The space between a field's border and its text.
const EdgeInsets ttFieldContentPadding = EdgeInsets.symmetric(
  horizontal: AppSpace.x4,
  vertical: AppSpace.x3,
);

/// The parts every field-like control shares: label above, sunken box with its
/// border, and helper or error below.
///
/// The label is not in the semantics tree: [child] must carry it, so that the
/// control is announced once with its name.
class TTFieldFrame extends StatelessWidget {
  const TTFieldFrame({
    super.key,
    required this.label,
    required this.child,
    this.helper,
    this.errorText,
    this.counter,
    this.focused = false,
    this.announceError = true,
  });

  static const double _restingBorder = 1;
  static const double _focusedBorder = 2;
  static const double _minHeight = 48;

  /// Drawn above the box; nothing is drawn when null.
  final String? label;
  final Widget child;
  final String? helper;
  final String? errorText;
  final Widget? counter;
  final bool focused;

  /// Whether the error is a live region.
  final bool announceError;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final hasError = errorText != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null) ...[
          ExcludeSemantics(child: Text(label!, style: type.label)),
          const SizedBox(height: AppSpace.x2),
        ],
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceSunken,
            borderRadius: AppShape.controlRadius,
          ),
          child: DecoratedBox(
            // Painted over the content and outside layout, so the width can
            // change without moving anything.
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: AppShape.controlRadius,
              border: Border.all(
                color: hasError
                    ? colors.signal
                    : (focused ? colors.focus : colors.lineStrong),
                width: focused ? _focusedBorder : _restingBorder,
              ),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _minHeight),
              child: child,
            ),
          ),
        ),
        _FieldFoot(
          helper: helper,
          errorText: errorText,
          announceError: announceError,
          counter: counter,
        ),
      ],
    );
  }
}

/// What stands below the box. An error fades in while its room grows; when it
/// goes, it goes at once and the room closes after it.
class _FieldFoot extends StatefulWidget {
  const _FieldFoot({
    required this.helper,
    required this.errorText,
    required this.announceError,
    required this.counter,
  });

  final String? helper;
  final String? errorText;
  final bool announceError;
  final Widget? counter;

  @override
  State<_FieldFoot> createState() => _FieldFootState();
}

class _FieldFootState extends State<_FieldFoot>
    with SingleTickerProviderStateMixin {
  /// An error that is there from the start does not move.
  late final AnimationController _fade = AnimationController(
    vsync: this,
    value: 1,
  );
  late final Animation<double> _opacity = _fade.drive(
    CurveTween(curve: AppMotion.enter),
  );

  @override
  void didUpdateWidget(_FieldFoot old) {
    super.didUpdateWidget(old);
    if (widget.errorText == null || old.errorText != null) return;
    final duration = AppMotion.resolve(context, AppMotion.fast);
    if (duration == Duration.zero) {
      _fade.value = 1;
    } else {
      _fade.duration = duration;
      unawaited(_fade.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = widget.errorText;
    final helper = widget.helper;
    final counter = widget.counter;
    final below = error != null
        ? FadeTransition(
            opacity: _opacity,
            // Read out as soon as it is there.
            alwaysIncludeSemantics: true,
            child: _FieldError(text: error, live: widget.announceError),
          )
        : (helper == null ? null : Text(helper, style: context.type.caption));
    final foot = below == null && counter == null
        ? const SizedBox(width: double.infinity)
        : Padding(
            padding: const EdgeInsets.only(top: AppSpace.x1),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: below ?? const SizedBox.shrink()),
                if (counter != null) ...[
                  const SizedBox(width: AppSpace.x3),
                  // The text field reports its own length.
                  ExcludeSemantics(child: counter),
                ],
              ],
            ),
          );
    if (AppMotion.reduced(context)) return foot;
    return AnimatedSize(
      duration: AppMotion.fast,
      curve: AppMotion.enter,
      alignment: AlignmentDirectional.topStart,
      child: foot,
    );
  }
}

class _FieldError extends StatelessWidget {
  const _FieldError({required this.text, required this.live});

  final String text;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.signalText;
    final style = context.type.caption.copyWith(color: color);
    // Centres the icon on the first line at any text size.
    final lineHeight = MediaQuery.textScalerOf(
      context,
    ).scale(style.fontSize! * style.height!);
    return Semantics(
      container: true,
      liveRegion: live,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: lineHeight < AppIconSizes.sm ? null : lineHeight,
            child: Icon(AppIcons.error, size: AppIconSizes.sm, color: color),
          ),
          const SizedBox(width: AppSpace.x1),
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
  }
}
