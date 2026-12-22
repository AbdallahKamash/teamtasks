import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/semantics.dart' show SemanticsValidationResult;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// One option of a [TTSelect].
class TTOption<T> {
  const TTOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.leading,
  });

  final T value;
  final String label;
  final String? subtitle;

  /// An avatar, plate or glyph. Decorative: [label] says what it means.
  final Widget? leading;
}

/// A field that picks one value from a list.
///
/// The list opens as a sheet on compact windows and as a popover under the
/// field on wider ones. It can be searched when there are more than
/// [searchThreshold] options.
class TTSelect<T> extends StatelessWidget {
  const TTSelect({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.placeholder,
    this.helper,
    this.errorText,
    this.allowNone = false,
    this.noneLabel,
    this.focusNode,
  });

  static const int searchThreshold = 7;

  final String label;
  final List<TTOption<T>> options;

  /// Null, or a value that is not in [options], shows [placeholder].
  final T? value;

  /// Null disables the field. Receives null when "none" is chosen, which
  /// needs [allowNone].
  final ValueChanged<T?>? onChanged;
  final String? placeholder;
  final String? helper;
  final String? errorText;

  /// Adds a first option that clears the value.
  final bool allowNone;

  /// Names the "none" option, such as "Anyone".
  final String? noneLabel;

  /// Lets a form move the focus here, as to the first invalid field.
  final FocusNode? focusNode;

  Future<void> _open(BuildContext context) async {
    // Wrapped, so that choosing "none" differs from dismissing the list.
    final picked = await showTTPicker<({T? value})>(
      context: context,
      title: label,
      builder: (context, title) => _OptionList<T>(
        title: title,
        options: options,
        value: value,
        noneLabel: allowNone ? noneLabel ?? context.l10n.dsInputNone : null,
      ),
    );
    if (picked != null && context.mounted) onChanged?.call(picked.value);
  }

  @override
  Widget build(BuildContext context) {
    final current = options
        .where((option) => option.value == value)
        .firstOrNull;
    final none = allowNone && value == null
        ? noneLabel ?? (placeholder == null ? context.l10n.dsInputNone : null)
        : null;
    return TTFieldTrigger(
      label: label,
      valueText: current?.label ?? none,
      placeholder: placeholder,
      helper: helper,
      errorText: errorText,
      leading: current?.leading,
      trailingIcon: AppIcons.chevronDown,
      focusNode: focusNode,
      onTap: onChanged == null ? null : () => unawaited(_open(context)),
    );
  }
}

class _OptionList<T> extends StatefulWidget {
  const _OptionList({
    required this.title,
    required this.options,
    required this.value,
    required this.noneLabel,
  });

  final String? title;
  final List<TTOption<T>> options;
  final T? value;
  final String? noneLabel;

  @override
  State<_OptionList<T>> createState() => _OptionListState<T>();
}

class _OptionListState<T> extends State<_OptionList<T>> {
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _pick(T? value) => Navigator.pop(context, (value: value));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final searchable = widget.options.length > TTSelect.searchThreshold;
    final query = _search.text.trim().toLowerCase();
    bool matches(String? text) => text?.toLowerCase().contains(query) ?? false;
    final options = query.isEmpty
        ? widget.options
        : [
            for (final option in widget.options)
              if (matches(option.label) || matches(option.subtitle)) option,
          ];
    final noneLabel = widget.noneLabel;
    final showNone = noneLabel != null && (query.isEmpty || matches(noneLabel));
    final empty = options.isEmpty && !showNone;

    return TTPickerBody(
      title: widget.title,
      header: searchable
          ? TTTextField(
              label: l10n.dsInputSearch,
              showLabel: false,
              hint: l10n.dsInputSearch,
              controller: _search,
              // In a sheet the keyboard would cover the options.
              autofocus: widget.title == null,
              textInputAction: TextInputAction.search,
              prefix: const Icon(AppIcons.search),
              suffix: query.isEmpty
                  ? null
                  : TTIconButton(
                      icon: AppIcons.close,
                      label: l10n.searchClearTooltip,
                      onPressed: _search.clear,
                    ),
            )
          : null,
      itemCount: empty ? 1 : options.length + (showNone ? 1 : 0),
      itemBuilder: (context, index) {
        if (empty) {
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.x5,
              vertical: AppSpace.x4,
            ),
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.dsInputNoResults,
                style: context.type.body.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          );
        }
        if (showNone && index == 0) {
          return TTOptionRow(
            label: noneLabel,
            selected: widget.value == null,
            onTap: () => _pick(null),
          );
        }
        final option = options[index - (showNone ? 1 : 0)];
        return TTOptionRow(
          label: option.label,
          subtitle: option.subtitle,
          leading: option.leading,
          selected: option.value == widget.value,
          onTap: () => _pick(option.value),
        );
      },
    );
  }
}

