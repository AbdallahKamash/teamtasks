import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/services/hierarchy_service.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/models/workspace_model.dart';

part 'task_detail_view_model.g.dart';

@immutable
class TaskDetailUiState {
  const TaskDetailUiState({this.isBusy = false});

  final bool isBusy;

  TaskDetailUiState copyWith({bool? isBusy}) =>
      TaskDetailUiState(isBusy: isBusy ?? this.isBusy);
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
    final currentMember =
        members.where((m) => m.uid == currentUid).firstOrNull;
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

    state = state.copyWith(isBusy: true);
    try {
      final members = await ref
          .read(workspaceRepositoryProvider)
          .getWorkspaceMembers(workspace.id);
      final currentMember =
          members.where((m) => m.uid == user.uid).firstOrNull;

      final parentRole = HierarchyService.findParentRole(
        currentMember?.roleId,
        workspace.scheme ?? const <String, String>{},
      );
      final reviewer = parentRole == null
          ? null
          : members.where((m) => m.roleId == parentRole).firstOrNull;

      if (parentRole == null || reviewer == null) {
        await ref.read(taskRepositoryProvider).approveTask(task: task);
        Toast.success('تم إنهاء المهمة');
        return true;
      }

      await ref.read(taskRepositoryProvider).submitTaskForReview(
            task: task,
            reviewerId: reviewer.uid,
            reviewerRoleId: parentRole,
          );
      Toast.success('تم إرسال المهمة للمراجعة');
      return true;
    } catch (e) {
      debugPrint('submitForReviewOrComplete error: $e');
      Toast.error('تعذّر تحديث المهمة', message: describeAuthError(e).message);
      return false;
    } finally {
      if (ref.mounted) state = state.copyWith(isBusy: false);
    }
  }

  Future<bool> approveTask(TaskModel task) async {
    if (state.isBusy) return false;
    state = state.copyWith(isBusy: true);
    try {
      await ref.read(taskRepositoryProvider).approveTask(task: task);
      Toast.success('تمت الموافقة على المهمة');
      return true;
    } catch (e) {
      debugPrint('approveTask error: $e');
      Toast.error(
        'تعذّر الموافقة على المهمة',
        message: describeAuthError(e).message,
      );
      return false;
    } finally {
      if (ref.mounted) state = state.copyWith(isBusy: false);
    }
  }

  Future<bool> rejectTask(TaskModel task, String reason) async {
    if (state.isBusy) return false;
    state = state.copyWith(isBusy: true);
    try {
      await ref.read(taskRepositoryProvider).rejectTask(
            task: task,
            reason: reason.trim(),
            returnAssigneeId: task.workerId ?? task.creatorId,
          );
      Toast.info('تم رفض المهمة');
      return true;
    } catch (e) {
      debugPrint('rejectTask error: $e');
      Toast.error('تعذّر رفض المهمة', message: describeAuthError(e).message);
      return false;
    } finally {
      if (ref.mounted) state = state.copyWith(isBusy: false);
    }
  }

  Future<bool> deleteTask(String taskId) async {
    if (state.isBusy) return false;
    state = state.copyWith(isBusy: true);
    try {
      await ref.read(taskRepositoryProvider).deleteTask(taskId);
      Toast.success('تم حذف المهمة');
      return true;
    } catch (e) {
      debugPrint('deleteTask error: $e');
      Toast.error('تعذّر حذف المهمة', message: describeAuthError(e).message);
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
        .read(workspaceRepositoryProvider)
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
    state = state.copyWith(isBusy: true);
    try {
      await ref.read(taskRepositoryProvider).updateTask(task.id, {
        'status': TaskStatus.assigned.value,
        'assigneeId': newAssigneeId,
        'workerId': newAssigneeId,
        'meta': {
          ...?task.meta,
          'rejectionReason': null,
          'reassignedAt': DateTime.now().toIso8601String(),
        },
      });
      Toast.success('تم إعادة إسناد المهمة');
      return true;
    } catch (e) {
      debugPrint('reassignTask error: $e');
      Toast.error(
        'تعذّر إعادة إسناد المهمة',
        message: describeAuthError(e).message,
      );
      return false;
    } finally {
      if (ref.mounted) state = state.copyWith(isBusy: false);
    }
  }
}
