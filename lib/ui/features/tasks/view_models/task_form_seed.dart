import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:teamtasks/domain/models/task_enums.dart';

/// What was already filled in before the full form opened.
@immutable
class TaskFormSeed {
  const TaskFormSeed({
    required this.workspaceId,
    this.title = '',
    this.priority = TaskPriority.normal,
    this.assigneeId,
    this.dueAt,
  });

  /// Where the new task goes.
  final String workspaceId;
  final String title;
  final TaskPriority priority;

  /// Null when the user has not picked anybody.
  final String? assigneeId;
  final DateTime? dueAt;
}

/// Hands a [TaskFormSeed] from the quick-add sheet to the full form, once.
///
/// It lives outside both, because the sheet is gone before the form is built.
class TaskFormSeedBox {
  TaskFormSeed? _seed;

  void put(TaskFormSeed seed) => _seed = seed;

  /// The waiting seed, which is then forgotten.
  TaskFormSeed? take() {
    final seed = _seed;
    _seed = null;
    return seed;
  }
}

final taskFormSeedProvider = Provider<TaskFormSeedBox>(
  (ref) => TaskFormSeedBox(),
);
