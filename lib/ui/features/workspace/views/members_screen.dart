import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/invitation_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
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
import 'package:teamtasks/ui/features/workspace/views/widgets/motion/live_rows.dart';

/// Who is in a workspace, with which role, and who has been invited.
class MembersScreen extends ConsumerStatefulWidget {
  const MembersScreen({super.key, required this.workspaceId});

  final String workspaceId;

  @override
  ConsumerState<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends ConsumerState<MembersScreen> {
  final _search = TextEditingController();

  /// Who the user removed: they go without a farewell.
  final _removed = <String>{};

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
    _removed.add(member.uid);
    final removed = await _run(
      member.uid,
      (member, members, permissions) => _vm.removeMember(
        member: member,
        members: members,
        rolePermissions: permissions,
      ),
    );
    if (!removed) _removed.remove(member.uid);
  }

  /// Acts on what is known now, not on what was shown when the menu opened.
  Future<bool> _run(String uid, MemberAction action) async {
    final workspace = ref.read(workspaceContextProvider(_id)).value;
    final permissions = ref.read(rolePermissionsProvider(_id)).value;
    final member = workspace?.memberById(uid);
    if (workspace == null || permissions == null || member == null) {
      return false;
    }
    final result = await action(member, workspace.members, permissions);
    if (mounted) showActionFeedback(context, result.feedback);
    return result.ok;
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
        reading: true,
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
    // Kept alive for the role list and the invitation form.
    ref.listen(assignableRolesProvider(_id), (_, _) {});
    final directory = MembersDirectory(workspace);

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
              child: _Controls(
                workspace: workspace.workspace,
                directory: directory,
                search: _search,
              ),
            ),
          ),
          _MembersList(
            workspace: workspace,
            directory: directory,
            leavesQuietly: _removed.contains,
            onShowEveryone: _showEveryone,
            onChangeRole: (anchor, uid) => unawaited(_changeRole(anchor, uid)),
            onRemove: (member) =>
                unawaited(_remove(member, workspace.workspace.name)),
          ),
          PendingInvitations(
            workspaceId: _id,
            roles: workspace.workspace.roles ?? const {},
            canRevoke:
                workspace.permissions.people.add ||
                workspace.permissions.workspace.delete,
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
}

/// How many people there are, the search field and a filter for each role.
class _Controls extends ConsumerWidget {
  const _Controls({
    required this.workspace,
    required this.directory,
    required this.search,
  });

  final WorkspaceModel workspace;
  final MembersDirectory directory;
  final TextEditingController search;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final margin = AppBreakpoints.margin(context);
    final provider = workspaceUsersViewModelProvider(workspace.id);
    final vm = ref.read(provider.notifier);
    final searching = ref.watch(
      provider.select((s) => s.searchQuery.isNotEmpty),
    );
    final filter = directory.activeFilter(
      ref.watch(provider.select((s) => s.filterRoleId)),
    );
    final total = directory.everyone.length;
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
                  isolate(workspace.name),
                  l10n.pplPeople(total),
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
                controller: search,
                textInputAction: TextInputAction.search,
                prefix: const Icon(AppIcons.search),
                suffix: searching
                    ? TTIconButton(
                        icon: AppIcons.close,
                        label: l10n.searchClearTooltip,
                        onPressed: () {
                          search.clear();
                          vm.setSearchQuery('');
                        },
                      )
                    : null,
                onChanged: vm.setSearchQuery,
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
                count: total,
                selected: filter == null,
                onSelected: (_) => vm.setFilterRole(null),
              ),
              for (final MapEntry(key: role, value: count)
                  in directory.filters.entries)
                TTChip(
                  label: workspace.roles?[role] ?? l10n.noRole,
                  count: count,
                  selected: filter == role,
                  onSelected: (on) => vm.setFilterRole(on ? role : null),
                ),
            ],
          ),
        const SizedBox(height: AppSpace.x2),
      ],
    );
  }
}

/// The people the search and the filter leave, as a sliver.
class _MembersList extends ConsumerStatefulWidget {
  const _MembersList({
    required this.workspace,
    required this.directory,
    required this.leavesQuietly,
    required this.onShowEveryone,
    required this.onChangeRole,
    required this.onRemove,
  });

  final WorkspaceContext workspace;
  final MembersDirectory directory;
  final bool Function(String uid) leavesQuietly;
  final VoidCallback onShowEveryone;
  final void Function(BuildContext anchor, String uid) onChangeRole;
  final ValueChanged<WorkspaceMemberModel> onRemove;

  @override
  ConsumerState<_MembersList> createState() => _MembersListState();
}

class _MembersListState extends ConsumerState<_MembersList> {
  late final _live = LiveRows<WorkspaceMemberModel>(
    idOf: (member) => member.uid,
    onSettled: () => setState(() {}),
  );

  /// The rows as last drawn: handing back the same widget is what spares a row
  /// that did not change while the user types.
  final _rows = <String, ({Object looks, Widget row})>{};

  @override
  void dispose() {
    _live.dispose();
    super.dispose();
  }

  Widget _row(
    WorkspaceMemberModel member,
    Map<String, dynamic>? rolePermissions,
  ) {
    final workspace = widget.workspace;
    final uid = member.uid;
    final phase = _live.phaseOf(uid);
    final roleName =
        workspace.workspace.roles?[member.roleId] ?? context.l10n.noRole;
    final actions = MemberActions.of(
      workspace: workspace,
      rolePermissions: rolePermissions,
      member: member,
    );
    final looks = (member, roleName, actions, phase, workspace.uid);
    if (_rows[uid] case final last? when last.looks == looks) return last.row;
    final row = TTPage(
      key: ValueKey(uid),
      padded: false,
      reading: true,
      child: LiveRow(
        phase: phase,
        child: Consumer(
          builder: (context, ref, _) => MemberRow(
            member: member,
            roleName: roleName,
            isMe: uid == workspace.uid,
            actions: actions,
            busy: ref.watch(
              workspaceUsersViewModelProvider(
                workspace.workspace.id,
              ).select((s) => s.isMemberBusy(uid)),
            ),
            onChangeRole: (anchor) => widget.onChangeRole(anchor, uid),
            onRemove: () => widget.onRemove(member),
          ),
        ),
      ),
    );
    _rows[uid] = (looks: looks, row: row);
    return row;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final id = widget.workspace.workspace.id;
    final (query, filter) = ref.watch(
      workspaceUsersViewModelProvider(
        id,
      ).select((s) => (s.searchQuery, s.filterRoleId)),
    );
    final rolePermissions = ref.watch(rolePermissionsProvider(id)).value;
    final members = WorkspaceUsersViewModel.filterMembers(
      _live.update(
        widget.directory.everyone,
        scope: id,
        quiet: widget.leavesQuietly,
      ),
      query: query,
      filterRoleId: widget.directory.activeFilter(filter),
    );
    if (members.isEmpty) {
      return SliverToBoxAdapter(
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
              onAction: widget.onShowEveryone,
            ),
          ),
        ),
      );
    }
    return SliverList.builder(
      itemCount: members.length,
      findChildIndexCallback: (key) {
        final uid = (key as ValueKey<String>).value;
        final index = members.indexWhere((member) => member.uid == uid);
        return index < 0 ? null : index;
      },
      itemBuilder: (_, index) => _row(members[index], rolePermissions),
    );
  }
}
