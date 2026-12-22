import 'dart:async';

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
      () => ref.invalidate(doneTasksProvider(selectedWorkspace.id)),
    );

    final l10n = context.l10n;
    final done = doneTasksProvider(selectedWorkspace.id);
    final list = TaskView(
      listKey: 'history_${selectedWorkspace.id}',
      tasks: ref.watch(done).whenData((page) => page.items),
      title: l10n.navHistoryFull,
      workspaceName: selectedWorkspace.name,
      emptyMessage: l10n.taskHistoryEmpty,
      emptyIcon: Icons.history_rounded,
      onRefresh: handleRefresh,
      onRetry: handleRefresh,
      scrollController: HomeScrollScope.controllerOf(context, 2),
    );
    // Older tasks load as the end of the list comes near.
    return NotificationListener<ScrollEndNotification>(
      onNotification: (notification) {
        final metrics = notification.metrics;
        if (metrics.axis == Axis.vertical && metrics.extentAfter < 600) {
          unawaited(ref.read(done.notifier).loadMore());
        }
        return false;
      },
      child: list,
    );
  }
}
