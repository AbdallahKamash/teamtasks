import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_sheet.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_editor_view_model.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_details.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_text.dart';

/// Asks for the name of a new role and adds it to the draft. Returns its id.
Future<String?> showAddRoleSheet(
  BuildContext context, {
  required String workspaceId,
}) => showTTSheet<String>(
  context,
  title: context.l10n.pplAddRole,
  builder: (_) => _AddRoleForm(workspaceId: workspaceId),
);

class _AddRoleForm extends ConsumerStatefulWidget {
  const _AddRoleForm({required this.workspaceId});

  final String workspaceId;

  @override
  ConsumerState<_AddRoleForm> createState() => _AddRoleFormState();
}

class _AddRoleFormState extends ConsumerState<_AddRoleForm> {
  final _name = TextEditingController();
  RoleNameIssue? _issue;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _add() {
    final vm = ref.read(
      rolesEditorViewModelProvider(widget.workspaceId).notifier,
    );
    final issue = vm.newNameIssue(_name.text);
    if (issue != null) {
      setState(() => _issue = issue);
      return;
    }
    final result = vm.addRole(_name.text);
    if (result.ok) Navigator.pop(context, result.value);
  }

  Future<void> _confirmLeave() async {
    final l10n = context.l10n;
    final discard = await showTTConfirm(
      context,
      title: l10n.unsavedChangesTitle,
      message: l10n.wspDiscardMessage,
      confirmLabel: l10n.wspDiscard,
      cancelLabel: l10n.wspKeepEditing,
      destructive: true,
    );
    if (discard && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final issue = _issue;
    return PopScope(
      canPop: _name.text.trim().isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmLeave());
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TTTextField(
            label: l10n.pplRoleName,
            hint: l10n.pplAddRoleHint,
            controller: _name,
            autofocus: true,
            errorText: issue == null ? null : nameIssueText(l10n, issue),
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() => _issue = null),
            onSubmitted: (_) => _add(),
          ),
          const SizedBox(height: AppSpace.x6),
          TTButton(label: l10n.pplAddRole, expand: true, onPressed: _add),
        ],
      ),
    );
  }
}

/// Edits the name and the manager of a role above the table, where only its
/// permissions are in view. Returns true when the role is to be deleted.
Future<bool> showRoleDetailsSheet(
  BuildContext context, {
  required String workspaceId,
  required String roleId,
  required String name,
  required bool canDelete,
}) async {
  final delete = await showTTSheet<bool>(
    context,
    title: name,
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RoleDetails(workspaceId: workspaceId, roleId: roleId),
        if (canDelete) ...[
          const SizedBox(height: AppSpace.x6),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TTButton(
              label: context.l10n.pplDeleteRole,
              icon: AppIcons.delete,
              variant: TTButtonVariant.destructive,
              onPressed: () => Navigator.pop(context, true),
            ),
          ),
        ],
      ],
    ),
  );
  return delete ?? false;
}

/// Asks, then marks the role for deletion or says why it has to stay.
Future<void> confirmDeleteRole(
  BuildContext context,
  WidgetRef ref, {
  required String workspaceId,
  required String roleId,
}) async {
  final l10n = context.l10n;
  final provider = rolesEditorViewModelProvider(workspaceId);
  final confirmed = await showTTConfirm(
    context,
    title: l10n.pplDeleteTitle(
      isolate(roleName(l10n, ref.read(provider), roleId)),
    ),
    message: l10n.pplDeleteMessage,
    confirmLabel: l10n.pplDeleteRole,
    destructive: true,
  );
  if (!confirmed || !context.mounted) return;
  final result = await ref.read(provider.notifier).deleteRole(roleId);
  if (context.mounted) showActionFeedback(context, result.feedback);
}
