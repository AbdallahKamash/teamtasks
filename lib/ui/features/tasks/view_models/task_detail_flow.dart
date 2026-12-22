import 'package:flutter/foundation.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_activity.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/services/task_permissions.dart';

/// The stops of a task's way through the team, in order.
enum FlowStop { assigned, submitted, review, done }

/// Who does a task, who reviews it, and how far it has come.
///
/// A task stores one `assigneeId`, which is the worker before submission and
/// the reviewer afterwards. This tells the two apart. It describes the task's
/// worker, not the person looking at the screen.
@immutable
class TaskFlow {
  const TaskFlow._({
    required this.status,
    required this.workerId,
    required this.reviewerId,
    required this.reviewerRole,
    required this.reviewVacant,
    required this.isReviewed,
    required this.rejectedBy,
  });

  /// [activity] only serves to find who rejected the task, which the task
  /// itself does not say.
  factory TaskFlow.of(
    TaskModel task,
    WorkspaceContext context, {
    List<TaskActivity> activity = const [],
  }) {
    final status = task.taskStatus;
    final assignee = _idOrNull(task.assigneeId);
    final storedWorker = _idOrNull(task.workerId);

    if (status.isPendingReview) {
      return TaskFlow._(
        status: status,
        // Older app versions cleared it on submission. The assignee is the
        // reviewer by now, so the worker is unknown.
        workerId: storedWorker,
        reviewerId: assignee,
        reviewerRole: null,
        reviewVacant: false,
        isReviewed: true,
        rejectedBy: null,
      );
    }

    if (status.isCompleted) {
      // Told from the task's history: the roles may have changed since.
      final meta = task.meta ?? const <String, dynamic>{};
      final approver = _idOrNull(meta['approvedBy']);
      final reviewed =
          approver != null ||
          (storedWorker == null
              ? meta['lastSubmittedAt'] != null
              : assignee != null && assignee != storedWorker);
      return TaskFlow._(
        status: status,
        workerId: storedWorker ?? (reviewed ? null : assignee),
        reviewerId: reviewed ? approver ?? assignee : null,
        reviewerRole: null,
        reviewVacant: false,
        isReviewed: reviewed,
        rejectedBy: null,
      );
    }

    final worker = assignee ?? storedWorker;
    final rejected = status == TaskStatus.rejected;
    final rejectedBy = rejected
        ? activity
              .where((entry) => entry.type == TaskActivityType.rejected)
              .lastOrNull
              ?.authorId
        : null;
    final workspace = context.workspace;
    final members = context.members;
    final role = worker == null
        ? null
        : reviewerRoleFor(
            workspace: workspace,
            members: members,
            workerId: worker,
          );
    final candidates = worker == null
        ? const <Never>[]
        : eligibleReviewers(
            workspace: workspace,
            members: members,
            workerId: worker,
          );
    return TaskFlow._(
      status: status,
      workerId: worker,
      reviewerId:
          rejectedBy ?? (candidates.length == 1 ? candidates.single.uid : null),
      reviewerRole: role == null ? null : workspace.roles?[role],
      reviewVacant: role != null && candidates.isEmpty,
      isReviewed:
          rejected ||
          worker == null ||
          !submitCompletesDirectly(
            workspace: workspace,
            members: members,
            workerId: worker,
          ),
      rejectedBy: rejectedBy,
    );
  }

  final TaskStatus status;

  /// Who does the work. Null when nobody does, or when it is not known.
  final String? workerId;

  /// Who reviews, or reviewed, the work. Null when that is not decided yet;
  /// then [reviewerRole] says which role will.
  final String? reviewerId;

  /// The name of the role that reviews the worker, before submission.
  final String? reviewerRole;

  /// Whether nobody holds the reviewing role.
  final bool reviewVacant;

  /// Whether a review is part of this task's way.
  final bool isReviewed;

  /// Who sent the work back, while the task is rejected.
  final String? rejectedBy;

  List<FlowStop> get stops =>
      isReviewed ? FlowStop.values : const [FlowStop.assigned, FlowStop.done];

  FlowStop get current => switch (status) {
    TaskStatus.assigned => FlowStop.assigned,
    TaskStatus.submittedForReview => FlowStop.submitted,
    TaskStatus.underReview || TaskStatus.rejected => FlowStop.review,
    TaskStatus.completed => FlowStop.done,
  };

  int get currentIndex => stops.indexOf(current);
}

String? _idOrNull(Object? raw) =>
    raw is String && raw.trim().isNotEmpty ? raw : null;

/// The ids of `approved` entries that record finished work which nobody
/// reviewed: the history writes both the same way.
///
/// Such an entry is by the author of the work, so no submission precedes it
/// since the work last started.
Set<String> selfCompletions(List<TaskActivity> activity) {
  final found = <String>{};
  // Unknown at the start: the oldest entries may not be loaded.
  bool? submitted;
  for (final entry in activity) {
    switch (entry.type) {
      case TaskActivityType.created ||
          TaskActivityType.reassigned ||
          TaskActivityType.rejected:
        submitted = false;
      case TaskActivityType.submitted:
        submitted = true;
      case TaskActivityType.approved:
        if (submitted == false) found.add(entry.id);
      case TaskActivityType.comment ||
          TaskActivityType.edited ||
          TaskActivityType.unknown:
        break;
    }
  }
  return found;
}
