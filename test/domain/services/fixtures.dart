import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';

/// A Wednesday afternoon, local time. Every test passes its clock explicitly.
final now = DateTime(2026, 6, 10, 15);

TaskModel task(
  String id, {
  String? title,
  String description = '',
  TaskPriority priority = TaskPriority.normal,
  TaskStatus status = TaskStatus.assigned,
  String? assigneeId = 'me',
  String? workerId = 'me',
  String creatorId = 'creator',
  DateTime? dueAt,
  DateTime? createdAt,
}) => TaskModel(
  id: id,
  workspaceId: 'w1',
  title: title ?? id,
  description: description,
  type: priority.value,
  assigneeId: assigneeId,
  workerId: workerId,
  creatorId: creatorId,
  status: status.value,
  createdAt: createdAt,
  dueAt: dueAt,
);

List<String> ids(Iterable<TaskModel> tasks) => [for (final t in tasks) t.id];
