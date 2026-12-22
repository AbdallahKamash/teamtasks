import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/services/task_permissions.dart';

extension TaskAccess on WorkspaceContext {
  /// What the task screens offer the current user for [task].
  ///
  /// The same as [permissionsFor], except that a completed task is read-only:
  /// it can be read, discussed and, by those who may, deleted. The server
  /// allows more, so that an approval can be taken back.
  TaskPermissions accessTo(TaskModel task) {
    final may = permissionsFor(task);
    if (!task.taskStatus.isCompleted) return may;
    return TaskPermissions(
      canDelete: may.canDelete,
      canComment: may.canComment,
    );
  }
}
