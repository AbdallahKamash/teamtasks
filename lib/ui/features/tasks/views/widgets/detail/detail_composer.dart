import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/repositories/activity_repository.dart';
import 'package:teamtasks/domain/models/task_activity.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// Writes a comment. The text goes only once it has been sent.
///
/// [controller] and [focusNode] belong to the page, so that what was typed
/// survives scrolling away.
class DetailComposer extends StatefulWidget {
  const DetailComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final Future<bool> Function(String body) onSend;

  @override
  State<DetailComposer> createState() => _DetailComposerState();
}

class _DetailComposerState extends State<DetailComposer> {
  /// From here on the length is shown.
  static const int _countFrom = TaskActivity.maxBodyLength - 200;

  bool _sending = false;
  CommentProblem? _problem;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onText);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onText);
    super.dispose();
  }

  void _onText() {
    if (_problem != null) setState(() => _problem = null);
  }

  /// Measured as it is stored: trimmed, in UTF-16 units.
  int get _length => widget.controller.text.trim().length;

  Future<void> _send() async {
    final text = widget.controller.text;
    setState(() => _sending = true);
    try {
      final sent = await widget.onSend(text.trim());
      if (sent && mounted && widget.controller.text == text) {
        widget.controller.clear();
      }
    } on InvalidCommentException catch (e) {
      if (mounted) setState(() => _problem = e.problem);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 15;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Above the field, so that it is in view when the keyboard leaves
        // little room.
        ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) => _note(context),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TTTextField(
                label: l10n.tdtCommentLabel,
                showLabel: false,
                hint: l10n.tdtCommentHint,
                controller: widget.controller,
                focusNode: widget.focusNode,
                minLines: 1,
                maxLines: largeText ? 2 : 5,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                textCapitalization: TextCapitalization.sentences,
              ),
            ),
            const SizedBox(width: AppSpace.x2),
            ListenableBuilder(
              listenable: widget.controller,
              builder: (_, _) => TTIconButton(
                icon: AppIcons.send,
                label: l10n.tdtSendComment,
                variant: TTButtonVariant.primary,
                onPressed: _length > 0 && !_tooLong && !_sending
                    ? () => unawaited(_send())
                    : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  bool get _tooLong =>
      _length > TaskActivity.maxBodyLength ||
      _problem == CommentProblem.tooLong;

  /// What is wrong with the text, and near the limit its length.
  Widget _note(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    const max = TaskActivity.maxBodyLength;
    final over = _length - max;
    final note = _tooLong
        ? l10n.tdtCommentTooLong(over > 0 ? over : 1, max)
        : _problem == CommentProblem.empty
        ? l10n.tdtCommentEmpty
        : null;
    if (note == null && _length < _countFrom) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.x2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpace.x3,
        children: [
          Expanded(
            child: note == null
                ? const SizedBox.shrink()
                : Semantics(
                    liveRegion: true,
                    child: Text(
                      note,
                      style: context.type.caption.copyWith(
                        color: colors.signalText,
                      ),
                    ),
                  ),
          ),
          Text(
            '$_length/$max',
            // Right-to-left text would swap the two numbers.
            textDirection: TextDirection.ltr,
            style: context.type.caption.tabular.copyWith(
              color: _tooLong ? colors.signalText : null,
            ),
          ),
        ],
      ),
    );
  }
}
