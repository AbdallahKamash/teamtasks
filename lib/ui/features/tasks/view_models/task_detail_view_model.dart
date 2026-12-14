import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/services/hierarchy_service.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/tasks/view_models/deferred_approvals.dart';

part 'task_detail_view_model.g.dart';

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

@riverpod
class TaskDetailViewModel extends _$TaskDetailViewModel {
  @override
  TaskDetailUiState build(String taskId) => const TaskDetailUiState();

  /// Whether [currentUid] is the active worker allowed to submit [task].
  static bool canCurrentUserSubmit(TaskModel task, String? currentUid) {
    if (currentUid == null || !task.taskStatus.canWorkerSubmit) return false;
    return task.workerId == currentUid || task.assigneeId == currentUid;
  }

  /// Whether [currentUid] is the assigned reviewer on a pending-review task.
  static bool canCurrentUserReview(TaskModel task, String? currentUid) {
    if (currentUid == null || !task.taskStatus.isPendingReview) return false;
    return task.assigneeId == currentUid;
  }

  /// The member who reviews work submitted by [uid]: the first member holding
  /// the parent role in the workspace scheme. Null when [uid] is at the top
  /// of the hierarchy (or the parent role is empty), in which case submitting
  /// completes the task directly.
  static WorkspaceMemberModel? findReviewer({
    required WorkspaceModel workspace,
    required List<WorkspaceMemberModel> members,
    required String? uid,
  }) {
    final currentMember = members.where((m) => m.uid == uid).firstOrNull;
    final parentRole = HierarchyService.findParentRole(
      currentMember?.roleId,
      workspace.scheme ?? const <String, String>{},
    );
    if (parentRole == null) return null;
    return members.where((m) => m.roleId == parentRole).firstOrNull;
  }

