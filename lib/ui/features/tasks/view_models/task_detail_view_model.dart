import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/activity_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/activity_repository.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/task_activity.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/tasks/view_models/approval_undo.dart';
import 'package:teamtasks/ui/features/tasks/view_models/local_task_changes.dart';

part 'task_detail_view_model.g.dart';

/// The user's work has to be reviewed, but nobody holds the role that does it.
class MissingReviewerException implements Exception {
  const MissingReviewerException();

  @override
  String toString() => 'MissingReviewerException';
}

@immutable
class TaskDetailUiState {
  const TaskDetailUiState({this.isBusy = false, this.showReasonError = false});

  final bool isBusy;

  /// True after the reviewer tried to reject without giving a reason.
  final bool showReasonError;

  TaskDetailUiState copyWith({bool? isBusy, bool? showReasonError}) =>
      TaskDetailUiState(
        isBusy: isBusy ?? this.isBusy,
        showReasonError: showReasonError ?? this.showReasonError,
      );
}

/// The actions on one task.
///
/// Each returns whether it succeeded and tells the user about a failure. Only
/// [submit] throws one, which the interface explains itself. Success is left to the interface, which
/// knows whether the result is already in view.
///
/// Members, permissions and reviewers come from the task's own workspace,
/// which need not be the selected one.
@riverpod
class TaskDetailViewModel extends _$TaskDetailViewModel {
  @override
  TaskDetailUiState build(String taskId) => const TaskDetailUiState();

  /// Label for the worker's submit button, stating what will actually happen.
  static String submitLabel(
    AppLocalizations l10n, {
    required TaskModel task,
    required WorkspaceMemberModel? reviewer,
    required bool membersLoaded,
    bool completesDirectly = true,
  }) {
    final resubmitting = task.taskStatus == TaskStatus.rejected;
    if (!membersLoaded || (reviewer == null && !completesDirectly)) {
      return resubmitting
          ? l10n.taskDetailResubmitReview
          : l10n.taskDetailMarkCompleteReview;
    }
    if (reviewer == null) return l10n.taskDetailCompleteTask;
    return resubmitting
        ? l10n.taskDetailResubmitTo(reviewer.displayName)
        : l10n.taskDetailSendTo(reviewer.displayName);
  }

