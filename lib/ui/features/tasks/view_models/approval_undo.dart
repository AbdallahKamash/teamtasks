import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/tasks/view_models/local_task_changes.dart';

part 'approval_undo.g.dart';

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
      final repository = ref.read(taskRepositoryProvider);
      final undone = await ref
          .read(localTaskChangesProvider)
          .during(() => repository.undoApproval(entry.approval));
      if (undone) {
        TTSnackbar.showGlobal(l10n.taskApprovalUndoneToast);
        ref.invalidate(doneTasksProvider(entry.workspaceId));
      } else {
        _refused(l10n);
      }
      return undone;
    } on Object catch (e) {
      debugPrint('undoApproval error: $e');
      if (e is FirebaseException && e.code == 'permission-denied') {
        // The server's ten minutes are over.
        _refused(l10n);
        return false;
      }
      // Still undoable, for example once the connection is back.
      state = {...state, taskId: entry};
      TTSnackbar.showGlobal(
        '${l10n.taskUpdateErrorToast}. ${describeAuthError(e, l10n).message}',
        tone: TTSnackTone.error,
      );
      return false;
    }
  }

  void _refused(AppLocalizations l10n) =>
      TTSnackbar.showGlobal(l10n.tdtUndoExpired, tone: TTSnackTone.error);
}
