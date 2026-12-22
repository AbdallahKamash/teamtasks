import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/task_activity.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_sheet.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// Asks why the work goes back, and stays open until [onReject] succeeds, so
/// that a failure costs no text. Completes with whether it did.
Future<bool> showRejectSheet(
  BuildContext context, {
  required Future<bool> Function(String reason) onReject,
}) async {
  final rejected = await showTTSheet<bool>(
    context,
    title: context.l10n.tdtRejectTitle,
    builder: (_) => _RejectForm(onReject: onReject),
  );
  return rejected ?? false;
}

class _RejectForm extends StatefulWidget {
  const _RejectForm({required this.onReject});

  final Future<bool> Function(String reason) onReject;

  @override
  State<_RejectForm> createState() => _RejectFormState();
}

class _RejectFormState extends State<_RejectForm> {
  final _reason = TextEditingController();
  String? _error;
  bool _running = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = context.l10n;
    final reason = _reason.text.trim();
    if (reason.isEmpty) {
      setState(() => _error = l10n.taskDetailRejectReasonRequired);
      return;
    }
    setState(() {
      _error = null;
      _running = true;
    });
    final done = await widget.onReject(reason);
    if (!mounted) return;
    if (done) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _running = false;
      _error = l10n.tdtRejectFailed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TTTextField(
          label: l10n.tdtRejectReasonLabel,
          controller: _reason,
          errorText: _error,
          autofocus: true,
          readOnly: _running,
          minLines: 3,
          maxLines: 6,
          // What the history can hold.
          maxLength: TaskActivity.maxBodyLength,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
        ),
        const SizedBox(height: AppSpace.x5),
        TTButton(
          label: l10n.taskDetailRejectButton,
          size: TTButtonSize.lg,
          expand: true,
          loading: _running,
          onPressed: () => unawaited(_send()),
        ),
      ],
    );
  }
}
