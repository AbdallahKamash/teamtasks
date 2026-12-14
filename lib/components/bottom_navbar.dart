import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';

/// Shared destination metadata for [BottomNavbar] and [NavigationRail].
class HomeDestination {
  const HomeDestination({
    required this.branchIndex,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.enabled = true,
  });

  final int branchIndex;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool enabled;

  static List<HomeDestination> buildList({
    required bool hasWorkspaces,
    required bool canEditWorkspace,
    AppLocalizations? l10n,
  }) {
    final t = l10n ?? lookupAppLocalizations(const Locale('ar'));
    return [
      HomeDestination(
        branchIndex: 0,
        label: t.navMyTasks,
        icon: Icons.task_alt_outlined,
        selectedIcon: Icons.task_alt_rounded,
      ),
      HomeDestination(
        branchIndex: 1,
        label: t.navAssignedShort,
        icon: Icons.assignment_ind_outlined,
        selectedIcon: Icons.assignment_ind_rounded,
        enabled: hasWorkspaces,
      ),
      HomeDestination(
        branchIndex: 2,
        label: t.navHistoryShort,
        icon: Icons.history_outlined,
        selectedIcon: Icons.history_rounded,
        enabled: hasWorkspaces,
      ),
      if (canEditWorkspace)
        HomeDestination(
          branchIndex: 3,
          label: t.navWorkspaceShort,
          icon: Icons.tune_outlined,
          selectedIcon: Icons.tune_rounded,
        ),
    ];
  }
}

/// Material 3 Bottom Navigation Bar for compact screens (< 720dp).
class BottomNavbar extends StatelessWidget {
  const BottomNavbar({
    super.key,
    required this.currentIndex,
    required this.hasWorkspaces,
    required this.canEditWorkspace,
    required this.onSelectTab,
  });

  final int currentIndex;
  final bool hasWorkspaces;
  final bool canEditWorkspace;
  final ValueChanged<int> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final destinations = HomeDestination.buildList(
      hasWorkspaces: hasWorkspaces,
      canEditWorkspace: canEditWorkspace,
      l10n: context.l10n,
    );
    final selectedPos = destinations
        .indexWhere((d) => d.branchIndex == currentIndex)
        .clamp(0, destinations.length - 1);

    return NavigationBar(
      selectedIndex: selectedPos,
      onDestinationSelected: (pos) {
        final dest = destinations[pos];
        if (!dest.enabled) return;
        unawaited(AppHaptics.selection());
        onSelectTab(dest.branchIndex);
      },
      destinations: [
        for (final dest in destinations)
          NavigationDestination(
            icon: Icon(dest.icon),
            selectedIcon: Icon(dest.selectedIcon),
            label: dest.label,
            enabled: dest.enabled,
            tooltip: dest.label,
          ),
      ],
    );
  }
}
