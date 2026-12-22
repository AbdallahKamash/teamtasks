import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/task_draft.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/tasks/view_models/local_task_changes.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_form_rules.dart';

/// Nobody was picked for a task, or somebody it can no longer be given to.
class MissingAssigneeException implements Exception {
  const MissingAssigneeException();

  @override
  String toString() => 'MissingAssigneeException';
}

/// More steps than a task may have, or one that is not valid.
class InvalidStepsException implements Exception {
  const InvalidStepsException(this.problem);

  final ChecklistProblem problem;

  @override
  String toString() => 'InvalidStepsException(${problem.name})';
}

/// Writes what the quick-add sheet and the task form collect.
///
/// It is not tied to either: a save goes on when its screen closes.
class TaskFormSaver {
  const TaskFormSaver(this._ref);

  final Ref _ref;

  Future<T> _own<T>(Future<T> Function() write) =>
      _ref.read(localTaskChangesProvider).during(write);

  static void _check(List<ChecklistItem> checklist) {
    final problem = validateChecklist(checklist);
    if (problem != null) throw InvalidStepsException(problem);
  }

  /// Creates a task and returns its id.
  Future<String> create({
    required String workspaceId,
    required String title,
    required String? assigneeId,
    String description = '',
    TaskPriority priority = TaskPriority.normal,
    DateTime? dueAt,
    List<ChecklistItem> checklist = const [],
  }) async {
    _check(checklist);
    final repository = _ref.read(taskRepositoryProvider);
    final l10n = _ref.read(appLocalizationsProvider);
    final context = await readWorkspaceContext(_ref, workspaceId);
    final actor = context.actor ?? (throw const NotAWorkspaceMember());
    if (!taskAssigneesFor(context, null).any((m) => m.uid == assigneeId)) {
      throw const MissingAssigneeException();
    }
    return _own(
      () => repository.createTask(
        TaskDraft(
          workspaceId: workspaceId,
          title: title,
          description: description,
          priority: priority,
          assigneeId: assigneeId,
          workerId: assigneeId,
          creatorId: actor.uid,
          dueAt: dueAt,
          checklist: checklist,
        ),
        actor: actor,
        l10n: l10n,
      ),
    );
  }

  /// Saves what differs from [original], the task as the form opened it.
  ///
  /// [latest] is the task as it is now. Somebody may have submitted it
  /// meanwhile, and that decides whether a new assignee also becomes the worker.
  Future<void> edit({
    required TaskModel original,
    required TaskModel latest,
    required String title,
    required String description,
    required TaskPriority priority,
    required bool assigneeChanged,
    required String? assigneeId,
    required DateTime? dueAt,
    required List<ChecklistItem> checklist,
  }) async {
    final merged = mergeChecklist(
      original: original.checklist,
      latest: latest.checklist,
      edited: checklist,
    );
    _check(merged);
    final repository = _ref.read(taskRepositoryProvider);
    final context = await readWorkspaceContext(_ref, original.workspaceId);
    final actor = context.actor ?? (throw const NotAWorkspaceMember());
    // An assignee who was left alone need not be on the list: a reviewer, or
    // somebody who has left.
    if (assigneeChanged &&
        !taskAssigneesFor(context, latest).any((m) => m.uid == assigneeId)) {
      throw const MissingAssigneeException();
    }
    await _own(
      () => repository.editTask(
        original.id,
        TaskDraft.edit(
          original: original.copyWith(
            status: latest.status,
            workerId: latest.workerId,
          ),
          title: title,
          description: description,
          priority: priority,
          dueAt: dueAt,
          checklist: merged,
          assigneeChanged: assigneeChanged,
          assigneeId: assigneeId,
        ),
        actor: actor,
      ),
    );
  }
}

/// Kept alive, so that a save outlives the screen that started it.
final taskFormSaverProvider = Provider<TaskFormSaver>(TaskFormSaver.new);
