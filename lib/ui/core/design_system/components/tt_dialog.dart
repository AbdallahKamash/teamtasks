import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_sheet.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';

/// The widest a dialog gets.
const double kTTDialogMaxWidth = 440;

/// Builds the buttons of a dialog, the main one first. [stacked] is true in a
/// sheet, where each button takes the full width.
typedef TTDialogActionsBuilder =
    List<Widget> Function(BuildContext context, {required bool stacked});

/// Shows a titled question or short form: a sheet on compact widths, a centred
/// dialog on wider ones. Returns what it was popped with, or null.
Future<T?> showTTDialog<T>(
  BuildContext context, {
  required String title,
  WidgetBuilder? builder,
  TTDialogActionsBuilder? actions,
  bool isDismissible = true,
  bool useRootNavigator = true,
}) => _present<T>(
  context,
  title: title,
  isDismissible: isDismissible,
  useRootNavigator: useRootNavigator,
  body: (context, {required stacked}) => _DialogBody(
    content: builder == null ? null : Builder(builder: builder),
    actions: actions?.call(context, stacked: stacked) ?? const [],
    stacked: stacked,
  ),
);

/// Asks for confirmation. Completes with true only when the person confirms;
/// closing it in any other way is a no.
///
/// With [typeToConfirm] the confirm button stays disabled until that exact text
/// has been typed.
Future<bool> showTTConfirm(
  BuildContext context, {
  required String title,
  String? message,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = false,
  String? typeToConfirm,
  bool useRootNavigator = true,
}) async {
  final confirmed = await _present<bool>(
    context,
    title: title,
    isDismissible: true,
    useRootNavigator: useRootNavigator,
    body: (context, {required stacked}) => _ConfirmBody(
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      destructive: destructive,
      typeToConfirm: typeToConfirm,
      stacked: stacked,
    ),
  );
  return confirmed ?? false;
}

Future<T?> _present<T>(
  BuildContext context, {
  required String title,
  required Widget Function(BuildContext context, {required bool stacked}) body,
  required bool isDismissible,
  required bool useRootNavigator,
}) {
  if (context.windowClass == WindowClass.compact) {
    return showTTSheet<T>(
      context,
      title: title,
      showClose: false,
      isDismissible: isDismissible,
      useRootNavigator: useRootNavigator,
      builder: (context) => body(context, stacked: true),
    );
  }

  return showDialog<T>(
    context: context,
    barrierDismissible: isDismissible,
    useRootNavigator: useRootNavigator,
    animationStyle: AppMotion.reduced(context)
        ? AnimationStyle.noAnimation
        : const AnimationStyle(
            duration: AppMotion.base,
            reverseDuration: AppMotion.fast,
          ),
    builder: (context) => Dialog(
      constraints: const BoxConstraints(
        minWidth: kTTDialogMaxWidth,
        maxWidth: kTTDialogMaxWidth,
      ),
      insetPadding: const EdgeInsets.all(AppSpace.x6),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.x6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: context.type.title),
              ),
              const SizedBox(height: AppSpace.x3),
              body(context, stacked: false),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Content over buttons. Like everything else, the buttons start at the start
/// edge, the main one first.
class _DialogBody extends StatelessWidget {
  const _DialogBody({
    required this.content,
    required this.actions,
    required this.stacked,
  });

  final Widget? content;
  final List<Widget> actions;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (content != null)
          DefaultTextStyle.merge(
            style: context.type.body.copyWith(
              color: context.colors.textSecondary,
            ),
            child: content!,
          ),
        if (actions.isNotEmpty) ...[
          const SizedBox(height: AppSpace.x6),
          if (stacked)
            for (final (i, action) in actions.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpace.x2),
              action,
            ]
          else
            Wrap(
              spacing: AppSpace.x2,
              runSpacing: AppSpace.x2,
              children: actions,
            ),
        ],
      ],
    );
  }
}

class _ConfirmBody extends StatefulWidget {
  const _ConfirmBody({
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.destructive,
    required this.typeToConfirm,
    required this.stacked,
  });

  final String? message;
  final String confirmLabel;
  final String? cancelLabel;
  final bool destructive;
  final String? typeToConfirm;
  final bool stacked;

  @override
  State<_ConfirmBody> createState() => _ConfirmBodyState();
}

class _ConfirmBodyState extends State<_ConfirmBody> {
  final _typed = TextEditingController();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  bool get _allowed =>
      widget.typeToConfirm == null ||
      _typed.text.trim() == widget.typeToConfirm!.trim();

  void _confirm() {
    if (widget.destructive) unawaited(AppHaptics.warning());
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final phrase = widget.typeToConfirm;
    return _DialogBody(
      stacked: widget.stacked,
      content: widget.message == null && phrase == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.message != null) Text(widget.message!),
                if (widget.message != null && phrase != null)
                  const SizedBox(height: AppSpace.x5),
                if (phrase != null)
                  TTTextField(
                    // Isolated, so that a name in the other script does not
                    // reorder the sentence around it.
                    label: context.l10n.dsLayoutTypeToConfirm(
                      '\u2068$phrase\u2069',
                    ),
                    controller: _typed,
                    autofocus: true,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) {
                      if (_allowed) _confirm();
                    },
                  ),
              ],
            ),
      actions: [
        TTButton(
          label: widget.confirmLabel,
          variant: widget.destructive
              ? TTButtonVariant.destructive
              : TTButtonVariant.primary,
          expand: widget.stacked,
          onPressed: _allowed ? _confirm : null,
        ),
        TTButton(
          label: widget.cancelLabel ?? context.l10n.cancelLabel,
          variant: TTButtonVariant.ghost,
          expand: widget.stacked,
          onPressed: () => Navigator.pop(context, false),
        ),
      ],
    );
  }
}
