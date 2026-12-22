import 'package:teamtasks/domain/models/json_readers.dart';
import 'package:teamtasks/domain/models/task_enums.dart';

class TaskModel {
  final String id;
  final String workspaceId;
  final String title;
  final String description;
  final String type; // normal, suggestion, urgent, very_urgent
  final String? assigneeId;
  final String? workerId;
  final String creatorId;
  final String
  status; // assigned, submitted_for_review, under_review, completed, rejected
  final Map<String, dynamic>? meta; // for comments, reasons, history
  /// When the task was created. Null when the stored value is missing or
  /// unreadable, rather than pretending it was created now.
  final DateTime? createdAt;

  TaskModel({
    required this.id,
    required this.workspaceId,
    required this.title,
    required this.description,
    required this.type,
    required this.assigneeId,
    required this.workerId,
    required this.creatorId,
    required this.status,
    required this.createdAt,
    this.meta,
  });

  TaskPriority get priority => TaskPriority.fromValue(type);
  TaskStatus get taskStatus => TaskStatus.fromValue(status);

  /// Sort comparator: newest first, tasks without a date last.
  static int newestFirst(TaskModel a, TaskModel b) {
    final x = a.createdAt;
    final y = b.createdAt;
    if (x == null && y == null) return 0;
    if (x == null) return 1;
    if (y == null) return -1;
    return y.compareTo(x);
  }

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
    );
  }

  Map<String, dynamic> toJson() {
    return {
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
    };
  }

  TaskModel copyWith({
    String? id,
    String? workspaceId,
    String? title,
    String? description,
    String? type,
    String? assigneeId,
    String? workerId,
    String? creatorId,
    String? status,
    Map<String, dynamic>? meta,
    DateTime? createdAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      workspaceId: workspaceId ?? this.workspaceId,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      assigneeId: assigneeId ?? this.assigneeId,
      workerId: workerId ?? this.workerId,
      creatorId: creatorId ?? this.creatorId,
      status: status ?? this.status,
      meta: meta ?? this.meta,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
