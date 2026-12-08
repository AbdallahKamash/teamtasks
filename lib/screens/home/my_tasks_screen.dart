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
import 'package:teamtasks/ui/features/home/view_models/tasks_list_view_model.dart';

class MyTasksScreen extends ConsumerWidget {
  const MyTasksScreen({super.key});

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
      () => ref.invalidate(assignedTasksProvider(selectedWorkspace.id)),
    );

    final l10n = context.l10n;
    return TaskView(
      listKey: 'my_${selectedWorkspace.id}',
      tasks: ref.watch(assignedTasksProvider(selectedWorkspace.id)),
      title: l10n.navMyTasks,
      workspaceName: selectedWorkspace.name,
      emptyMessage: l10n.myTasksEmpty,
      emptyIcon: Icons.task_alt_rounded,
      highlightPendingReview: true,
      onRefresh: handleRefresh,
      onRetry: handleRefresh,
      scrollController: HomeScrollScope.controllerOf(context, 0),
      filter: (tasks) =>
          TasksListViewModel.filterMyTasks(tasks, currentUser.uid),
    );
  }
}
