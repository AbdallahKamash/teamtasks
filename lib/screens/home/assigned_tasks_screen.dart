import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/screens/home/components/task_view.dart';
import 'package:teamtasks/screens/home/main_page.dart';
import 'package:teamtasks/ui/core/widgets/app_skeleton.dart';
import 'package:teamtasks/ui/core/widgets/no_workspace_view.dart';

class AssignedTasksScreen extends ConsumerWidget {
  const AssignedTasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedWorkspace = ref.watch(selectedWorkspaceProvider);
    final currentUser = ref.watch(authStateProvider).value;

    if (selectedWorkspace == null) {
      return NoWorkspaceView(
        onCreateWorkspace: () => context.push(AppRoutes.addWorkspace),
      );
    }

    if (currentUser == null) {
      return const TaskListSkeleton();
    }

    Future<void> handleRefresh() => triggerTaskRefresh(
      ref,
      selectedWorkspace.id,
      () => ref.invalidate(assignedByMeOpenTasksProvider(selectedWorkspace.id)),
    );

    final l10n = context.l10n;
    return TaskView(
      listKey: 'assigned_${selectedWorkspace.id}',
      tasks: ref.watch(assignedByMeOpenTasksProvider(selectedWorkspace.id)),
      title: l10n.navAssignedFull,
      workspaceName: selectedWorkspace.name,
      emptyMessage: l10n.assignedTasksEmpty,
      emptyIcon: Icons.assignment_ind_rounded,
      onRefresh: handleRefresh,
      onRetry: handleRefresh,
      scrollController: HomeScrollScope.controllerOf(context, 1),
      filter: (tasks) => tasks.where((t) => !t.taskStatus.isCompleted).toList(),
    );
  }
}
