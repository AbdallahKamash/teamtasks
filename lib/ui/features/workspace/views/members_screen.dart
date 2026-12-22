import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/invitation_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_chip.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_page.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/view_models/members_directory.dart';
import 'package:teamtasks/ui/features/workspace/view_models/workspace_users_view_model.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/invite_sheet.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/member_row.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/pending_invitations.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/role_picker.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/workspace_reload.dart';

/// Who is in a workspace, with which role, and who has been invited.
class MembersScreen extends ConsumerStatefulWidget {
  const MembersScreen({super.key, required this.workspaceId});

  final String workspaceId;

  @override
  ConsumerState<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends ConsumerState<MembersScreen> {
  final _search = TextEditingController();

  String get _id => widget.workspaceId;

  WorkspaceUsersViewModel get _vm =>
      ref.read(workspaceUsersViewModelProvider(_id).notifier);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _showEveryone() {
    _search.clear();
    _vm
      ..setSearchQuery('')
      ..setFilterRole(null);
  }

  Future<void> _invite() async {
    final email = await showInviteSheet(context, workspaceId: _id);
    if (email == null || !mounted) return;
    TTSnackbar.success(context, context.l10n.pplInviteSent(isolateLtr(email)));
  }

  Future<void> _changeRole(BuildContext anchor, String uid) async {
    final workspace = ref.read(workspaceContextProvider(_id)).value;
    final member = workspace?.memberById(uid);
    if (member == null) return;
    final roleId = await showRolePicker(
      anchor,
      personName: memberName(context.l10n, member.displayName),
      roles: ref.read(assignableRolesProvider(_id)),
      currentRoleId: member.roleId,
    );
    if (roleId == null || !mounted) return;
    await _run(
      uid,
      (member, members, permissions) => _vm.updateMemberRole(
        member: member,
        newRoleId: roleId,
        members: members,
        rolePermissions: permissions,
      ),
    );
  }

  Future<void> _remove(WorkspaceMemberModel member, String workspace) async {
    final l10n = context.l10n;
    final confirmed = await showTTConfirm(
      context,
      title: l10n.pplRemoveTitle(isolate(memberName(l10n, member.displayName))),
      message: l10n.pplRemoveMessage(isolate(workspace)),
      confirmLabel: l10n.pplRemoveConfirm,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _run(
      member.uid,
      (member, members, permissions) => _vm.removeMember(
        member: member,
        members: members,
        rolePermissions: permissions,
      ),
    );
  }

  /// Acts on what is known now, not on what was shown when the menu opened.
  Future<void> _run(String uid, MemberAction action) async {
    final workspace = ref.read(workspaceContextProvider(_id)).value;
    final permissions = ref.read(rolePermissionsProvider(_id)).value;
    final member = workspace?.memberById(uid);
    if (workspace == null || permissions == null || member == null) return;
    final result = await action(member, workspace.members, permissions);
    if (mounted) showActionFeedback(context, result.feedback);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final workspace = ref.watch(workspaceContextProvider(_id));
    final value = workspace.value;
    final compact = context.windowClass == WindowClass.compact;
    return Scaffold(
      appBar: TTTopBar.small(
        title: l10n.pplMembersTitle,
        actions: [
          if (value?.permissions.people.add ?? false)
            compact
                ? TTIconButton(
                    icon: AppIcons.invite,
                    label: l10n.pplInvite,
                    onPressed: () => unawaited(_invite()),
                  )
                : TTButton(
                    icon: AppIcons.invite,
                    label: l10n.pplInvite,
                    size: TTButtonSize.sm,
                    onPressed: () => unawaited(_invite()),
                  ),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: value != null
            ? _content(context, value)
            : workspace.hasError
            ? TTErrorState(
                message: workspaceErrorMessage(l10n, workspace.error),
                onRetry: () => reloadWorkspace(ref, _id),
              )
            : const TTPage(
                padded: false,
                reading: true,
                child: Padding(
                  padding: EdgeInsets.only(top: AppSpace.x4),
                  child: TTSkeletonList(),
                ),
              ),
      ),
    );
  }

  Widget _content(BuildContext context, WorkspaceContext workspace) {
    final l10n = context.l10n;
    final ui = ref.watch(workspaceUsersViewModelProvider(_id));
    final rolePermissions = ref.watch(rolePermissionsProvider(_id)).value;
    // Kept alive for the role list and the invitation form.
    ref.listen(assignableRolesProvider(_id), (_, _) {});
    final directory = MembersDirectory(
      workspace: workspace,
      query: ui.searchQuery,
      filterRoleId: ui.filterRoleId,
    );
    final roles = workspace.workspace.roles ?? const <String, String>{};
    final members = directory.visible;

    return RefreshIndicator.adaptive(
      onRefresh: () => reloadWorkspace(ref, _id),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: TTPage(
              padded: false,
              reading: true,
              child: _controls(context, workspace, directory, ui.searchQuery),
            ),
          ),
          if (members.isEmpty)
            SliverToBoxAdapter(
              child: TTPage(
                padded: false,
                reading: true,
                child: Semantics(
                  liveRegion: true,
                  child: TTEmptyState(
                    icon: AppIcons.search,
                    title: l10n.pplNoMatch,
                    message: l10n.pplNoMatchHint,
                    actionLabel: l10n.pplShowEveryone,
                    onAction: _showEveryone,
                  ),
                ),
              ),
            )
          else
            SliverList.builder(
              itemCount: members.length,
              itemBuilder: (context, index) {
                final member = members[index];
                return TTPage(
                  key: ValueKey(member.uid),
                  padded: false,
                  reading: true,
                  child: MemberRow(
                    member: member,
                    roleName: roles[member.roleId] ?? l10n.noRole,
                    isMe: member.uid == workspace.uid,
                    actions: MemberActions.of(
                      workspace: workspace,
                      rolePermissions: rolePermissions,
                      member: member,
                    ),
                    busy: ui.isMemberBusy(member.uid),
                    onChangeRole: (anchor) =>
                        unawaited(_changeRole(anchor, member.uid)),
                    onRemove: () =>
                        unawaited(_remove(member, workspace.workspace.name)),
                  ),
                );
              },
            ),
          SliverToBoxAdapter(
            child: TTPage(
              padded: false,
              reading: true,
              child: PendingInvitations(
                workspaceId: _id,
                roles: roles,
                canRevoke:
                    workspace.permissions.people.add ||
                    workspace.permissions.workspace.delete,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: AppSpace.x10 + MediaQuery.viewPaddingOf(context).bottom,
            ),
          ),
        ],
      ),
    );
  }

  Widget _controls(
    BuildContext context,
    WorkspaceContext workspace,
    MembersDirectory directory,
    String query,
  ) {
    final l10n = context.l10n;
    final margin = AppBreakpoints.margin(context);
    final roles = workspace.workspace.roles ?? const <String, String>{};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: margin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.pplPeopleIn(
                  isolate(workspace.workspace.name),
                  l10n.pplPeople(directory.total),
                ),
                style: context.type.body.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpace.x4),
              TTTextField(
                label: l10n.pplSearch,
                showLabel: false,
                hint: l10n.pplSearch,
                controller: _search,
                textInputAction: TextInputAction.search,
                prefix: const Icon(AppIcons.search),
                suffix: query.isEmpty
                    ? null
                    : TTIconButton(
                        icon: AppIcons.close,
                        label: l10n.searchClearTooltip,
                        onPressed: () {
                          _search.clear();
                          _vm.setSearchQuery('');
                        },
                      ),
                onChanged: _vm.setSearchQuery,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.x2),
        if (directory.filters.length > 1)
          TTChipRow(
            children: [
              TTChip(
                label: l10n.allLabel,
                count: directory.total,
                selected: directory.filterRoleId == null,
                onSelected: (_) => _vm.setFilterRole(null),
              ),
              for (final MapEntry(key: role, value: count)
                  in directory.filters.entries)
                TTChip(
                  label: roles[role] ?? l10n.noRole,
                  count: count,
                  selected: directory.filterRoleId == role,
                  onSelected: (on) => _vm.setFilterRole(on ? role : null),
                ),
            ],
          ),
        const SizedBox(height: AppSpace.x2),
      ],
    );
  }
}
