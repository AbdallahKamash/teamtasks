import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/notification_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/models/workspace_model.dart';

part 'home_shell_view_model.g.dart';

@immutable
class HomeShellState {
  const HomeShellState({
    required this.hasWorkspaces,
    required this.canEditWorkspace,
    required this.canAddTasks,
    required this.unreadCount,
    this.selectedWorkspace,
  });

  final bool hasWorkspaces;
  final bool canEditWorkspace;
  final bool canAddTasks;
  final int unreadCount;
  final WorkspaceModel? selectedWorkspace;
}

@riverpod
HomeShellState homeShell(Ref ref) {
  final workspaces = ref.watch(workspacesProvider).value ?? const [];
  final selected = ref.watch(selectedWorkspaceProvider);
  final perms = ref.watch(currentUserPermissionsProvider).value;
  final unreadCount = ref.watch(unreadNotificationsCountProvider);

  return HomeShellState(
    hasWorkspaces: workspaces.isNotEmpty,
    canEditWorkspace: (perms?.workspace.edit ?? false) && selected != null,
    canAddTasks: (perms?.tasks.add ?? false) && selected != null,
    unreadCount: unreadCount,
    selectedWorkspace: selected,
  );
}