/// The closed state of a field that opens a picker: looks like a text field,
/// acts and reads like a button whose value is [valueText].
class TTFieldTrigger extends StatelessWidget {
  const TTFieldTrigger({
    super.key,
    required this.label,
    required this.valueText,
    required this.trailingIcon,
    required this.onTap,
    this.placeholder,
    this.helper,
    this.errorText,
    this.leading,
    this.focusNode,
  });

  static const double _minHeight = 48;

  final String label;
  final String? valueText;
  final String? placeholder;
  final String? helper;
  final String? errorText;
  final Widget? leading;
  final IconData trailingIcon;
  final VoidCallback? onTap;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final enabled = onTap != null;
    return TTFieldFrame(
      label: label,
      helper: helper,
      errorText: errorText,
      child: MergeSemantics(
        child: Semantics(
          button: true,
          enabled: enabled,
          label: label,
          value: valueText ?? placeholder,
          validationResult: errorText == null
              ? SemanticsValidationResult.none
              : SemanticsValidationResult.invalid,
          child: TTTappable(
            onTap: onTap,
            focusNode: focusNode,
            borderRadius: AppShape.controlRadius,
            focusOffset: TTFocusRing.outside,
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _minHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.x4,
                    vertical: AppSpace.x2,
                  ),
                  child: Row(
                    children: [
                      if (leading != null) ...[
                        leading!,
                        const SizedBox(width: AppSpace.x2),
                      ],
                      Expanded(
                        child: Text(
                          valueText ?? placeholder ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.body.copyWith(
                            color: enabled && valueText != null
                                ? colors.textPrimary
                                : colors.textTertiary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpace.x2),
                      Icon(
                        trailingIcon,
                        size: AppIconSizes.md,
                        color: enabled
                            ? colors.textSecondary
                            : colors.textTertiary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One choice in a picker. The selected one has a check at its end edge.
class TTOptionRow extends StatelessWidget {
  const TTOptionRow({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.subtitle,
    this.leading,
    this.trailingText,
  });

  static const double _minHeight = 48;
  static const double _maxTrailingWidth = 160;

  final String label;

  /// Null disables the option.
  final VoidCallback? onTap;
  final bool selected;
  final String? subtitle;
  final Widget? leading;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final enabled = onTap != null;
    final quiet = enabled ? colors.textSecondary : colors.textTertiary;
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: enabled,
        selected: selected,
        child: TTTappable(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _minHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.x5,
                vertical: AppSpace.x2,
              ),
              child: Row(
                children: [
                  if (leading != null) ...[
                    ExcludeSemantics(child: leading),
                    const SizedBox(width: AppSpace.x3),
                  ],
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: (selected ? type.bodyStrong : type.body)
                              .copyWith(
                                color: enabled
                                    ? colors.textPrimary
                                    : colors.textTertiary,
                              ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: type.label.copyWith(color: quiet),
                          ),
                      ],
                    ),
                  ),
                  if (trailingText != null) ...[
                    const SizedBox(width: AppSpace.x3),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: _maxTrailingWidth,
                      ),
                      child: Text(
                        trailingText!,
                        textAlign: TextAlign.end,
                        style: type.label.tabular.copyWith(color: quiet),
                      ),
                    ),
                  ],
                  if (selected) ...[
                    const SizedBox(width: AppSpace.x3),
                    Icon(
                      AppIcons.check,
                      size: AppIconSizes.md,
                      color: colors.textPrimary,
                    ),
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

/// The scrolling content of a picker. Only [header] stays in place, so the
/// list is reachable even in the little room a keyboard leaves.
class TTPickerBody extends StatelessWidget {
  const TTPickerBody({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.title,
    this.header,
  });

  final String? title;
  final Widget? header;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      shrinkWrap: true,
      primary: false,
      slivers: [
        if (title != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.x5,
                0,
                AppSpace.x5,
                AppSpace.x2,
              ),
              child: Semantics(
                header: true,
                child: Text(title!, style: context.type.title),
              ),
            ),
          ),
        if (header != null)
          PinnedHeaderSliver(
            child: ColoredBox(
              color: context.colors.surface,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.x5,
                  vertical: AppSpace.x2,
                ),
                child: header,
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.x2),
          sliver: SliverList.builder(
            itemCount: itemCount,
            itemBuilder: itemBuilder,
          ),
        ),
      ],
    );
  }
}

/// Shows a picker for the field that [context] belongs to: a sheet when the
/// window is compact or too short for a popover, otherwise a popover anchored
/// to the field.
///
/// [builder] receives the title to draw, which is null in a popover because
/// the field's own label is still in view.
Future<R?> showTTPicker<R>({
  required BuildContext context,
  required String title,
  required Widget Function(BuildContext context, String? title) builder,
}) {
  final size = MediaQuery.sizeOf(context);
  final asSheet =
      context.windowClass == WindowClass.compact ||
      size.height < AppBreakpoints.shortHeight;
  if (asSheet) {
    return showModalBottomSheet<R>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      sheetAnimationStyle: AnimationStyle(
        duration: AppMotion.resolve(context, AppMotion.base),
        reverseDuration: AppMotion.resolve(context, AppMotion.fast),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(top: false, child: builder(context, title)),
      ),
    );
  }

  final navigator = Navigator.of(context, rootNavigator: true);
  final field = context.findRenderObject()! as RenderBox;
  final origin = field.localToGlobal(
    Offset.zero,
    ancestor: navigator.context.findRenderObject(),
  );
  return navigator.push(
    _PopoverRoute<R>(
      anchor: origin & field.size,
      title: title,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      transitionDuration: AppMotion.resolve(context, AppMotion.base),
      reverseTransitionDuration: AppMotion.resolve(context, AppMotion.fast),
      builder: (context) => builder(context, null),
    ),
  );
}

class _PopoverRoute<R> extends PopupRoute<R> {
  _PopoverRoute({
    required this.anchor,
    required this.title,
    required this.barrierLabel,
    required this.themes,
    required this.transitionDuration,
    required this.reverseTransitionDuration,
    required this.builder,
  });

  final Rect anchor;
  final String title;
  final CapturedThemes themes;
  final WidgetBuilder builder;

  @override
  final String barrierLabel;
  @override
  final Duration transitionDuration;
  @override
  final Duration reverseTransitionDuration;

  @override
  Color? get barrierColor => null;
  @override
  bool get barrierDismissible => true;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return themes.wrap(
      Builder(
        builder: (context) {
          final media = MediaQuery.of(context);
          return CustomSingleChildLayout(
            delegate: _PopoverLayout(
              anchor: anchor,
              direction: Directionality.of(context),
              insets: media.padding + media.viewInsets,
            ),
            child: Semantics(
              scopesRoute: true,
              namesRoute: true,
              explicitChildNodes: true,
              label: title,
              child: Material(
                color: context.colors.surface,
                elevation: Theme.of(context).popupMenuTheme.elevation ?? 0,
                shadowColor: Theme.of(context).popupMenuTheme.shadowColor,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: AppShape.containerRadius,
                  side: BorderSide(color: context.colors.line),
                ),
                child: builder(context),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(
    opacity: CurveTween(curve: AppMotion.enter).animate(animation),
    child: child,
  );
}

/// Puts the popover under its field, or over it when there is more room there.
class _PopoverLayout extends SingleChildLayoutDelegate {
  const _PopoverLayout({
    required this.anchor,
    required this.direction,
    required this.insets,
  });

  static const double _gap = AppSpace.x1;
  static const double _edge = AppSpace.x2;
  static const double _minWidth = 280;
  static const double _maxWidth = 400;
  static const double _comfortableHeight = 320;
  static const double _maxHeight = 480;

  final Rect anchor;
  final TextDirection direction;
  final EdgeInsets insets;

  double _below(double height) =>
      height - insets.bottom - _edge - anchor.bottom - _gap;

  double get _above => anchor.top - _gap - insets.top - _edge;

  bool _opensDown(double height) {
    final below = _below(height);
    return below >= _comfortableHeight || below >= _above;
  }

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final size = constraints.biggest;
    final room = _opensDown(size.height) ? _below(size.height) : _above;
    return BoxConstraints.tightFor(
      width: math.min(
        anchor.width.clamp(_minWidth, _maxWidth),
        size.width - 2 * _edge,
      ),
    ).copyWith(maxHeight: room.clamp(0, _maxHeight));
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final start = direction == TextDirection.ltr
        ? anchor.left
        : anchor.right - childSize.width;
    return Offset(
      start.clamp(_edge, math.max(_edge, size.width - childSize.width - _edge)),
      _opensDown(size.height)
          ? anchor.bottom + _gap
          : anchor.top - _gap - childSize.height,
    );
  }

  @override
  bool shouldRelayout(_PopoverLayout old) =>
      old.anchor != anchor ||
      old.direction != direction ||
      old.insets != insets;
}
