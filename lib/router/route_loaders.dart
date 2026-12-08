import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/pending_assignment_model.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/widgets/app_back_button.dart';
import 'package:teamtasks/ui/core/widgets/app_skeleton.dart';

/// Graceful Arabic fallback scaffold for missing/deleted entities or network errors.
class RouteMissingScreen extends StatelessWidget {
  const RouteMissingScreen({
    super.key,
    required this.message,
    this.icon = Icons.search_off_rounded,
    this.onRetry,
  });

  final String message;
  final IconData icon;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton()),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 56, color: semantic.textMuted),
              const SizedBox(height: AppSpacing.md),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (onRetry != null) ...[
                const SizedBox(height: AppSpacing.md),
                FilledButton.tonalIcon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(context.l10n.retryLabel),
                ),
              ],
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

    final l10n = context.l10n;
    if (asyncTask.hasError) {
      return RouteMissingScreen(
        icon: Icons.cloud_off_rounded,
        message: l10n.routeErrorTaskDetail,
        onRetry: () => ref.invalidate(taskByIdProvider(taskId)),
      );
    }
    if (asyncTask.isLoading) {
      return Scaffold(
        appBar: AppBar(leading: const AppBackButton()),
        body: const FormDetailSkeleton(),
      );
    }
    return RouteMissingScreen(message: l10n.routeMissingTask);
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

    final l10n = context.l10n;
    if (asyncWorkspace.hasError) {
      return RouteMissingScreen(
        icon: Icons.cloud_off_rounded,
        message: l10n.routeErrorWorkspace,
        onRetry: () => ref.invalidate(workspaceByIdProvider(workspaceId)),
      );
    }
    if (asyncWorkspace.isLoading) {
      return Scaffold(
        appBar: AppBar(leading: const AppBackButton()),
        body: const FormDetailSkeleton(),
      );
    }
    return RouteMissingScreen(
      message: l10n.routeMissingWorkspace,
    );
  }
}

/// Resolves a [PendingAssignmentModel] by [assignmentId].
class InvitationRouteLoader extends ConsumerStatefulWidget {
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
  ConsumerState<InvitationRouteLoader> createState() =>
      _InvitationRouteLoaderState();
}

class _InvitationRouteLoaderState extends ConsumerState<InvitationRouteLoader> {
  late Future<PendingAssignmentModel?> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<PendingAssignmentModel?> _load() {
    if (widget.initialAssignment != null) {
      return Future.value(widget.initialAssignment);
    }
    return ref
        .read(workspaceRepositoryProvider)
        .getPendingAssignmentById(widget.assignmentId);
  }

  void _retry() {
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.initialAssignment != null) {
      return widget.builder(widget.initialAssignment!);
    }
    return FutureBuilder<PendingAssignmentModel?>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(leading: const AppBackButton()),
            body: const FormDetailSkeleton(),
          );
        }
        if (snapshot.hasError) {
          return RouteMissingScreen(
            icon: Icons.cloud_off_rounded,
            message: context.l10n.invitationLoadError,
            onRetry: _retry,
          );
        }
        final assignment = snapshot.data;
        if (assignment == null) {
          return RouteMissingScreen(
            message: context.l10n.invitationInvalidError,
          );
        }
        return widget.builder(assignment);
      },
    );
  }
}
