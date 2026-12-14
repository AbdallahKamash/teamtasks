import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_draft.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/services/hierarchy_service.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

part 'add_task_view_model.g.dart';

@immutable
class AddTaskUiState {
  const AddTaskUiState({
    this.type = TaskPriority.normal,
    this.assigneeId,
    this.isSubmitting = false,
    this.dirty = false,
  });

  final TaskPriority type;
  final String? assigneeId;
  final bool isSubmitting;
  final bool dirty;

  AddTaskUiState copyWith({
    TaskPriority? type,
    String? assigneeId,
    bool clearAssignee = false,
    bool? isSubmitting,
    bool? dirty,
  }) {
    return AddTaskUiState(
      type: type ?? this.type,
      assigneeId: clearAssignee ? null : (assigneeId ?? this.assigneeId),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      dirty: dirty ?? this.dirty,
    );
  }
}

@riverpod
class AddTaskViewModel extends _$AddTaskViewModel {
  @override
  AddTaskUiState build(TaskModel? initialTask) {
    if (initialTask != null) {
      return AddTaskUiState(
        type: initialTask.priority,
        assigneeId: initialTask.assigneeId,
      );
    }
    return const AddTaskUiState();
  }

  void setType(TaskPriority? priority) {
    if (priority == null || priority == state.type) return;
    state = state.copyWith(type: priority, dirty: true);
  }

  void setAssignee(String? uid) {
    if (uid == state.assigneeId) return;
    state = state.copyWith(assigneeId: uid, dirty: true);
  }

  void markDirty() {
    if (!state.dirty) state = state.copyWith(dirty: true);
  }

  /// Returns subordinate members under [currentUid]'s role plus self-assignment
  /// fallback so users with `tasks.add` can always assign tasks cleanly.
  static List<WorkspaceMemberModel> computeEligibleAssignees({
    required WorkspaceModel workspace,
    required List<WorkspaceMemberModel> members,
    required String? currentUid,
  }) {
    if (currentUid == null) return const [];
    final currentMember = members.where((m) => m.uid == currentUid).firstOrNull;
    final currentRoleId = currentMember?.roleId;
    final scheme = workspace.scheme ?? const <String, String>{};
    final allRoleIds = workspace.roles?.keys ?? const <String>[];

    final descendants = HierarchyService.getDescendantRoles(
      currentRoleId,
      allRoleIds: allRoleIds,
      scheme: scheme,
    );

    final eligible = members
        .where(
          (m) =>
              m.uid == currentUid ||
              (m.roleId != null && descendants.contains(m.roleId)),
        )
        .toList();

    return eligible;
  }

  Future<bool> submit({
    required String title,
    required String description,
    required List<WorkspaceMemberModel> eligibleAssignees,
  }) async {
    if (state.isSubmitting) return false;

    final workspace = ref.read(selectedWorkspaceProvider);
    final currentUser = ref.read(authStateProvider).value;
    if (workspace == null || currentUser == null) return false;

    final l10n = ref.read(appLocalizationsProvider);
    final validAssigneeId =
        eligibleAssignees.any((m) => m.uid == state.assigneeId)
        ? state.assigneeId
        : null;

    if (eligibleAssignees.isNotEmpty && validAssigneeId == null) {
      Toast.warning(
        l10n.authRequiredFieldTitle,
        message: l10n.taskMissingAssigneeMessage,
      );
      return false;
    }

    state = state.copyWith(isSubmitting: true);

    final existing = initialTask;
    final nextWorkerId = existing == null
        ? validAssigneeId
        : (existing.assigneeId != validAssigneeId
              ? validAssigneeId
              : (existing.workerId ?? validAssigneeId));

    final draft = TaskDraft(
      workspaceId: workspace.id,
      title: title,
      description: description,
      priority: state.type,
      assigneeId: validAssigneeId,
      workerId: nextWorkerId,
      creatorId: existing?.creatorId ?? currentUser.uid,
      status: existing?.taskStatus ?? TaskStatus.assigned,
    );

    try {
      final repo = ref.read(taskRepositoryProvider);
      if (existing != null) {
        await repo.editTask(existing.id, draft);
      } else {
        await repo.createTask(draft, l10n: l10n);
      }
      if (ref.mounted) {
        state = state.copyWith(isSubmitting: false, dirty: false);
      }
      Toast.success(
        existing != null ? l10n.taskUpdatedToast : l10n.taskCreatedToast,
      );
      return true;
    } catch (e) {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
      Toast.error(
        existing != null
            ? l10n.taskUpdateErrorToast
            : l10n.taskCreateErrorToast,
        message: describeAuthError(e, l10n).message,
      );
      return false;
    }
  }
}
