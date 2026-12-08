import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';

class DeleteConfirmationDialog extends StatefulWidget {
  const DeleteConfirmationDialog({super.key, required this.workspaceName});

  final String workspaceName;

  @override
  State<DeleteConfirmationDialog> createState() =>
      _DeleteConfirmationDialogState();
}

class _DeleteConfirmationDialogState extends State<DeleteConfirmationDialog> {
  late final TextEditingController _controller;
  bool _isMatch = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController()..addListener(_checkMatch);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _checkMatch() {
    final matches = _controller.text.trim() == widget.workspaceName.trim();
    if (matches != _isMatch) {
      setState(() => _isMatch = matches);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final danger = context.semanticColors.danger;
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(l10n.deleteConfirmTitle, textAlign: TextAlign.center),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.deleteConfirmBody,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.deleteConfirmPrompt(widget.workspaceName),
              style: theme.textTheme.titleSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _controller,
              decoration: InputDecoration(hintText: widget.workspaceName),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancelLabel),
        ),
        FilledButton(
          onPressed: _isMatch ? () => Navigator.of(context).pop(true) : null,
          style: FilledButton.styleFrom(
            backgroundColor: danger,
            foregroundColor: Colors.white,
          ),
          child: Text(l10n.deleteForeverButton),
        ),
      ],
    );
  }
}
