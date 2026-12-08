import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/app_dialog.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';

/// Prompts the user before discarding unsaved changes on back / swipe-back.
class UnsavedChangesGuard extends StatelessWidget {
  const UnsavedChangesGuard({
    super.key,
    required this.hasUnsavedChanges,
    required this.child,
  });

  final bool hasUnsavedChanges;
  final Widget child;

  static Future<bool> confirmDiscard(BuildContext context) async {
    final result = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text(
            'تجاهل التغييرات؟',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'لديك تعديلات غير محفوظة. هل تريد المغادرة دون حفظ؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('البقاء'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: dialogContext.semanticColors.danger,
              ),
              child: const Text('مغادرة'),
            ),
          ],
        ),
      ),
    );
    return result == true;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        final discard = await confirmDiscard(context);
        if (discard && navigator.mounted) {
          navigator.pop();
        }
      },
      child: child,
    );
  }
}
