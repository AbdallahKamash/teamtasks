import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/notification_providers.dart';
import 'package:teamtasks/data/services/network_status_service.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/adaptive_scaffold.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/shell/view_models/shell_view_model.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/shell_destination.dart';
import 'package:teamtasks/ui/features/tasks/views/quick_add_sheet.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart'
    show NameText;
import 'package:teamtasks/ui/features/workspace/views/widgets/switcher/workspace_switcher.dart';

/// The frame around the four destinations: navigation, connection banner and
/// the "New task" action.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _select(WidgetRef ref, int index) {
    final shell = navigationShell;
    if (index != shell.currentIndex) {
      shell.goBranch(index);
      return;
    }
    // Not goBranch(initialLocation: true), which would reset `?tab=`.
    shell.route.branches[index].navigatorKey.currentState?.popUntil(
      (route) => route.isFirst,
    );
    ref.read(shellTabReselectProvider.notifier).notify(ShellTab.values[index]);
  }

  Widget? _banner(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    void recheck() =>
        unawaited(ref.read(networkStatusProvider.notifier).recheck());
    return switch (ref.watch(shellConnectionProvider)) {
      AppConnectionStatus.online => null,
      AppConnectionStatus.syncing => TTBanner(
        message: l10n.networkSyncingBanner,
        icon: AppIcons.refresh,
      ),
      AppConnectionStatus.offline => TTBanner(
        message: l10n.networkOfflineBanner,
        tone: TTBannerTone.offline,
        actionLabel: l10n.retryLabel,
        onAction: recheck,
      ),
      AppConnectionStatus.degraded => TTBanner(
        message: l10n.networkDegradedBanner,
        tone: TTBannerTone.caution,
        actionLabel: l10n.retryLabel,
        onAction: recheck,
      ),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final shell = navigationShell;
    final tab = ShellTab.values[shell.currentIndex];
    // Includes the pending invitations.
    final unread = ref.watch(unreadNotificationsCountProvider);
    final canAdd = ref.watch(canAddTasksProvider);
    final sidebar = context.navigationKind == NavigationKind.sidebar;
    void addTask() => unawaited(showQuickAddSheet(context));

    return PopScope(
      // Android's Back returns to the first destination before it leaves.
      canPop: tab == ShellTab.today,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(ShellTab.today.index);
      },
      child: AdaptiveScaffold(
        index: shell.currentIndex,
        onDestinationSelected: (index) => _select(ref, index),
        destinations: [
          for (final tab in ShellTab.values)
            AdaptiveDestination(
              label: tab.label(l10n),
              icon: _icons(tab).$1,
              selectedIcon: _icons(tab).$2,
              badgeCount: tab == ShellTab.inbox ? unread : 0,
            ),
        ],
        banner: _banner(context, ref),
        floatingAction: !sidebar && canAdd && tab.offersNewTask
            ? TTFocusWithin(
                child: FloatingActionButton(
                  heroTag: null,
                  tooltip: l10n.addTaskTitle,
                  onPressed: withSelectionHaptic(addTask),
                  child: const Icon(AppIcons.add, size: AppIconSizes.lg),
                ),
              )
            : null,
        sidebarHeader: Padding(
          padding: const EdgeInsets.only(top: AppSpace.x3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const WorkspaceSwitcherButton(
                margin: AdaptiveScaffold.sidebarMargin,
              ),
              if (canAdd)
                // Keeps its place, so that the destinations do not jump when
                // the user moves between them.
                Visibility(
                  visible: tab.offersNewTask,
                  maintainState: true,
                  maintainAnimation: true,
                  maintainSize: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AdaptiveScaffold.sidebarMargin,
                      vertical: AppSpace.x2,
                    ),
                    child: TTButton(
                      label: l10n.addTaskTitle,
                      icon: AppIcons.add,
                      expand: true,
                      onPressed: addTask,
                    ),
                  ),
                ),
            ],
          ),
        ),
        sidebarFooter: const _Account(),
        body: shell,
      ),
    );
  }
}

(IconData, IconData) _icons(ShellTab tab) => switch (tab) {
  ShellTab.today => (AppIcons.today, AppIcons.todaySelected),
  ShellTab.tasks => (AppIcons.tasks, AppIcons.tasksSelected),
  ShellTab.inbox => (AppIcons.inbox, AppIcons.inboxSelected),
  ShellTab.workspace => (AppIcons.workspace, AppIcons.workspaceSelected),
};

/// The signed-in user at the bottom of the sidebar.
class _Account extends ConsumerWidget {
  const _Account();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final account = ref.watch(shellAccountProvider);
    final named = account.name.isNotEmpty;
    return TTListRow(
      margin: AdaptiveScaffold.sidebarMargin,
      showDivider: false,
      leading: TTAvatar(name: account.name, imageUrl: account.imageUrl),
      // Without a name it is the email, which must stay left-to-right.
      title: NameText(named ? account.name : l10n.settingsTitle, maxLines: 1),
      semanticLabel: named
          ? l10n.shellAccountSemantics(account.name)
          : l10n.settingsTitle,
      onTap: () => unawaited(context.push<void>(AppRoutes.settings)),
    );
  }
}
