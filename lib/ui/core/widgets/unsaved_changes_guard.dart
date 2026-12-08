import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/app_dialog.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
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
    final l10n = context.l10n;
    final dir = Directionality.of(context);
    final result = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: dir,
        child: AlertDialog(
          title: Text(
            l10n.unsavedChangesTitle,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(l10n.unsavedChangesMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.unsavedChangesStay),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: dialogContext.semanticColors.danger,
              ),
              child: Text(l10n.unsavedChangesLeave),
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
