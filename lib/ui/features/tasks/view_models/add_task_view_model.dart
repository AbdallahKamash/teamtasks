import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_form_rules.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_form_saver.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_form_seed.dart';

part 'add_task_view_model.g.dart';

@immutable
class AddTaskUiState {
  const AddTaskUiState({
    this.original,
    this.latest,
    this.workspaceId,
    this.initialTitle = '',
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
        latest: task,
        workspaceId: task.workspaceId,
        initialTitle: task.title,
        type: task.priority,
        assigneeId: task.assigneeId,
        dueAt: task.dueAt,
        checklist: task.checklist,
      );

  /// A new task that was started in the quick-add sheet.
  AddTaskUiState.seeded(TaskFormSeed seed)
    : this(
        workspaceId: seed.workspaceId,
        initialTitle: seed.title,
        type: seed.priority,
        assigneeId: seed.assigneeId,
        assigneeChanged: seed.assigneeId != null,
        dueAt: seed.dueAt,
        dirty: true,
      );

  /// The task being edited, as it was when the form opened. Null for a new
  /// task, and while [isLoading].
  final TaskModel? original;

  /// The task being edited, as it is now.
  final TaskModel? latest;

  /// Where a new task goes; the selected workspace when null.
  final String? workspaceId;

  /// What the title field starts with.
  final String initialTitle;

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

  /// Whether the task changed after the form opened.
  bool get changedElsewhere => switch ((original, latest)) {
    (final original?, final latest?) => taskDiffers(original, latest),
    _ => false,
  };

  /// Whether leaving would lose anything, given what the text fields hold.
  bool hasChanges({required String title, required String description}) {
    final original = this.original;
    if (original == null) {
      return title.trim().isNotEmpty ||
          description.trim().isNotEmpty ||
          type != TaskPriority.normal ||
          assigneeChanged ||
          dueAt != null ||
          checklist.isNotEmpty;
    }
    return title.trim() != original.title.trim() ||
        description.trim() != original.description.trim() ||
        type != original.priority ||
        assigneeChanged ||
        dueAt != original.dueAt ||
        !listEquals(checklist, original.checklist);
  }

  AddTaskUiState copyWith({
    TaskModel? latest,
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
      latest: latest ?? this.latest,
      workspaceId: workspaceId,
      initialTitle: initialTitle,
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
    if (taskId == null) {
      final seed = ref.read(taskFormSeedProvider).take();
      return seed == null
          ? const AddTaskUiState()
          : AddTaskUiState.seeded(seed);
    }
    final provider = taskProvider(taskId);
    ref.listen(provider, (_, next) {
      final task = next.value;
      if (task == null) return;
      state = state.original == null
          ? AddTaskUiState.edit(task)
          : state.copyWith(latest: task);
    });
    final task = ref.read(provider).value;
    return task == null
        ? const AddTaskUiState(isLoading: true)
        : AddTaskUiState.edit(task);
  }

  /// Starts over from the task as it is now. Only for a form in which nothing
  /// was changed.
  void adoptLatest() {
    final latest = state.latest;
    if (latest != null && !state.isSubmitting) {
      state = AddTaskUiState.edit(latest);
    }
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
  ) => taskAssigneesFor(context, task);

  /// Saves the form and returns the id of the task, or null when it cannot be
  /// saved now: it is still loading, or being saved already. A new task goes to
  /// its workspace, or else the selected one; an edit writes only what the user
  /// changed.
  ///
  /// [defaultAssigneeId] gets a new task for which nobody was picked. Says
  /// nothing to the user. Throws a [MissingAssigneeException], an
  /// [InvalidChecklistException], or whatever the write failed with.
  Future<String?> save({
    required String title,
    required String description,
    String? defaultAssigneeId,
  }) async {
    if (state.isSubmitting || state.isLoading) return null;
    final form = state;
    final original = form.original;
    final saver = ref.read(taskFormSaverProvider);

    if (original != null) {
      return _whileSubmitting(() async {
        await saver.edit(
          original: original,
          latest: form.latest ?? original,
          title: title,
          description: description,
          priority: form.type,
          assigneeChanged: form.assigneeChanged,
          assigneeId: form.assigneeId,
          dueAt: form.dueAt,
          checklist: form.checklist,
        );
        return original.id;
      });
    }
    final workspaceId =
        form.workspaceId ?? ref.read(selectedWorkspaceProvider)?.id;
    if (workspaceId == null) return null;
    return _whileSubmitting(
      () => saver.create(
        workspaceId: workspaceId,
        title: title,
        description: description,
        priority: form.type,
        assigneeId: form.assigneeId ?? defaultAssigneeId,
        dueAt: form.dueAt,
        checklist: form.checklist,
      ),
    );
  }

  Future<String> _whileSubmitting(Future<String> Function() write) async {
    state = state.copyWith(isSubmitting: true);
    try {
      final id = await write();
      if (ref.mounted) state = state.copyWith(dirty: false);
      return id;
    } finally {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
    }
  }

  /// [save] for the legacy screen: tells the user about the outcome and returns
  /// whether it succeeded.
  ///
  /// Throws an [InvalidChecklistException] when the checklist breaks a limit.
  Future<bool> submit({
    required String title,
    required String description,
  }) async {
    final l10n = ref.read(appLocalizationsProvider);
    final isEdit = state.original != null;
    try {
      final id = await save(title: title, description: description);
      if (id == null) return false;
      Toast.success(isEdit ? l10n.taskUpdatedToast : l10n.taskCreatedToast);
      return true;
    } on InvalidChecklistException {
      rethrow;
    } on MissingAssigneeException {
      Toast.warning(
        l10n.authRequiredFieldTitle,
        message: l10n.taskMissingAssigneeMessage,
      );
      return false;
    } on Object catch (e) {
      debugPrint('Saving a task failed: $e');
      Toast.error(
        isEdit ? l10n.taskUpdateErrorToast : l10n.taskCreateErrorToast,
        message: describeAuthError(e, l10n).message,
      );
      return false;
    }
  }
}
