import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/json_readers.dart';
import 'package:teamtasks/domain/models/task_enums.dart';

part 'task_model.freezed.dart';

@freezed
abstract class TaskModel with _$TaskModel {
  factory TaskModel({
    required String id,
    required String workspaceId,
    required String title,
    required String description,

    /// Wire value of a [TaskPriority].
    required String type,

    /// Who has to act next: the worker, or the reviewer during review.
    required String? assigneeId,

    /// Who does the work. Unlike [assigneeId] it survives a review.
    required String? workerId,
    required String creatorId,

    /// Wire value of a [TaskStatus].
    required String status,

    /// When the task was created. Null when the stored value is missing or
    /// unreadable, rather than pretending it was created now.
    required DateTime? createdAt,

    /// Review history: rejection reason, submission and completion times.
    Map<String, dynamic>? meta,

    /// When the work is due. Null for tasks without a due date.
    DateTime? dueAt,
    @Default(<ChecklistItem>[]) List<ChecklistItem> checklist,

    /// Last write. Null for tasks saved by app versions that did not track it.
    DateTime? updatedAt,
  }) = _TaskModel;

  TaskModel._();

  /// Reads a task from the local cache or a Firestore document whose
  /// timestamps are already dates. Tolerant: missing or wrongly typed fields
  /// fall back to defaults.
  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: readString(json['id']),
      workspaceId: readString(json['workspaceId']),
      title: readString(json['title']),
      description: readString(json['description']),
      type: readString(json['type'], fallback: TaskPriority.normal.value),
      assigneeId: readStringOrNull(json['assigneeId']),
      workerId: readStringOrNull(json['workerId']),
      creatorId: readString(json['creatorId']),
      status: readString(json['status'], fallback: TaskStatus.assigned.value),
      createdAt: readDateOrNull(json['createdAt']),
      meta: readMapOrNull(json['meta']),
      dueAt: readDateOrNull(json['dueAt']),
      checklist: ChecklistItem.listFromJson(json['checklist']),
      updatedAt: readDateOrNull(json['updatedAt']),
    );
  }

  TaskPriority get priority => TaskPriority.fromValue(type);
  TaskStatus get taskStatus => TaskStatus.fromValue(status);

  int get checklistTotal => checklist.length;
  int get checklistDone => checklist.where((item) => item.done).length;

  /// Whether the task was due before [now] and is still not completed.
  bool isOverdue(DateTime now) =>
      (dueAt?.isBefore(now) ?? false) && !taskStatus.isCompleted;

  /// Sort comparator: newest first, tasks without a date last.
  static int newestFirst(TaskModel a, TaskModel b) {
    final x = a.createdAt;
    final y = b.createdAt;
    if (x == null && y == null) return 0;
    if (x == null) return 1;
    if (y == null) return -1;
    return y.compareTo(x);
  }

  /// The local cache format, with dates as ISO strings. Firestore documents
  /// are written by `taskToFirestore` in the data layer.
  Map<String, dynamic> toJson() => {
    'id': id,
    'workspaceId': workspaceId,
    'title': title,
    'description': description,
    'type': type,
    'assigneeId': assigneeId,
    'workerId': workerId,
    'creatorId': creatorId,
    'status': status,
    'createdAt': createdAt?.toIso8601String(),
    'meta': meta,
    // In UTC, so a cached due date survives a change of time zone.
    'dueAt': dueAt?.toUtc().toIso8601String(),
    'checklist': [for (final item in checklist) item.toJson()],
    'updatedAt': updatedAt?.toUtc().toIso8601String(),
  };
}
