import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/permissions_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/avatar_stack.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/shell_avatar_action.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/shell_screen.dart';
import 'package:teamtasks/ui/features/workspace/view_models/workspace_home_view_model.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/home/workspace_exit_section.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/home/workspace_header.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/home/workspace_numerals.dart';

/// The selected workspace: what it is, who is in it and what the user may
/// change about it. Every member can open it.
///
/// The shell covers the states without a workspace.
class WorkspaceHomeScreen extends ConsumerWidget {
  const WorkspaceHomeScreen({super.key});

  Future<void> _refresh(
    BuildContext context,
    WidgetRef ref,
    String workspaceId,
  ) async {
    final done = await ref
        .read(workspaceHomeViewModelProvider(workspaceId).notifier)
        .refresh();
    if (done || !context.mounted) return;
    TTSnackbar.error(context, context.l10n.wspRefreshError);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspace = ref.watch(selectedWorkspaceProvider);
    if (workspace == null) {
      return ShellScreen(
        title: context.l10n.shellWorkspace,
        slivers: const [SliverToBoxAdapter(child: TTSkeletonList())],
      );
    }
    void refresh() => unawaited(_refresh(context, ref, workspace.id));
    return ShellScreen(
      title: context.l10n.shellWorkspace,
      // The header below names it, and switches.
      showWorkspaceSwitcher: false,
      onRefresh: () => _refresh(context, ref, workspace.id),
      slivers: [
        SliverToBoxAdapter(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.readingMaxWidth,
              ),
              child: _Body(workspace: workspace, onRetry: refresh),
            ),
          ),
        ),
      ],
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.workspace, required this.onRetry});

  final WorkspaceModel workspace;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final details = ref.watch(workspaceContextProvider(workspace.id));
    final loaded = details.value;
    final isLoading = loaded == null && !details.hasError;
    final margin = EdgeInsetsDirectional.symmetric(
      horizontal: AppBreakpoints.margin(context),
    );
    final role = loaded == null
        ? null
        : workspace.roles?[loaded.roleId] ?? l10n.wspNoRole;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpace.x4),
        Padding(
          padding: margin,
          child: WorkspaceHeader(
            workspace: workspace,
            role: role,
            isLoadingRole: isLoading,
            canSwitch: ShellAvatarAction.isShown(context),
          ),
        ),
        const SizedBox(height: AppSpace.x8),
        Padding(
          padding: margin,
          child: _Numerals(
            workspaceId: workspace.id,
            members: loaded?.members.length,
            isLoadingMembers: isLoading,
          ),
        ),
        if (loaded != null && loaded.members.isNotEmpty) ...[
          const SizedBox(height: AppSpace.x6),
          Padding(padding: margin, child: _People(loaded.members)),
        ],
        const SizedBox(height: AppSpace.x6),
        if (loaded == null && details.hasError)
          TTBanner(
            message: l10n.wspDetailsError,
            tone: TTBannerTone.caution,
            actionLabel: l10n.dsLayoutTryAgain,
            onAction: onRetry,
          ),
        if (isLoading)
          const TTSkeletonList(rows: 3, subtitle: false)
        else ...[
          _Navigation(
            workspaceId: workspace.id,
            permissions: loaded?.permissions,
          ),
          const SizedBox(height: AppSpace.x10),
          WorkspaceExitSection(
            workspace: workspace,
            canDelete: loaded?.permissions.workspace.delete ?? false,
          ),
        ],
      ],
    );
  }
}

class _Numerals extends ConsumerWidget {
  const _Numerals({
    required this.workspaceId,
    required this.members,
    required this.isLoadingMembers,
  });

  final String workspaceId;
  final int? members;
  final bool isLoadingMembers;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final open = ref.watch(
      myOpenTasksProvider(
        workspaceId,
      ).select((a) => (count: a.value?.length, failed: a.hasError)),
    );
    final done = ref.watch(
      doneTasksProvider(workspaceId).select(
        (a) => (
          count: a.value?.items.length,
          hasMore: a.value?.hasMore ?? false,
          failed: a.hasError,
        ),
      ),
    );
    return WorkspaceNumerals(
      numerals: [
        WorkspaceNumeral(
          count: members,
          caption: l10n.wspMembers,
          semanticLabel: l10n.wspMembersCount(members ?? 0),
          isLoading: isLoadingMembers,
        ),
        WorkspaceNumeral(
          count: open.count,
          caption: l10n.wspMyOpenTasks,
          semanticLabel: l10n.wspOpenTasksCount(open.count ?? 0),
          isLoading: !open.failed,
        ),
        WorkspaceNumeral(
          count: done.count,
          caption: l10n.wspDone,
          semanticLabel: done.hasMore
              ? l10n.wspDoneCountMore(done.count ?? 0)
              : l10n.wspDoneCount(done.count ?? 0),
          hasMore: done.hasMore,
          isLoading: !done.failed,
        ),
      ],
    );
  }
}

class _People extends StatelessWidget {
  const _People(this.members);

  final List<WorkspaceMemberModel> members;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      // The text beside it says the same.
      ExcludeSemantics(
        child: AvatarStack(
          people: [
            for (final member in members)
              (name: member.displayName, imageUrl: member.pfp),
          ],
        ),
      ),
      const SizedBox(width: AppSpace.x3),
      Flexible(
        child: Text(
          context.l10n.wspMembersCount(members.length),
          style: context.type.label.tabular,
        ),
      ),
    ],
  );
}

class _Navigation extends StatelessWidget {
  const _Navigation({required this.workspaceId, required this.permissions});

  final String workspaceId;

  /// Null when they could not be loaded.
  final Permissions? permissions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final roles = permissions?.roles;
    return Column(
      children: [
        for (final (icon, label, route) in [
          (
            AppIcons.users,
            l10n.wspMembers,
            AppRoutes.workspaceMembers(workspaceId),
          ),
          if (roles != null && (roles.add || roles.edit || roles.delete))
            (
              AppIcons.role,
              l10n.wspRolesPermissions,
              AppRoutes.workspaceRoles(workspaceId),
            ),
          if (permissions?.workspace.edit ?? false)
            (
              AppIcons.edit,
              l10n.editWorkspaceTitle,
              AppRoutes.workspaceEdit(workspaceId),
            ),
        ])
          TTListRow(
            leading: Icon(icon, size: AppIconSizes.md),
            title: Text(label),
            trailing: Icon(
              AppIcons.chevronEnd,
              size: AppIconSizes.md,
              color: context.colors.textSecondary,
            ),
            onTap: () => unawaited(context.push<void>(route)),
          ),
      ],
    );
  }
}
