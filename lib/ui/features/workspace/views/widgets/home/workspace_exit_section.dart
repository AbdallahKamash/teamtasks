import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/workspace/view_models/workspace_home_view_model.dart';

/// The two ways out of a workspace: leave it, or delete it for everyone.
///
/// Neither navigates. The page shows whichever workspace is selected next, and
/// the router takes over when none is left.
class WorkspaceExitSection extends ConsumerWidget {
  const WorkspaceExitSection({
    super.key,
    required this.workspace,
    required this.canDelete,
  });

  final WorkspaceModel workspace;
  final bool canDelete;

  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showTTConfirm(
      context,
      title: l10n.wspLeaveTitle(workspace.name),
      message: l10n.wspLeaveMessage,
      confirmLabel: l10n.wspLeaveConfirm,
    );
    if (!confirmed || !context.mounted) return;
    final result = await ref
        .read(workspaceHomeViewModelProvider(workspace.id).notifier)
        .leave();
    // The section may be gone with its workspace, so this is not up to it.
    if (context.mounted) {
      _report(context, result);
    } else {
      _reportGlobally(result);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showTTConfirm(
      context,
      title: l10n.wspDeleteTitle(workspace.name),
      message: l10n.wspDeleteMessage,
      confirmLabel: l10n.wspDeleteConfirm,
      destructive: true,
      typeToConfirm: workspace.name,
    );
    if (!confirmed || !context.mounted) return;
    final result = await ref
        .read(workspaceHomeViewModelProvider(workspace.id).notifier)
        .delete();
    if (context.mounted) {
      _report(context, result);
    } else {
      _reportGlobally(result);
    }
  }

  /// A failure says what to do instead, which takes longer to read than a
  /// snackbar stays.
  static void _report(BuildContext context, ActionResult result) {
    final feedback = result.feedback;
    if (feedback == null) return;
    if (result.ok) {
      TTSnackbar.success(context, feedback.title);
      return;
    }
    unawaited(
      showTTDialog<void>(
        context,
        title: feedback.title,
        builder: (_) => Text(feedback.message ?? ''),
        actions: (context, {required stacked}) => [
          TTButton(
            label: context.l10n.closeLabel,
            variant: TTButtonVariant.secondary,
            expand: stacked,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  static void _reportGlobally(ActionResult result) {
    final feedback = result.feedback;
    if (feedback == null) return;
    TTSnackbar.showGlobal(
      result.ok ? feedback.title : feedback.message ?? feedback.title,
      tone: result.ok ? TTSnackTone.success : TTSnackTone.error,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final running = ref.watch(workspaceHomeViewModelProvider(workspace.id));
    return Column(
      children: [
        _row(
          context,
          icon: AppIcons.logout,
          label: l10n.wspLeave,
          color: context.colors.textPrimary,
          isRunning: running == WorkspaceExit.leaving,
          onTap: running == null ? () => unawaited(_leave(context, ref)) : null,
          showDivider: canDelete,
        ),
        if (canDelete)
          _row(
            context,
            icon: AppIcons.delete,
            label: l10n.deleteWorkspaceButton,
            color: context.colors.signalText,
            isRunning: running == WorkspaceExit.deleting,
            onTap: running == null
                ? () => unawaited(_delete(context, ref))
                : null,
            showDivider: false,
          ),
      ],
    );
  }

  Widget _row(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required bool isRunning,
    required VoidCallback? onTap,
    required bool showDivider,
  }) => TTListRow(
    leading: Icon(icon, size: AppIconSizes.md, color: color),
    title: Text(label, style: TextStyle(color: color)),
    showDivider: showDivider,
    onTap: onTap,
    trailing: isRunning
        ? SizedBox.square(
            dimension: AppIconSizes.sm,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: color,
              semanticsLabel: context.l10n.dsLayoutLoading,
            ),
          )
        : null,
  );
}