  /// Label for the worker's submit button, stating what will actually happen.
  static String submitLabel(
    AppLocalizations l10n, {
    required TaskModel task,
    required WorkspaceMemberModel? reviewer,
    required bool membersLoaded,
  }) {
    final resubmitting = task.taskStatus == TaskStatus.rejected;
    if (!membersLoaded) {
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

  /// Computes cycle-safe eligible reassign targets under [currentUid]'s authority.
  static List<WorkspaceMemberModel> computeEligibleReassignMembers({
    required WorkspaceModel workspace,
    required List<WorkspaceMemberModel> members,
    required String? currentUid,
  }) {
    if (currentUid == null) return const [];
    final currentMember = members.where((m) => m.uid == currentUid).firstOrNull;
    if (currentMember == null) return const [];

    final descendants = HierarchyService.getDescendantRoles(
      currentMember.roleId,
      allRoleIds: workspace.roles?.keys ?? const <String>[],
      scheme: workspace.scheme ?? const <String, String>{},
    );

    return members
        .where(
          (m) =>
              m.uid == currentUid ||
              (m.roleId != null && descendants.contains(m.roleId)),
        )
        .toList();
  }

  Future<bool> submitForReviewOrComplete(TaskModel task) async {
    if (state.isBusy) return false;
    final workspace = ref.read(selectedWorkspaceProvider);
    final user = ref.read(authStateProvider).value;
    if (workspace == null || user == null) return false;

    final l10n = ref.read(appLocalizationsProvider);
    state = state.copyWith(isBusy: true);
    try {
      final members = await ref
          .read(membershipRepositoryProvider)
          .getWorkspaceMembers(workspace.id);
      final reviewer = findReviewer(
        workspace: workspace,
        members: members,
        uid: user.uid,
      );

      if (reviewer == null) {
        await ref
            .read(taskRepositoryProvider)
            .approveTask(task: task, l10n: l10n);
        Toast.success(l10n.taskCompletedToast);
        return true;
      }

      await ref
          .read(taskRepositoryProvider)
          .submitTaskForReview(
            task: task,
            reviewerId: reviewer.uid,
            reviewerRoleId: reviewer.roleId ?? '',
            l10n: l10n,
          );
      Toast.success(l10n.taskSubmittedToast);
      return true;
    } catch (e) {
      debugPrint('submitForReviewOrComplete error: $e');
      Toast.error(
        l10n.taskUpdateErrorToast,
        message: describeAuthError(e, l10n).message,
      );
      return false;
    } finally {
      if (ref.mounted) state = state.copyWith(isBusy: false);
    }
  }

  /// Approves [task] after a short undo window (see [DeferredApprovals]).
  /// Returns true at once so the screen can close; the toast offers Undo.
  Future<bool> approveTask(TaskModel task) async {
    if (state.isBusy) return false;
    final l10n = ref.read(appLocalizationsProvider);
    // Capture dependencies now: this view model is disposed when the screen
    // closes, but the deferred write runs later.
    final repository = ref.read(taskRepositoryProvider);
    final approvals = ref.read(deferredApprovalsProvider.notifier);

    approvals.schedule(
      task.id,
      commit: () => repository.approveTask(task: task, l10n: l10n),
      onError: (e) {
        debugPrint('approveTask error: $e');
        Toast.error(
          l10n.taskApproveErrorToast,
          message: describeAuthError(e, l10n).message,
        );
      },
    );
    Toast.success(
      l10n.taskApprovedToast,
      duration: kApprovalUndoWindow,
      actionLabel: l10n.undoLabel,
      onAction: () {
        if (approvals.cancel(task.id)) Toast.info(l10n.taskApprovalUndoneToast);
      },
    );
    return true;
  }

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
    final l10n = ref.read(appLocalizationsProvider);
    state = state.copyWith(isBusy: true);
    try {
      await ref
          .read(taskRepositoryProvider)
          .rejectTask(
            task: task,
            reason: reason.trim(),
            returnAssigneeId: task.workerId ?? task.creatorId,
            l10n: l10n,
          );
      Toast.info(l10n.taskRejectedToast);
      return true;
    } catch (e) {
      debugPrint('rejectTask error: $e');
      Toast.error(
        l10n.taskRejectErrorToast,
        message: describeAuthError(e, l10n).message,
      );
      return false;
    } finally {
      if (ref.mounted) state = state.copyWith(isBusy: false);
    }
  }

  Future<bool> deleteTask(String taskId) async {
    if (state.isBusy) return false;
    final l10n = ref.read(appLocalizationsProvider);
    state = state.copyWith(isBusy: true);
    try {
      await ref.read(taskRepositoryProvider).deleteTask(taskId);
      Toast.success(l10n.taskDeletedToast);
      return true;
    } catch (e) {
      debugPrint('deleteTask error: $e');
      Toast.error(
        l10n.taskDeleteErrorToast,
        message: describeAuthError(e, l10n).message,
      );
      return false;
    } finally {
      if (ref.mounted) state = state.copyWith(isBusy: false);
    }
  }

  Future<List<WorkspaceMemberModel>> loadEligibleReassignMembers(
    WorkspaceModel workspace,
  ) async {
    final user = ref.read(authStateProvider).value;
    final members = await ref
        .read(membershipRepositoryProvider)
        .getWorkspaceMembers(workspace.id);
    return computeEligibleReassignMembers(
      workspace: workspace,
      members: members,
      currentUid: user?.uid,
    );
  }

  Future<bool> reassignTask({
    required TaskModel task,
    required String newAssigneeId,
  }) async {
    if (state.isBusy) return false;
    final l10n = ref.read(appLocalizationsProvider);
    state = state.copyWith(isBusy: true);
    try {
      await ref.read(taskRepositoryProvider).updateTask(task.id, {
        'status': TaskStatus.assigned.value,
        'assigneeId': newAssigneeId,
        'workerId': newAssigneeId,
        // Field-level meta updates: never replace the whole map.
        'meta.rejectionReason': null,
        'meta.reassignedAt': DateTime.now().toIso8601String(),
      });
      Toast.success(l10n.taskReassignedToast);
      return true;
    } catch (e) {
      debugPrint('reassignTask error: $e');
      Toast.error(
        l10n.taskReassignErrorToast,
        message: describeAuthError(e, l10n).message,
      );
      return false;
    } finally {
      if (ref.mounted) state = state.copyWith(isBusy: false);
    }
  }
}
