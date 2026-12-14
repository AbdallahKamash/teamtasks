import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/app_dialog.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';

/// Asks the user to confirm declining an invitation to [workspaceName].
/// Declining deletes the invitation, so it can't be undone from this side.
/// Returns true only when the user confirms.
Future<bool> confirmDeclineInvitation(
  BuildContext context, {
  required String workspaceName,
}) async {
  final l10n = context.l10n;
  final confirmed = await showAppDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.declineInvitationTitle),
      content: Text(l10n.declineInvitationMessage(workspaceName)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancelLabel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(dialogContext).colorScheme.error,
          ),
          child: Text(l10n.rejectLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