  /// Extracts a non-empty rejection reason from [task.meta], if present.
  static String? rejectionReasonOf(TaskModel task) {
    final raw = task.meta?['rejectionReason'];
    if (raw is! String) return null;
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<TaskActor> _actorFor(TaskModel task) async {
    final context = await readWorkspaceContext(ref, task.workspaceId);
    return context.actor ?? (throw const NotAWorkspaceMember());
  }

  /// Runs [action], telling the user [errorTitle] when it fails. Actions with
  /// [busy] exclude each other and disable the buttons meanwhile.
  Future<bool> _run(
    String Function(AppLocalizations l10n) errorTitle,
    Future<void> Function(AppLocalizations l10n) action, {
    bool busy = true,
  }) async {
    if (busy && state.isBusy) return false;
    final l10n = ref.read(appLocalizationsProvider);
    if (busy) state = state.copyWith(isBusy: true);
    try {
      await ref.read(localTaskChangesProvider).during(() => action(l10n));
      return true;
    } on MissingReviewerException {
      rethrow;
    } on Object catch (e) {
      debugPrint('Task action failed: $e');
      TTSnackbar.showGlobal(
        '${errorTitle(l10n)}. ${describeAuthError(e, l10n).message}',
        tone: TTSnackTone.error,
      );
      return false;
    } finally {
      if (busy && ref.mounted) state = state.copyWith(isBusy: false);
    }
  }

  /// The done list is ordered by creation date, so a change to an old task may
  /// lie outside its live first page.
  void _refreshDone(TaskModel task) {
    if (ref.mounted) ref.invalidate(doneTasksProvider(task.workspaceId));
  }

  /// Hands in the user's work: completes the task when nobody reviews them,
  /// otherwise sends it to [reviewerId], by default the first eligible
  /// reviewer.
  ///
  /// Throws [MissingReviewerException] when a manager role exists but no member
  /// holds it.
  Future<bool> submit(TaskModel task, {String? reviewerId}) =>
      _run((l10n) => l10n.taskUpdateErrorToast, (l10n) async {
        final repository = ref.read(taskRepositoryProvider);
        final context = await readWorkspaceContext(ref, task.workspaceId);
        final actor = context.actor ?? (throw const NotAWorkspaceMember());
        if (context.completesDirectly) {
          await repository.completeTask(task: task, actor: actor, l10n: l10n);
          _refreshDone(task);
          return;
        }
        final reviewers = context.reviewers;
        final reviewer = reviewerId == null
            ? reviewers.firstOrNull
            : reviewers.where((m) => m.uid == reviewerId).firstOrNull;
        if (reviewer == null) throw const MissingReviewerException();
        await repository.submitTaskForReview(
          task: task,
          reviewerId: reviewer.uid,
          reviewerRoleId: reviewer.roleId ?? '',
          actor: actor,
          l10n: l10n,
        );
      });

  /// Approves [task] at once. Offer Undo afterwards, see [undoApprove].
  Future<bool> approveTask(TaskModel task) =>
      _run((l10n) => l10n.taskApproveErrorToast, (l10n) async {
        // Read now: the screen may close, and this be disposed, meanwhile.
        final repository = ref.read(taskRepositoryProvider);
        final undo = ref.read(approvalUndoProvider.notifier);
        final approval = await repository.approveTask(
          task: task,
          actor: await _actorFor(task),
          l10n: l10n,
        );
        undo.remember(task, approval);
        _refreshDone(task);
      });

  /// Takes back an approval the user made in this session, if the task has not
  /// changed since. The server allows it for ten minutes. Tells the user how
  /// it went.
  Future<bool> undoApprove(String taskId) =>
      ref.read(approvalUndoProvider.notifier).undo(taskId);

  /// Clears the "reason required" error once the reviewer edits the field.
  void clearReasonError() {
    if (state.showReasonError) {
      state = state.copyWith(showReasonError: false);
    }
  }

  /// Rejects [task]. A non-empty [reason] is required so the assignee knows
  /// what to change; without one this only flags the field and returns false.
  Future<bool> rejectTask(TaskModel task, String reason) async {
    if (state.isBusy) return false;
    if (reason.trim().isEmpty) {
      state = state.copyWith(showReasonError: true);
      return false;
    }
    return _run((l10n) => l10n.taskRejectErrorToast, (l10n) async {
      final repository = ref.read(taskRepositoryProvider);
      await repository.rejectTask(
        task: task,
        reason: reason.trim(),
        actor: await _actorFor(task),
        l10n: l10n,
      );
    });
  }

  Future<bool> deleteTask(TaskModel task) =>
      _run((l10n) => l10n.taskDeleteErrorToast, (_) async {
        await ref.read(taskRepositoryProvider).deleteTask(task.id);
        _refreshDone(task);
      });

  /// Gives [task] to somebody else as new work, reopening it if needed.
  Future<bool> reassignTask({
    required TaskModel task,
    required String newAssigneeId,
  }) => _run((l10n) => l10n.taskReassignErrorToast, (_) async {
    final repository = ref.read(taskRepositoryProvider);
    await repository.reassignTask(
      task: task,
      newAssigneeId: newAssigneeId,
      actor: await _actorFor(task),
    );
    _refreshDone(task);
  });

  /// Sets or, with null, removes the due date.
  Future<bool> setDueDate(TaskModel task, DateTime? dueAt) => _run(
    (l10n) => l10n.taskUpdateErrorToast,
    (_) async {
      final repository = ref.read(taskRepositoryProvider);
      await repository.setDueDate(task.id, dueAt, actor: await _actorFor(task));
    },
    busy: false,
  );

  /// Replaces the checklist, to add, rename, reorder or remove items. Check
  /// them with [validateChecklist] first, which says what is wrong.
  Future<bool> setChecklist(TaskModel task, List<ChecklistItem> items) => _run(
    (l10n) => l10n.taskUpdateErrorToast,
    (_) => ref.read(taskRepositoryProvider).setChecklist(task.id, items),
    busy: false,
  );

  Future<bool> toggleChecklistItem(TaskModel task, String itemId, bool done) =>
      _run(
        (l10n) => l10n.taskUpdateErrorToast,
        (_) => ref
            .read(taskRepositoryProvider)
            .toggleChecklistItem(task.id, itemId, done),
        busy: false,
      );

  /// [body] must not be blank, or longer than [TaskActivity.maxBodyLength].
  Future<bool> addComment(TaskModel task, String body) =>
      _run((l10n) => l10n.taskUpdateErrorToast, (_) async {
        final repository = ref.read(activityRepositoryProvider);
        await repository.addComment(task, body, actor: await _actorFor(task));
      }, busy: false);

  /// Deletes one of the user's own comments.
  Future<bool> deleteComment(String activityId) => _run(
    (l10n) => l10n.taskUpdateErrorToast,
    (_) =>
        ref.read(activityRepositoryProvider).deleteComment(taskId, activityId),
    busy: false,
  );
}
