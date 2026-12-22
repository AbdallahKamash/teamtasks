import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

part 'approval_undo.g.dart';

/// How long the toast after approving offers Undo.
const kApprovalUndoWindow = Duration(seconds: 5);

/// The approvals made in this session, by task id, so they can be undone.
///
/// Kept alive because the task screen, and with it its view model, usually
/// closes right after approving.
@Riverpod(keepAlive: true)
class ApprovalUndo extends _$ApprovalUndo {
  @override
  Map<String, ({TaskApproval approval, String workspaceId})> build() =>
      const {};

  void remember(TaskModel task, TaskApproval approval) {
    state = {
      ...state,
      task.id: (approval: approval, workspaceId: task.workspaceId),
    };
  }

  /// Returns the task to the review queue. False when there is nothing to
  /// undo, the task has moved on, or the write failed; the user is told.
  Future<bool> undo(String taskId) async {
    final entry = state[taskId];
    if (entry == null) return false;
    // Removed first, so a second tap does nothing.
    state = {...state}..remove(taskId);
    final l10n = ref.read(appLocalizationsProvider);
    try {
      final undone = await ref
          .read(taskRepositoryProvider)
          .undoApproval(entry.approval);
      if (undone) {
        Toast.info(l10n.taskApprovalUndoneToast);
        ref.invalidate(doneTasksProvider(entry.workspaceId));
      } else {
        Toast.error(l10n.taskUpdateErrorToast);
      }
      return undone;
    } on Object catch (e) {
      debugPrint('undoApproval error: $e');
      // Still undoable, for example once the connection is back.
      state = {...state, taskId: entry};
      Toast.error(
        l10n.taskUpdateErrorToast,
        message: describeAuthError(e, l10n).message,
      );
      return false;
    }
  }
}
