import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/models/pending_assignment_model.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/ui/core/widgets/app_back_button.dart';

/// Graceful Arabic fallback scaffold for missing/deleted entities or broken deep links.
class RouteMissingScreen extends StatelessWidget {
  const RouteMissingScreen({
    super.key,
    required this.message,
    this.icon = Icons.search_off_rounded,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton()),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Resolves a [TaskModel] by [taskId] (using [initialTask] as a fast path).
class TaskRouteLoader extends ConsumerWidget {
  const TaskRouteLoader({
    super.key,
    required this.taskId,
    required this.builder,
    this.initialTask,
  });

  final String taskId;
  final TaskModel? initialTask;
  final Widget Function(TaskModel task) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncTask = ref.watch(taskByIdProvider(taskId));
    final task = asyncTask.value ?? initialTask;
    if (task != null) return builder(task);

    if (asyncTask.hasError) {
      return const RouteMissingScreen(message: 'تعذّر تحميل بيانات المهمة.');
    }
    if (asyncTask.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return const RouteMissingScreen(message: 'هذه المهمة لم تعد موجودة.');
  }
}

/// Resolves a [WorkspaceModel] by [workspaceId] (using [initialWorkspace] as a fast path).
class WorkspaceRouteLoader extends ConsumerWidget {
  const WorkspaceRouteLoader({
    super.key,
    required this.workspaceId,
    required this.builder,
    this.initialWorkspace,
  });

  final String workspaceId;
  final WorkspaceModel? initialWorkspace;
  final Widget Function(WorkspaceModel workspace) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncWorkspace = ref.watch(workspaceByIdProvider(workspaceId));
    final workspace = asyncWorkspace.value ?? initialWorkspace;
    if (workspace != null) return builder(workspace);

    if (asyncWorkspace.hasError) {
      return const RouteMissingScreen(
        message: 'تعذّر تحميل مساحة العمل.',
      );
    }
    if (asyncWorkspace.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return const RouteMissingScreen(
      message: 'عذراً، مساحة العمل هذه لم تعد موجودة.',
    );
  }
}

/// Resolves a [PendingAssignmentModel] by [assignmentId].
class InvitationRouteLoader extends ConsumerWidget {
  const InvitationRouteLoader({
    super.key,
    required this.assignmentId,
    required this.builder,
    this.initialAssignment,
  });

  final String assignmentId;
  final PendingAssignmentModel? initialAssignment;
  final Widget Function(PendingAssignmentModel assignment) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (initialAssignment != null) return builder(initialAssignment!);
    return FutureBuilder<PendingAssignmentModel?>(
      future: ref
          .read(workspaceRepositoryProvider)
          .getPendingAssignmentById(assignmentId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final assignment = snapshot.data;
        if (assignment == null) {
          return const RouteMissingScreen(
            message: 'عذراً، هذه الدعوة لم تعد صالحة.',
          );
        }
        return builder(assignment);
      },
    );
  }
}
