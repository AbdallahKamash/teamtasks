import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/app_drawer.dart';
import 'package:teamtasks/components/bottom_navbar.dart';
import 'package:teamtasks/components/workspace_swapper.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/widgets/connection_status_banner.dart';
import 'package:teamtasks/ui/features/home/view_models/home_shell_view_model.dart';

/// Exposes per-branch [ScrollController]s so re-tapping an active destination
/// smoothly scrolls the visible branch list back to the top.
class HomeScrollScope extends InheritedWidget {
  const HomeScrollScope({
    super.key,
    required this.controllers,
    required super.child,
  });

  final Map<int, ScrollController> controllers;

  static ScrollController? controllerOf(BuildContext context, int branchIndex) {
    final scope = context.dependOnInheritedWidgetOfExactType<HomeScrollScope>();
    return scope?.controllers[branchIndex];
  }

  @override
  bool updateShouldNotify(HomeScrollScope oldWidget) =>
      controllers != oldWidget.controllers;
}

class MainPage extends ConsumerStatefulWidget {
  const MainPage({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const double _wideBreakpoint = 720;

  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage> {
  late final Map<int, ScrollController> _branchControllers = {
    for (var i = 0; i < 4; i++) i: ScrollController(),
  };

  @override
  void dispose() {
    for (final controller in _branchControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _scrollBranchToTop(int index) {
    final ctrl = _branchControllers[index];
    if (ctrl == null || !ctrl.hasClients || ctrl.offset <= 0) return;
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      ctrl.jumpTo(0);
    } else {
      ctrl.animateTo(
        0,
        duration: AppDurations.medium,
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final shell = ref.watch(homeShellProvider);

    final requestedIndex = widget.navigationShell.currentIndex;
    final currentIndex = (!shell.canEditWorkspace && requestedIndex >= 3)
        ? 0
        : requestedIndex;
    if (currentIndex != requestedIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) widget.navigationShell.goBranch(0);
      });
    }

    void selectTab(int index) {
      final isReselect = index == currentIndex;
      if (isReselect) {
        _scrollBranchToTop(index);
      }
      widget.navigationShell.goBranch(index, initialLocation: isReselect);
    }

    final l10n = context.l10n;
    final destinations = HomeDestination.buildList(
      hasWorkspaces: shell.hasWorkspaces,
      canEditWorkspace: shell.canEditWorkspace,
      l10n: l10n,
    );
    final selectedRailPos = destinations
        .indexWhere((d) => d.branchIndex == currentIndex)
        .clamp(0, destinations.length - 1);

    final showFab =
        shell.canAddTasks && (currentIndex == 0 || currentIndex == 1);

    final shellContent = HomeScrollScope(
      controllers: _branchControllers,
      child: widget.navigationShell,
    );

    return PopScope(
      canPop: currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && currentIndex != 0) {
          selectTab(0);
        }
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= MainPage._wideBreakpoint;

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
                  tooltip: l10n.menuTooltip,
                  icon: const Icon(Icons.menu_rounded),
                  onPressed: () {
                    unawaited(AppHaptics.selection());
                    Scaffold.of(ctx).openDrawer();
                  },
                ),
              ),
              title: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: const WorkspaceSwapper(),
              ),
              actions: [
                IconButton(
                  tooltip: l10n.navNotifications,
                  onPressed: () {
                    unawaited(AppHaptics.selection());
                    unawaited(context.push(AppRoutes.notifications));
                  },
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
                    tooltip: l10n.addTaskTooltip,
                    onPressed: () {
                      unawaited(AppHaptics.light());
                      unawaited(context.push(AppRoutes.addTask));
                    },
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
                                        tooltip: l10n.addTaskTooltip,
                                        onPressed: () {
                                          unawaited(AppHaptics.light());
                                          unawaited(
                                            context.push(AppRoutes.addTask),
                                          );
                                        },
                                        child: const Icon(Icons.add_rounded),
                                      ),
                                    )
                                  : null,
                              onDestinationSelected: (pos) {
                                final dest = destinations[pos];
                                if (!dest.enabled) return;
                                unawaited(AppHaptics.selection());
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
                            Expanded(child: shellContent),
                          ],
                        )
                      : shellContent,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
