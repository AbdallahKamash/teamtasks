import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/screens/home/main_page.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';
import 'package:teamtasks/ui/core/widgets/app_avatar.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/core/widgets/no_workspace_view.dart';

class WorkspaceSettings extends ConsumerWidget {
  const WorkspaceSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedWorkspace = ref.watch(selectedWorkspaceProvider);
    if (selectedWorkspace == null) {
      return const SafeArea(child: NoWorkspaceView());
    }

    final perms = ref.watch(currentUserPermissionsProvider).value;
    final canEditWorkspace =
        perms == null || perms.workspace.edit || perms.workspace.delete;
    final canManageRoles =
        perms == null ||
        perms.roles.add ||
        perms.roles.edit ||
        perms.roles.delete;
    final canManageUsers =
        perms == null ||
        perms.people.add ||
        perms.people.edit ||
        perms.people.delete;

    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final wsColor = ColorUtils.parseHexColor(selectedWorkspace.color);

    return SafeArea(
      child: SingleChildScrollView(
        controller: HomeScrollScope.controllerOf(context, 3),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg + MediaQuery.viewPaddingOf(context).bottom,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: AppAvatar(
                    name: selectedWorkspace.name,
                    imageUrl: selectedWorkspace.logoUrl,
                    radius: 52,
                    backgroundColor: wsColor,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  selectedWorkspace.name,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (selectedWorkspace.description != null &&
                    selectedWorkspace.description!.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    selectedWorkspace.description!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: semantic.textMuted,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                if (canEditWorkspace) ...[
                  AppPrimaryButton(
                    label: l10n.workspaceSettingsEditWorkspace,
                    icon: Icons.edit_rounded,
                    onPressed: () => ref
                        .read(routerProvider)
                        .push(
                          AppRoutes.editWorkspace(selectedWorkspace.id),
                          extra: selectedWorkspace,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (canManageRoles) ...[
                  AppOutlinedButton(
                    label: l10n.workspaceSettingsEditScheme,
                    icon: Icons.account_tree_rounded,
                    onPressed: () => ref
                        .read(routerProvider)
                        .push(
                          AppRoutes.editWorkspaceScheme(selectedWorkspace.id),
                          extra: selectedWorkspace,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (canManageUsers)
                  AppOutlinedButton(
                    label: l10n.workspaceSettingsMembersPermissions,
                    icon: Icons.people_outline_rounded,
                    onPressed: () => ref
                        .read(routerProvider)
                        .push(AppRoutes.workspaceUsers(selectedWorkspace.id)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
