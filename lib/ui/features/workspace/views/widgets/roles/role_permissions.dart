import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_switch.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_draft.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_editor_view_model.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_text.dart';

/// What one role may do, by group. Switches for someone who may edit the role;
/// plain text for everyone else.
class RolePermissions extends ConsumerWidget {
  const RolePermissions({
    super.key,
    required this.workspaceId,
    required this.roleId,
  });

  final String workspaceId;
  final String roleId;

  static const int _descriptionLines = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(rolesEditorViewModelProvider(workspaceId));
    final own = roleId == state.myRoleId && state.canEdit(roleId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Said once: it holds for every switch below.
        if (own) _LockNote(lockReason(l10n, PermissionLock.ownRole)),
        for (final group in PermissionGroup.values) ...[
          TTSectionHeader(title: groupTitle(l10n, group)),
          for (final key in group.keys) _row(context, ref, state, key),
          const SizedBox(height: AppSpace.x6),
        ],
      ],
    );
  }

  Widget _row(
    BuildContext context,
    WidgetRef ref,
    RolesEditorState state,
    String key,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final (:title, :description) = permissionText(l10n, key);
    final allowed = state.isAllowed(roleId, key);
    final lock = state.lockOf(roleId, key);

    if (lock == PermissionLock.readOnly) {
      return TTListRow(
        leading: Icon(
          allowed ? AppIcons.check : AppIcons.close,
          size: AppIconSizes.md,
          color: allowed ? colors.textPrimary : colors.lineStrong,
        ),
        title: Text(title),
        subtitle: Text(description, maxLines: _descriptionLines),
        meta: Text(allowed ? l10n.pplAllowed : l10n.pplNotAllowed),
      );
    }
    final reason = lock == null || lock == PermissionLock.ownRole
        ? null
        : lockReason(l10n, lock);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppBreakpoints.margin(context)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.line)),
        ),
        child: TTSwitch(
          key: ValueKey(key),
          label: title,
          subtitle: reason == null ? description : '$description\n$reason',
          value: allowed,
          onChanged: lock != null || state.saving
              ? null
              : (value) => ref
                    .read(rolesEditorViewModelProvider(workspaceId).notifier)
                    .setPermission(roleId, key, value: value),
        ),
      ),
    );
  }
}

class _LockNote extends StatelessWidget {
  const _LockNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: AppBreakpoints.margin(context),
      vertical: AppSpace.x2,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          AppIcons.lock,
          size: AppIconSizes.md,
          color: context.colors.textSecondary,
        ),
        const SizedBox(width: AppSpace.x3),
        Expanded(child: Text(text, style: context.type.label)),
      ],
    ),
  );
}
