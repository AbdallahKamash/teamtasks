import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_activity.freezed.dart';

/// What happened to a task, as stored in `tasks/{id}/activity`.
enum TaskActivityType {
  comment('comment'),
  created('created'),
  submitted('submitted'),
  approved('approved'),
  rejected('rejected'),
  reassigned('reassigned'),
  edited('edited'),

  /// A type written by a newer app version. Read-only: the interface skips
  /// these entries, and they cannot be stored.
  unknown('unknown');

  const TaskActivityType(this.value);

  final String value;

  static TaskActivityType fromWire(String raw) {
    for (final type in values) {
      if (type.value == raw) return type;
    }
    return TaskActivityType.unknown;
  }
}

/// A comment on a task, or a record of a change to it.
@freezed
abstract class TaskActivity with _$TaskActivity {
  const factory TaskActivity({
    required String id,
    required String taskId,
    required String workspaceId,
    required String authorId,
    required String authorName,
    required TaskActivityType type,

    /// Comment text or rejection reason; empty for other entries.
    required String body,
    required DateTime createdAt,
  }) = _TaskActivity;

  /// The longest [body], in characters. The security rules enforce it too.
  static const int maxBodyLength = 2000;
}
