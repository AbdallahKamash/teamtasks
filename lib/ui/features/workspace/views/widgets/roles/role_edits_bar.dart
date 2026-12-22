import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_editor_view_model.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_text.dart';

/// Says that something is not saved yet, and saves or discards it. Takes no
/// room while there is nothing to save. For `Scaffold.bottomNavigationBar`.
class RoleEditsBar extends ConsumerWidget {
  const RoleEditsBar({super.key, required this.workspaceId});

  final String workspaceId;

  Future<void> _discard(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final vm = ref.read(rolesEditorViewModelProvider(workspaceId).notifier);
    final confirmed = await showTTConfirm(
      context,
      title: l10n.unsavedChangesTitle,
      message: l10n.pplDiscardMessage,
      confirmLabel: l10n.pplDiscard,
      cancelLabel: l10n.pplKeepEditing,
      destructive: true,
    );
    if (confirmed && context.mounted) vm.discard();
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    FocusScope.of(context).unfocus();
    final result = await ref
        .read(rolesEditorViewModelProvider(workspaceId).notifier)
        .save();
    if (context.mounted) showActionFeedback(context, result.feedback);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:dirty, :saving, :busy) = ref.watch(
      rolesEditorViewModelProvider(
        workspaceId,
      ).select((s) => (dirty: s.isDirty, saving: s.saving, busy: s.isBusy)),
    );
    if (!dirty && !saving) return const SizedBox.shrink();
    final l10n = context.l10n;
    final colors = context.colors;
    return Padding(
      // A bottom bar is not lifted above the keyboard by itself.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.line)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppBreakpoints.margin(context),
              vertical: AppSpace.x2,
            ),
            child: OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              spacing: AppSpace.x3,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(l10n.pplUnsaved, style: context.type.label),
                ),
                Wrap(
                  spacing: AppSpace.x2,
                  children: [
                    TTButton(
                      label: l10n.pplDiscard,
                      variant: TTButtonVariant.ghost,
                      onPressed: busy
                          ? null
                          : () => unawaited(_discard(context, ref)),
                    ),
                    TTButton(
                      label: l10n.pplSave,
                      loading: saving,
                      onPressed: busy
                          ? null
                          : () => unawaited(_save(context, ref)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What other people changed in the roles being edited. Nothing when they did
/// not get in the way.
class RoleNotices extends ConsumerWidget {
  const RoleNotices({super.key, required this.workspaceId});

  final String workspaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(rolesEditorViewModelProvider(workspaceId));
    if (state.conflicts.isEmpty && state.gone.isEmpty) {
      return const SizedBox.shrink();
    }
    return TTBanner(
      tone: TTBannerTone.caution,
      message: [
        if (state.conflicts.isNotEmpty)
          l10n.pplConflict(
            joinNames(l10n, [
              for (final id in state.conflicts) roleName(l10n, state, id),
            ]),
          ),
        if (state.gone.isNotEmpty)
          l10n.pplConflictDeleted(joinNames(l10n, state.gone)),
      ].join('\n'),
      onDismiss: ref
          .read(rolesEditorViewModelProvider(workspaceId).notifier)
          .dismissNotices,
    );
  }
}
