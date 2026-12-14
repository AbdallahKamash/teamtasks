import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/utils/display_formatters.dart';
import 'package:teamtasks/ui/core/widgets/app_avatar.dart';
import 'package:teamtasks/ui/core/widgets/app_skeleton.dart';
import 'package:teamtasks/ui/features/home/view_models/home_shell_view_model.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({
    super.key,
    this.currentIndex = 0,
    this.onSelectTab,
  });

  final int currentIndex;
  final ValueChanged<int>? onSelectTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final userAsync = ref.watch(currentUserDataProvider);
    final shell = ref.watch(homeShellProvider);
    final scheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;

    void goTab(int index) {
      unawaited(AppHaptics.selection());
      Navigator.of(context).pop();
      onSelectTab?.call(index);
    }

    void pushRoute(String path) {
      unawaited(AppHaptics.selection());
      Navigator.of(context).pop();
      unawaited(context.push(path));
    }

    return Drawer(
      backgroundColor: scheme.surface,
      child: SafeArea(
        child: userAsync.when(
          data: (user) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: Row(
                  children: [
                    AppAvatar(
                      name: user?.displayName ?? l10n.defaultUserName,
                      imageUrl: user?.pfp,
                      radius: 26,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.displayName.orPlaceholder(
                                  l10n.defaultUserName,
                                ) ??
                                l10n.defaultUserName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          if (user?.email != null && user!.email.isNotEmpty)
                            Text(
                              user.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: semantic.textMuted),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.xs,
                  ),
                  children: [
                    _DrawerNavTile(
                      icon: Icons.task_alt_rounded,
                      label: l10n.navMyTasks,
                      selected: currentIndex == 0,
                      onTap: () => goTab(0),
                    ),
                    _DrawerNavTile(
                      icon: Icons.assignment_ind_rounded,
                      label: l10n.navAssignedFull,
                      selected: currentIndex == 1,
                      enabled: shell.hasWorkspaces,
                      onTap: () => goTab(1),
                    ),
                    _DrawerNavTile(
                      icon: Icons.history_rounded,
                      label: l10n.navHistoryFull,
                      selected: currentIndex == 2,
                      enabled: shell.hasWorkspaces,
                      onTap: () => goTab(2),
                    ),
                    if (shell.canEditWorkspace)
                      _DrawerNavTile(
                        icon: Icons.tune_rounded,
                        label: l10n.navWorkspaceFull,
                        selected: currentIndex == 3,
                        onTap: () => goTab(3),
                      ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                      child: Divider(),
                    ),
                    _DrawerNavTile(
                      icon: Icons.notifications_outlined,
                      label: l10n.navNotifications,
                      trailing: shell.unreadCount > 0
                          ? Badge.count(count: shell.unreadCount)
                          : null,
                      onTap: () => pushRoute(AppRoutes.notifications),
                    ),
                    _DrawerNavTile(
                      icon: Icons.add_business_outlined,
                      label: l10n.navAddWorkspace,
                      onTap: () => pushRoute(AppRoutes.addWorkspace),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: _DrawerNavTile(
                  icon: Icons.settings_outlined,
                  label: l10n.navSettings,
                  onTap: () => pushRoute(AppRoutes.settings),
                ),
              ),
            ],
          ),
          loading: () => const _DrawerLoadingSkeleton(),
          error: (_, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                l10n.accountLoadError,
                style: TextStyle(color: semantic.textMuted),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerNavTile extends StatelessWidget {
  const _DrawerNavTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.enabled = true,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final bool enabled;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      selected: selected,
      enabled: enabled,
      selectedTileColor: scheme.primary.withValues(alpha: 0.1),
      selectedColor: scheme.primary,
      leading: Icon(icon),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
        ),
      ),
      trailing: trailing,
      onTap: enabled ? onTap : null,
    );
  }
}

class _DrawerLoadingSkeleton extends StatelessWidget {
  const _DrawerLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              AppSkeletonBox(width: 52, height: 52, isCircle: true),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSkeletonBox(width: 120, height: 15),
                    SizedBox(height: 8),
                    AppSkeletonBox(width: 164, height: 11),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(),
        Expanded(
          child: ListView.builder(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: 5,
            itemBuilder: (_, _) => const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.md),
              child: Row(
                children: [
                  AppSkeletonBox(width: 22, height: 22, borderRadius: 6),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(child: AppSkeletonBox(height: 14)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
