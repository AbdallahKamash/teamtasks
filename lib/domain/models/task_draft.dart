import 'package:teamtasks/domain/models/task_enums.dart';

/// The fields a user sets when creating or editing a task, typed, so the
/// repository never receives a loose map with a misspelt key.
class TaskDraft {
  const TaskDraft({
    required this.workspaceId,
    required this.title,
    required this.description,
    required this.priority,
    required this.assigneeId,
    required this.workerId,
    required this.creatorId,
    this.status = TaskStatus.assigned,
  });

  final String workspaceId;
  final String title;
  final String description;
  final TaskPriority priority;
  final String? assigneeId;

  /// Who does the work. Defaults to [assigneeId] when null.
  final String? workerId;
  final String creatorId;

  /// New tasks start as assigned; edits keep the task's current status.
  final TaskStatus status;

  /// The stored fields, trimmed, with enum wire values.
  Map<String, dynamic> toFirestore() => {
    'workspaceId': workspaceId,
    'title': title.trim(),
    'description': description.trim(),
    'type': priority.value,
    'assigneeId': assigneeId,
    'workerId': workerId ?? assigneeId,
    'creatorId': creatorId,
    'status': status.value,
  };
}
