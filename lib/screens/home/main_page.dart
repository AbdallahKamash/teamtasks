import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/app_drawer.dart';
import 'package:teamtasks/components/bottom_navbar.dart';
import 'package:teamtasks/components/workspace_swapper.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/widgets/connection_status_banner.dart';
import 'package:teamtasks/ui/features/home/view_models/home_shell_view_model.dart';

class MainPage extends ConsumerWidget {
  const MainPage({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const double _wideBreakpoint = 720;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shell = ref.watch(homeShellProvider);

    final requestedIndex = navigationShell.currentIndex;
    final currentIndex =
        (!shell.canEditWorkspace && requestedIndex >= 3) ? 0 : requestedIndex;
    if (currentIndex != requestedIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) navigationShell.goBranch(0);
      });
    }

    void selectTab(int index) {
      navigationShell.goBranch(
        index,
        initialLocation: index == currentIndex,
      );
    }

    final destinations = HomeDestination.buildList(
      hasWorkspaces: shell.hasWorkspaces,
      canEditWorkspace: shell.canEditWorkspace,
    );
    final selectedRailPos = destinations
        .indexWhere((d) => d.branchIndex == currentIndex)
        .clamp(0, destinations.length - 1);

    final showFab =
        shell.canAddTasks && (currentIndex == 0 || currentIndex == 1);

    return PopScope(
      canPop: currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && currentIndex != 0) {
          selectTab(0);
        }
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= _wideBreakpoint;

          return Scaffold(
            drawerEnableOpenDragGesture: false,
            drawer: AppDrawer(
              currentIndex: currentIndex,
              onSelectTab: selectTab,
            ),
            appBar: AppBar(
              elevation: 0,
              scrolledUnderElevation: 1,
              leadingWidth: 52,
              leading: Builder(
                builder: (ctx) => IconButton(
                  tooltip: 'القائمة',
                  icon: const Icon(Icons.menu_rounded),
                  onPressed: () => Scaffold.of(ctx).openDrawer(),
                ),
              ),
              title: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: const WorkspaceSwapper(),
              ),
              actions: [
                IconButton(
                  tooltip: 'التنبيهات',
                  onPressed: () => context.push(AppRoutes.notifications),
                  icon: Badge.count(
                    count: shell.unreadCount,
                    isLabelVisible: shell.unreadCount > 0,
                    child: Icon(
                      shell.unreadCount > 0
                          ? Icons.notifications_active_rounded
                          : Icons.notifications_none_rounded,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ),
            bottomNavigationBar: isWide
                ? null
                : BottomNavbar(
                    currentIndex: currentIndex,
                    hasWorkspaces: shell.hasWorkspaces,
                    canEditWorkspace: shell.canEditWorkspace,
                    onSelectTab: selectTab,
                  ),
            floatingActionButton: !isWide && showFab
                ? FloatingActionButton(
                    tooltip: 'إضافة مهمة',
                    onPressed: () => context.push(AppRoutes.addTask),
                    child: const Icon(Icons.add_rounded, size: 30),
                  )
                : null,
            body: Column(
              children: [
                ConnectionStatusBanner(
                  onRetry: () {
                    ref.invalidate(workspacesProvider);
                  },
                ),
                Expanded(
                  child: isWide
                      ? Row(
                          children: [
                            NavigationRail(
                              selectedIndex: selectedRailPos,
                              labelType: NavigationRailLabelType.all,
                              leading: showFab
                                  ? Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      child: FloatingActionButton(
                                        elevation: 0,
                                        tooltip: 'إضافة مهمة',
                                        onPressed: () =>
                                            context.push(AppRoutes.addTask),
                                        child: const Icon(Icons.add_rounded),
                                      ),
                                    )
                                  : null,
                              onDestinationSelected: (pos) {
                                final dest = destinations[pos];
                                if (!dest.enabled) return;
                                HapticFeedback.selectionClick();
                                selectTab(dest.branchIndex);
                              },
                              destinations: [
                                for (final dest in destinations)
                                  NavigationRailDestination(
                                    icon: Icon(dest.icon),
                                    selectedIcon: Icon(dest.selectedIcon),
                                    label: Text(dest.label),
                                    disabled: !dest.enabled,
                                  ),
                              ],
                            ),
                            const VerticalDivider(width: 1),
                            Expanded(child: navigationShell),
                          ],
                        )
                      : navigationShell,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
