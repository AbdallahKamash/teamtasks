import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/network_status_service.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';

part 'workspace_switcher_view_model.g.dart';

@immutable
class WorkspaceSwitcherState {
  const WorkspaceSwitcherState({
    required this.workspaces,
    required this.selected,
    required this.activeRoleTitle,
    required this.isLoading,
    required this.hasError,
    required this.connectionStatus,
  });

  final List<WorkspaceModel> workspaces;
  final WorkspaceModel? selected;
  final String? activeRoleTitle;
  final bool isLoading;
  final bool hasError;
  final AppConnectionStatus connectionStatus;

  static List<WorkspaceModel> filterList(
    List<WorkspaceModel> items,
    String rawQuery,
  ) {
    final q = rawQuery.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((w) {
      final nameMatch = w.name.toLowerCase().contains(q);
      final descMatch = (w.description ?? '').toLowerCase().contains(q);
      return nameMatch || descMatch;
    }).toList();
  }
}

@riverpod
class WorkspaceSwitcherViewModel extends _$WorkspaceSwitcherViewModel {
  @override
  WorkspaceSwitcherState build() {
    final workspacesAsync = ref.watch(workspacesProvider);
    final selected = ref.watch(selectedWorkspaceProvider);
    final connectionStatus = ref.watch(networkStatusProvider);

    String? roleTitle;
    if (selected != null) {
      try {
        final uid = ref.watch(authStateProvider).value?.uid;
        if (uid != null) {
          final members = ref
              .watch(workspaceMembersProvider(selected.id))
              .value;
          final roleId = members
              ?.where((m) => m.uid == uid)
              .firstOrNull
              ?.roleId;
          if (roleId != null) {
            roleTitle = selected.roles?[roleId];
          }
        }
      } catch (_) {
        roleTitle = null;
      }
    }

    return WorkspaceSwitcherState(
      workspaces: workspacesAsync.value ?? const <WorkspaceModel>[],
      selected: selected,
      activeRoleTitle: roleTitle,
      isLoading: !workspacesAsync.hasValue && workspacesAsync.isLoading,
      hasError: !workspacesAsync.hasValue && workspacesAsync.hasError,
      connectionStatus: connectionStatus,
    );
  }

  Future<void> selectWorkspace(String workspaceId) async {
    final selection = ref.read(selectedWorkspaceIdProvider.notifier);
    await AppHaptics.selection();
    await selection.select(workspaceId);
  }

  void retry() {
    ref.invalidate(workspacesProvider);
  }
}
