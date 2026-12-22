import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_page.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_tag.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_draft.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_editor_view_model.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/workspace_reload.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/reporting_lines.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_actions.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_edits_bar.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_page.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_text.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/roles_matrix.dart';

/// The roles of a workspace: who reports to whom and what each may do. A list
/// that opens one role at a time, or a table of all of them on wide windows.
class RolesScreen extends ConsumerWidget {
  const RolesScreen({super.key, required this.workspaceId});

  final String workspaceId;

  static bool _isWide(BuildContext context) => switch (context.windowClass) {
    WindowClass.compact || WindowClass.medium => false,
    WindowClass.expanded || WindowClass.large => true,
  };

  Future<void> _add(BuildContext context) async {
    final id = await showAddRoleSheet(context, workspaceId: workspaceId);
    if (id == null || !context.mounted || _isWide(context)) return;
    await RolePage.open(context, workspaceId: workspaceId, roleId: id);
  }

  Future<void> _openDetails(
    BuildContext context,
    WidgetRef ref,
    String roleId,
  ) async {
    final state = ref.read(rolesEditorViewModelProvider(workspaceId));
    final delete = await showRoleDetailsSheet(
      context,
      workspaceId: workspaceId,
      roleId: roleId,
      name: roleName(context.l10n, state, roleId),
      canDelete: state.canDelete(roleId),
    );
    if (!delete || !context.mounted) return;
    await confirmDeleteRole(
      context,
      ref,
      workspaceId: workspaceId,
      roleId: roleId,
    );
  }

  Future<void> _confirmLeave(BuildContext context, WidgetRef ref) async {
    if (ref.read(rolesEditorViewModelProvider(workspaceId)).saving) return;
    final l10n = context.l10n;
    final leave = await showTTConfirm(
      context,
      title: l10n.unsavedChangesTitle,
      message: l10n.unsavedChangesMessage,
      confirmLabel: l10n.unsavedChangesLeave,
      cancelLabel: l10n.unsavedChangesStay,
      destructive: true,
    );
    if (leave && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = rolesEditorViewModelProvider(workspaceId);
    final state = ref.watch(provider.select(RolesOutline.new)).state;
    final isDirty = ref.watch(provider.select((s) => s.isDirty));
    final hasRoles = state.setup.roles.isNotEmpty;
    return PopScope(
      canPop: !isDirty && !state.saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmLeave(context, ref));
      },
      child: Scaffold(
        appBar: TTTopBar.small(
          title: l10n.pplRolesTitle,
          reading: !_isWide(context),
          actions: [
            if (state.canAdd && hasRoles)
              context.windowClass == WindowClass.compact
                  ? TTIconButton(
                      icon: AppIcons.add,
                      label: l10n.pplAddRole,
                      onPressed: state.isBusy
                          ? null
                          : () => unawaited(_add(context)),
                    )
                  : TTButton(
                      icon: AppIcons.add,
                      label: l10n.pplAddRole,
                      size: TTButtonSize.sm,
                      onPressed: state.isBusy
                          ? null
                          : () => unawaited(_add(context)),
                    ),
          ],
        ),
        bottomNavigationBar: RoleEditsBar(workspaceId: workspaceId),
        body: SafeArea(
          top: false,
          bottom: false,
          child: state.isLoaded
              ? RefreshIndicator.adaptive(
                  onRefresh: () => reloadWorkspace(ref, workspaceId),
                  child: _content(context, ref, state),
                )
              : state.error != null
              ? TTErrorState(
                  message: workspaceErrorMessage(l10n, state.error),
                  onRetry: () => reloadWorkspace(ref, workspaceId),
                )
              : const TTPage(
                  padded: false,
                  reading: true,
                  child: Padding(
                    padding: EdgeInsets.only(top: AppSpace.x4),
                    child: TTSkeletonList(leading: false),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref, RolesEditorState state) {
    final l10n = context.l10n;
    final wide = _isWide(context);
    if (state.setup.roles.isEmpty) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: RoleNotices(workspaceId: workspaceId)),
          SliverToBoxAdapter(
            child: TTEmptyState(
              icon: AppIcons.role,
              title: l10n.pplNoRoles,
              message: l10n.pplNoRolesHint,
              actionLabel: state.canAdd ? l10n.pplAddRole : null,
              onAction: state.canAdd ? () => unawaited(_add(context)) : null,
            ),
          ),
        ],
      );
    }
    Widget page(Widget child) =>
        TTPage(padded: false, reading: !wide, child: child);

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: RoleNotices(workspaceId: workspaceId)),
        SliverToBoxAdapter(
          child: page(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!state.canChange) _Note(l10n.pplReadOnly),
                ReportingLines(state: state),
                const SizedBox(height: AppSpace.x4),
                if (!wide)
                  TTSectionHeader(
                    title: l10n.pplRolesSection,
                    count: state.setup.roles.length,
                  )
                else if (state.setup.roles.keys.any(state.canEdit))
                  _Note(l10n.pplMatrixNote),
              ],
            ),
          ),
        ),
        if (wide) _matrix(context, ref) else _list(context, state),
        SliverToBoxAdapter(
          child: SizedBox(
            height: AppSpace.x10 + MediaQuery.viewPaddingOf(context).bottom,
          ),
        ),
      ],
    );
  }

  Widget _list(BuildContext context, RolesEditorState state) {
    final l10n = context.l10n;
    final roles = rolesTopDown(state.setup);
    return SliverList.builder(
      itemCount: roles.length,
      findChildIndexCallback: (key) {
        final index = roles.indexOf((key as ValueKey<String>).value);
        return index < 0 ? null : index;
      },
      itemBuilder: (context, index) {
        final id = roles[index];
        return TTPage(
          key: ValueKey(id),
          padded: false,
          reading: true,
          child: TTListRow(
            title: Wrap(
              spacing: AppSpace.x2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                NameText(roleName(l10n, state, id)),
                if (id == state.myRoleId) TTTag(label: l10n.pplYourRole),
              ],
            ),
            subtitle: Text(
              l10n.pplRoleSummary(
                l10n.pplPeople(state.memberCount(id)),
                reportsToText(l10n, state, id),
              ),
              maxLines: 4,
            ),
            trailing: Icon(
              AppIcons.chevronEnd,
              size: AppIconSizes.md,
              color: context.colors.textTertiary,
            ),
            onTap: () => unawaited(
              RolePage.open(context, workspaceId: workspaceId, roleId: id),
            ),
          ),
        );
      },
    );
  }

  Widget _matrix(BuildContext context, WidgetRef ref) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final margin = AppBreakpoints.margin(context);
      final width =
          math.min(
            constraints.crossAxisExtent,
            AppBreakpoints.contentMaxWidth,
          ) -
          2 * margin;
      return SliverPadding(
        padding: EdgeInsets.symmetric(
          horizontal: (constraints.crossAxisExtent - width) / 2,
        ),
        sliver: RolesMatrix(
          workspaceId: workspaceId,
          width: width,
          onOpenRole: (id) => unawaited(_openDetails(context, ref, id)),
        ),
      );
    },
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: AppBreakpoints.margin(context),
      vertical: AppSpace.x2,
    ),
    child: Text(text, style: context.type.label),
  );
}
