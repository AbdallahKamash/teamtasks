import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/task_draft.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

part 'add_task_view_model.g.dart';

@immutable
class AddTaskUiState {
  const AddTaskUiState({
    this.original,
    this.isLoading = false,
    this.type = TaskPriority.normal,
    this.assigneeId,
    this.assigneeChanged = false,
    this.dueAt,
    this.checklist = const [],
    this.isSubmitting = false,
    this.dirty = false,
  });

  AddTaskUiState.edit(TaskModel task)
    : this(
        original: task,
        type: task.priority,
        assigneeId: task.assigneeId,
        dueAt: task.dueAt,
        checklist: task.checklist,
      );

  /// The task being edited, as it was when the form opened. Null for a new
  /// task, and while [isLoading].
  final TaskModel? original;

  /// True until the task to edit has loaded.
  final bool isLoading;
  final TaskPriority type;
  final String? assigneeId;

  /// Whether the user picked an assignee, as opposed to the one the task had.
  final bool assigneeChanged;
  final DateTime? dueAt;
  final List<ChecklistItem> checklist;
  final bool isSubmitting;
  final bool dirty;

  AddTaskUiState copyWith({
    TaskPriority? type,
    String? assigneeId,
    bool? assigneeChanged,
    DateTime? dueAt,
    bool clearDueAt = false,
    List<ChecklistItem>? checklist,
    bool? isSubmitting,
    bool? dirty,
  }) {
    return AddTaskUiState(
      original: original,
      isLoading: isLoading,
      type: type ?? this.type,
      assigneeId: assigneeId ?? this.assigneeId,
      assigneeChanged: assigneeChanged ?? this.assigneeChanged,
      dueAt: clearDueAt ? null : (dueAt ?? this.dueAt),
      checklist: checklist ?? this.checklist,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      dirty: dirty ?? this.dirty,
    );
  }
}

/// The form for a new task, or with a [taskId] for editing that task.
///
/// Keyed by id, and loaded from the task once, so somebody else's change to
/// the task does not reset what the user is typing.
@riverpod
class AddTaskViewModel extends _$AddTaskViewModel {
  @override
  AddTaskUiState build(String? taskId) {
    if (taskId == null) return const AddTaskUiState();
    final provider = taskProvider(taskId);
    ref.listen(provider, (_, next) {
      final task = next.value;
      if (task != null && state.original == null) {
        state = AddTaskUiState.edit(task);
      }
    });
    final task = ref.read(provider).value;
    return task == null
        ? const AddTaskUiState(isLoading: true)
        : AddTaskUiState.edit(task);
  }

  void setType(TaskPriority? priority) {
    if (priority == null || priority == state.type) return;
    state = state.copyWith(type: priority, dirty: true);
  }

  void setAssignee(String? uid) {
    if (uid == null || uid == state.assigneeId) return;
    state = state.copyWith(
      assigneeId: uid,
      // Going back to the original assignee is not a change.
      assigneeChanged: uid != state.original?.assigneeId,
      dirty: true,
    );
  }

  /// Null removes the due date.
  void setDueAt(DateTime? dueAt) {
    if (dueAt == state.dueAt) return;
    state = state.copyWith(
      dueAt: dueAt,
      clearDueAt: dueAt == null,
      dirty: true,
    );
  }

  void setChecklist(List<ChecklistItem> items) {
    if (listEquals(items, state.checklist)) return;
    state = state.copyWith(checklist: items, dirty: true);
  }

  void markDirty() {
    if (!state.dirty) state = state.copyWith(dirty: true);
  }

  /// Whom the task being edited, or a new one, may be given to. While a task
  /// is in review its worker is left out: they cannot review their own work.
  static List<WorkspaceMemberModel> assigneesFor(
    WorkspaceContext context,
    TaskModel? task,
  ) => [
    for (final member in context.assignees)
      if (task == null ||
          !task.taskStatus.isPendingReview ||
          member.uid != task.workerId)
        member,
  ];

  /// Saves the form. A new task goes to the selected workspace; an edit writes
  /// only what the user changed. Tells the user about the outcome and returns
  /// whether it succeeded.
  ///
  /// Throws an [InvalidChecklistException] when the checklist breaks a limit.
  Future<bool> submit({
    required String title,
    required String description,
  }) async {
    if (state.isSubmitting || state.isLoading) return false;
    final original = state.original;
    final workspaceId =
        original?.workspaceId ?? ref.read(selectedWorkspaceProvider)?.id;
    if (workspaceId == null) return false;

    final problem = validateChecklist(state.checklist);
    if (problem != null) throw InvalidChecklistException(problem);

    final l10n = ref.read(appLocalizationsProvider);
    final repository = ref.read(taskRepositoryProvider);
    state = state.copyWith(isSubmitting: true);
    try {
      final context = await readWorkspaceContext(ref, workspaceId);
      final actor = context.actor ?? (throw const NotAWorkspaceMember());
      if (!ref.mounted) return false;
      final form = state;

      // An edit may keep an assignee who is not on the list, such as a
      // reviewer or somebody who has left.
      final picksAssignee = original == null || form.assigneeChanged;
      if (picksAssignee &&
          !assigneesFor(
            context,
            original,
          ).any((member) => member.uid == form.assigneeId)) {
        Toast.warning(
          l10n.authRequiredFieldTitle,
          message: l10n.taskMissingAssigneeMessage,
        );
        return false;
      }

      if (original == null) {
        await repository.createTask(
          TaskDraft(
            workspaceId: workspaceId,
            title: title,
            description: description,
            priority: form.type,
            assigneeId: form.assigneeId,
            workerId: form.assigneeId,
            creatorId: actor.uid,
            dueAt: form.dueAt,
            checklist: form.checklist,
          ),
          actor: actor,
          l10n: l10n,
        );
      } else {
        await repository.editTask(
          original.id,
          TaskDraft.edit(
            original: original,
            title: title,
            description: description,
            priority: form.type,
            dueAt: form.dueAt,
            checklist: form.checklist,
            assigneeChanged: form.assigneeChanged,
            assigneeId: form.assigneeId,
          ),
          actor: actor,
        );
      }
      if (ref.mounted) state = state.copyWith(dirty: false);
      Toast.success(
        original != null ? l10n.taskUpdatedToast : l10n.taskCreatedToast,
      );
      return true;
    } on Object catch (e) {
      debugPrint('Saving a task failed: $e');
      Toast.error(
        original != null
            ? l10n.taskUpdateErrorToast
            : l10n.taskCreateErrorToast,
        message: describeAuthError(e, l10n).message,
      );
      return false;
    } finally {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
    }
  }
}
