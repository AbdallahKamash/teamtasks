import 'package:material_ui/material_ui.dart';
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
    final danger = context.semanticColors.danger;
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('هل أنت متأكد؟', textAlign: TextAlign.center),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'هذا الإجراء لا يمكن التراجع عنه. سيتم حذف مساحة العمل وكل البيانات المرتبطة بها نهائياً.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'للتحقق، يرجى كتابة "${widget.workspaceName}" أدناه:',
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
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: _isMatch ? () => Navigator.of(context).pop(true) : null,
          style: FilledButton.styleFrom(
            backgroundColor: danger,
            foregroundColor: Colors.white,
          ),
          child: const Text('حذف نهائي'),
        ),
      ],
    );
  }
}
