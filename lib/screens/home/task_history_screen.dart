import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/screens/home/components/task_view.dart';
import 'package:teamtasks/screens/home/main_page.dart';
import 'package:teamtasks/ui/core/widgets/app_skeleton.dart';
import 'package:teamtasks/ui/core/widgets/no_workspace_view.dart';

class TaskHistoryScreen extends ConsumerWidget {
  const TaskHistoryScreen({super.key});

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
      () => ref.invalidate(taskHistoryProvider(selectedWorkspace.id)),
    );

    return TaskView(
      listKey: 'history_${selectedWorkspace.id}',
      tasks: ref.watch(taskHistoryProvider(selectedWorkspace.id)),
      title: 'سجل المهام',
      workspaceName: selectedWorkspace.name,
      emptyMessage: 'سجل المهام فارغ',
      emptyIcon: Icons.history_rounded,
      onRefresh: handleRefresh,
      onRetry: handleRefresh,
      scrollController: HomeScrollScope.controllerOf(context, 2),
    );
  }
}
