import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/app_dialog.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/invitation_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/network_status_service.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/permissions_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/screens/legacy_feedback.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/utils/display_formatters.dart';
import 'package:teamtasks/ui/core/widgets/app_avatar.dart';
import 'package:teamtasks/ui/core/widgets/app_back_button.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/core/widgets/app_skeleton.dart';
import 'package:teamtasks/ui/features/workspace/view_models/workspace_users_view_model.dart';

class WorkspaceUsersScreen extends ConsumerStatefulWidget {
  const WorkspaceUsersScreen({required this.workspaceId, super.key});

  final String workspaceId;

  @override
  ConsumerState<WorkspaceUsersScreen> createState() =>
      _WorkspaceUsersScreenState();
}

class _WorkspaceUsersScreenState extends ConsumerState<WorkspaceUsersScreen> {
  final _emailController = TextEditingController();
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    unawaited(AppHaptics.light());
    ref.invalidate(workspacesProvider);
    ref.invalidate(workspaceMembersProvider(widget.workspaceId));
    ref.invalidate(rolePermissionsProvider(widget.workspaceId));
    await ref.read(networkStatusProvider.notifier).recheck();
  }

  Future<void> _confirmAndRemoveMember({
    required WorkspaceMemberModel member,
    required List<WorkspaceMemberModel> members,
    required Map<String, dynamic> rolePermissions,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = context.l10n;
    final currentUid = ref.read(authStateProvider).value?.uid ?? '';
    final isSelf = member.uid == currentUid;
    final isLastAdmin = WorkspaceUsersViewModel.isLastAdminMember(
      target: member,
      members: members,
      rolePermissions: rolePermissions,
    );

    if (isLastAdmin) {
      Toast.warning(
        isSelf ? l10n.cannotRemoveSelfTitle : l10n.cannotRemoveMemberTitle,
        message: isSelf ? l10n.onlyAdminSelfMessage : l10n.keepOneAdminMessage,
      );
      return;
    }

    final danger = context.semanticColors.danger;
    final confirm = await showAppDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.removeMemberTitle),
        content: Text(l10n.removeMemberConfirm(member.displayName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: danger),
            child: Text(l10n.deleteLabel),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final result = await ref
        .read(workspaceUsersViewModelProvider(widget.workspaceId).notifier)
        .removeMember(
          member: member,
          members: members,
          rolePermissions: rolePermissions,
        );
    showFeedbackToast(result.feedback);
    if (result.ok && isSelf && mounted) {
      ref.read(routerProvider).go(AppRoutes.home);
    }
  }

  Future<void> _pickAndUpdateRole({
    required WorkspaceMemberModel member,
    required Map<String, String> roles,
    required List<WorkspaceMemberModel> members,
    required Map<String, dynamic> rolePermissions,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final pick = await showAppDialog<_RolePick>(
      context: context,
      builder: (_) =>
          _RoleSelectionDialog(currentRoleId: member.roleId, roles: roles),
    );
    // A null result means the dialog was dismissed (barrier, Back, Esc or
    // Cancel): keep the current role instead of clearing it.
    if (pick == null || !mounted) return;
    final newRole = switch (pick) {
      _NoRole() => null,
      _Role(:final roleId) => roleId,
    };
    final result = await ref
        .read(workspaceUsersViewModelProvider(widget.workspaceId).notifier)
        .updateMemberRole(
          member: member,
          newRoleId: newRole,
          members: members,
          rolePermissions: rolePermissions,
        );
    showFeedbackToast(result.feedback);
  }

  @override
  Widget build(BuildContext context) {
    final workspacesAsync = ref.watch(workspacesProvider);
    final membersAsync = ref.watch(
      workspaceMembersProvider(widget.workspaceId),
    );
    final rolePermissionsAsync = ref.watch(
      rolePermissionsProvider(widget.workspaceId),
    );
    final permsAsync = ref.watch(currentUserPermissionsProvider);
    final uiState = ref.watch(
      workspaceUsersViewModelProvider(widget.workspaceId),
    );
    final vm = ref.read(
      workspaceUsersViewModelProvider(widget.workspaceId).notifier,
    );
    final l10n = context.l10n;
    final semantic = context.semanticColors;

    return workspacesAsync.when(
      data: (workspaces) {
        final workspace = workspaces
            .where((w) => w.id == widget.workspaceId)
            .firstOrNull;
        if (workspace == null) {
          return Scaffold(
            appBar: AppBar(
              leading: const AppBackButton(),
              title: Text(l10n.workspaceUsersTitle),
            ),
            body: Center(child: Text(l10n.workspaceNotFound)),
          );
        }

        final roles = workspace.roles ?? const <String, String>{};
        final assignable = ref.watch(
          assignableRolesProvider(widget.workspaceId),
        );
        final currentUid = ref.watch(authStateProvider).value?.uid;
        final rolePermissions =
            rolePermissionsAsync.value ?? const <String, dynamic>{};
        final perms = permsAsync.value ?? emptyPermissions();
        final allMembers = membersAsync.value ?? const <WorkspaceMemberModel>[];

        return Scaffold(
          appBar: AppBar(
            leading: const AppBackButton(),
            title: Text(l10n.workspaceUsersTitle),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: RefreshIndicator.adaptive(
                  onRefresh: _refresh,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    slivers: [
                      if (perms.people.add)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.md,
                              AppSpacing.md,
                              AppSpacing.md,
                              AppSpacing.xs,
                            ),
                            child: _InviteCard(
                              workspace: workspace,
                              roles: roles,
                              assignableRoles: assignable,
                              perms: perms,
                              emailController: _emailController,
                              uiState: uiState,
                              vm: vm,
                              members: allMembers,
                            ),
                          ),
                        ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            AppSpacing.md,
                            AppSpacing.md,
                            AppSpacing.xs,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    l10n.workspaceUsersListTitle,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  TextButton.icon(
                                    onPressed: vm.toggleFilterChips,
                                    icon: const Icon(
                                      Icons.filter_list_rounded,
                                      size: 20,
                                    ),
                                    label: Text(
                                      uiState.filterRoleId == null
                                          ? l10n.filterLabel
                                          : l10n.filterActiveLabel,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              TextField(
                                controller: _searchController,
                                onChanged: vm.setSearchQuery,
                                decoration: InputDecoration(
                                  hintText: l10n.workspaceUsersSearchHint,
                                  prefixIcon: const Icon(Icons.search_rounded),
                                  suffixIcon: uiState.searchQuery.isNotEmpty
                                      ? IconButton(
                                          tooltip: l10n.searchClearTooltip,
                                          onPressed: () {
                                            _searchController.clear();
                                            vm.setSearchQuery('');
                                          },
                                          icon: const Icon(Icons.close_rounded),
                                        )
                                      : null,
                                ),
                              ),
                              if (uiState.showFilterChips) ...[
                                const SizedBox(height: AppSpacing.sm),
                                Wrap(
                                  spacing: AppSpacing.xs,
                                  runSpacing: AppSpacing.xs,
                                  children: [
                                    FilterChip(
                                      label: Text(l10n.allLabel),
                                      selected: uiState.filterRoleId == null,
                                      onSelected: (_) => vm.setFilterRole(null),
                                    ),
                                    ...roles.entries.map(
                                      (entry) => FilterChip(
                                        label: Text(entry.value),
                                        selected:
                                            uiState.filterRoleId == entry.key,
                                        onSelected: (_) => vm.setFilterRole(
                                          uiState.filterRoleId == entry.key
                                              ? null
                                              : entry.key,
                                        ),
                                      ),
                                    ),
                                    FilterChip(
                                      label: Text(
                                        l10n.workspaceUsersUnassignedFilter,
                                      ),
                                      selected:
                                          uiState.filterRoleId ==
                                          unassignedRoleFilter,
                                      onSelected: (_) => vm.setFilterRole(
                                        uiState.filterRoleId ==
                                                unassignedRoleFilter
                                            ? null
                                            : unassignedRoleFilter,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      membersAsync.when(
                        data: (members) {
                          final filtered =
                              WorkspaceUsersViewModel.filterMembers(
                                members,
                                query: uiState.searchQuery,
                                filterRoleId: uiState.filterRoleId,
                              );

                          if (filtered.isEmpty) {
                            return SliverFillRemaining(
                              hasScrollBody: false,
                              child: Center(
                                child: Text(
                                  l10n.workspaceUsersNoneFound,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: semantic.textMuted),
                                ),
                              ),
                            );
                          }

                          return SliverPadding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            sliver: SliverList.builder(
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final member = filtered[index];
                                final roleName = roles[member.roleId]
                                    .orPlaceholder(
                                      l10n.workspaceUsersUnassignedFilter,
                                    );
                                final isAdmin =
                                    WorkspaceUsersViewModel.roleHasAllAdminPermissions(
                                      member.roleId,
                                      rolePermissions,
                                    );
                                final isBusy = uiState.isMemberBusy(member.uid);

                                return _MemberCard(
                                  member: member,
                                  roleName: roleName,
                                  isAdmin: isAdmin,
                                  isBusy: isBusy,
                                  canEditRole:
                                      perms.people.edit &&
                                      member.uid != currentUid,
                                  canRemove: perms.people.delete,
                                  onEditRole: () => _pickAndUpdateRole(
                                    member: member,
                                    roles: assignable,
                                    members: members,
                                    rolePermissions: rolePermissions,
                                  ),
                                  onRemove: () => _confirmAndRemoveMember(
                                    member: member,
                                    members: members,
                                    rolePermissions: rolePermissions,
                                  ),
                                );
                              },
                            ),
                          );
                        },
                        loading: () => const SliverToBoxAdapter(
                          child: MembersListSkeleton(),
                        ),
                        error: (_, _) => SliverFillRemaining(
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l10n.workspaceUsersLoadError,
                                  style: TextStyle(color: semantic.danger),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                OutlinedButton.icon(
                                  onPressed: _refresh,
                                  icon: const Icon(
                                    Icons.refresh_rounded,
                                    size: 18,
                                  ),
                                  label: Text(l10n.retryLabel),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height:
                              AppSpacing.xl +
                              MediaQuery.viewPaddingOf(context).bottom,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      loading: () => Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text(l10n.workspaceUsersTitle),
        ),
        body: const MembersListSkeleton(),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text(l10n.workspaceUsersTitle),
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.workspaceDataLoadError),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: _refresh,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(l10n.retryLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InviteCard extends StatelessWidget {
  const _InviteCard({
    required this.workspace,
    required this.roles,
    required this.assignableRoles,
    required this.perms,
    required this.emailController,
    required this.uiState,
    required this.vm,
    required this.members,
  });

  final WorkspaceModel workspace;
  final Map<String, String> roles;
  final Map<String, String> assignableRoles;
  final Permissions perms;
  final TextEditingController emailController;
  final WorkspaceUsersUiState uiState;
  final WorkspaceUsersViewModel vm;
  final List<WorkspaceMemberModel> members;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;

    if (roles.isEmpty) {
      final canConfigureRoles = perms.roles.add || perms.roles.edit;
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 56,
                color: semantic.warning,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.workspaceNoRolesTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.workspaceNoRolesSubtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: semantic.textMuted,
                ),
              ),
              if (canConfigureRoles) ...[
                const SizedBox(height: AppSpacing.md),
                Consumer(
                  builder: (context, ref, _) => AppPrimaryButton(
                    label: l10n.workspaceSetupRolesButton,
                    onPressed: () => ref
                        .read(routerProvider)
                        .push(
                          AppRoutes.editWorkspaceScheme(workspace.id),
                          extra: workspace,
                        ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final safeRoleId = assignableRoles.containsKey(uiState.selectedInviteRoleId)
        ? uiState.selectedInviteRoleId
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                  child: Icon(
                    Icons.person_add_outlined,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.inviteMemberTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              textAlign: context.isRtl ? TextAlign.right : TextAlign.left,
              textInputAction: TextInputAction.done,
              enabled: !uiState.isInviting,
              decoration: InputDecoration(
                labelText: l10n.authFieldEmail,
                prefixIcon: const Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: safeRoleId,
              isExpanded: true,
              items: assignableRoles.entries
                  .map(
                    (entry) => DropdownMenuItem<String>(
                      value: entry.key,
                      child: Text(entry.value, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: uiState.isInviting ? null : vm.setInviteRole,
              decoration: InputDecoration(
                labelText: l10n.inviteRoleLabel,
                prefixIcon: const Icon(Icons.work_outline_rounded),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppPrimaryButton(
              label: l10n.inviteSendButton,
              isLoading: uiState.isInviting,
              onPressed: () async {
                final result = await vm.inviteUser(
                  workspace: workspace,
                  rawEmail: emailController.text,
                  currentMembers: members,
                );
                showFeedbackToast(result.feedback);
                if (result.ok && context.mounted) emailController.clear();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.member,
    required this.roleName,
    required this.isAdmin,
    required this.isBusy,
    required this.canEditRole,
    required this.canRemove,
    required this.onEditRole,
    required this.onRemove,
  });

  final WorkspaceMemberModel member;
  final String roleName;
  final bool isAdmin;
  final bool isBusy;
  final bool canEditRole;
  final bool canRemove;
  final VoidCallback onEditRole;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AppAvatar(
                  name: member.displayName,
                  imageUrl: member.pfp,
                  radius: 22,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.displayName,
                        style: theme.textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        member.email,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: semantic.textMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                _BadgePill(
                  icon: Icons.work_outline_rounded,
                  label: roleName,
                  color: semantic.info,
                ),
                if (isAdmin)
                  _BadgePill(
                    icon: Icons.admin_panel_settings_rounded,
                    label: l10n.schemeAdminBadge,
                    color: semantic.warning,
                  ),
              ],
            ),
            if (canEditRole || canRemove) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  if (canEditRole)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isBusy ? null : onEditRole,
                        icon: isBusy
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.edit_outlined, size: 18),
                        label: Text(l10n.editRoleLabel),
                      ),
                    ),
                  if (canEditRole && canRemove)
                    const SizedBox(width: AppSpacing.xs),
                  if (canRemove)
                    IconButton(
                      onPressed: isBusy ? null : onRemove,
                      icon: const Icon(Icons.delete_outline_rounded),
                      style: IconButton.styleFrom(
                        foregroundColor: semantic.danger,
                        backgroundColor: semantic.danger.withValues(
                          alpha: 0.12,
                        ),
                      ),
                      tooltip: l10n.removeMemberTooltip,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BadgePill extends StatelessWidget {
  const _BadgePill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Result of [_RoleSelectionDialog]. Dismissing the dialog returns `null`,
/// which is distinct from explicitly choosing "no role".
sealed class _RolePick {
  const _RolePick();
}

final class _NoRole extends _RolePick {
  const _NoRole();
}

final class _Role extends _RolePick {
  const _Role(this.roleId);
  final String roleId;
}

class _RoleSelectionDialog extends StatelessWidget {
  const _RoleSelectionDialog({this.currentRoleId, required this.roles});

  final String? currentRoleId;
  final Map<String, String> roles;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.changeRoleDialogTitle),
      content: SizedBox(
        width: 360,
        child: RadioGroup<String?>(
          groupValue: currentRoleId,
          onChanged: (val) => Navigator.of(
            context,
          ).pop<_RolePick>(val == null ? const _NoRole() : _Role(val)),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: roles.length + 1,
            itemBuilder: (dialogContext, index) {
              if (index == 0) {
                return ListTile(
                  title: Text(l10n.workspaceUsersUnassignedFilter),
                  leading: const Radio<String?>(value: null),
                  onTap: () => Navigator.of(
                    dialogContext,
                  ).pop<_RolePick>(const _NoRole()),
                );
              }
              final entry = roles.entries.elementAt(index - 1);
              return ListTile(
                title: Text(entry.value),
                leading: Radio<String?>(value: entry.key),
                onTap: () => Navigator.of(
                  dialogContext,
                ).pop<_RolePick>(_Role(entry.key)),
              );
            },
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelLabel),
        ),
      ],
    );
  }
}
