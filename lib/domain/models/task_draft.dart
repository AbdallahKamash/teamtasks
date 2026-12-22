import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';

/// The fields a user sets when creating or editing a task, typed, so the
/// repository never receives a loose map with a misspelt key.
///
/// The default constructor describes a **new** task and [toFirestore] returns
/// the whole document.
///
/// [TaskDraft.edit] describes a change to an existing task, and [toFirestore]
/// returns only what the user changed among the fields the form owns: title,
/// description, priority, assignee, due date and checklist. The rule for an
/// edit:
///
/// * It never writes `status`, `workspaceId` or `creatorId`. Status moves only
///   through submit, approve, reject and reassign, so saving an old form
///   cannot undo a review that happened meanwhile.
/// * It writes `assigneeId` only when the user picked someone else.
/// * It writes `workerId` only together with a changed assignee, and only when
///   the task is still `assigned`. During a review the assignee is the
///   reviewer, and the worker must stay who they are.
/// * A field the user left alone is absent, so it cannot overwrite someone
///   else's newer value (a teammate ticking the checklist, for example).
class TaskDraft {
  const TaskDraft({
    required this.workspaceId,
    required this.title,
    required this.description,
    required this.priority,
    required this.assigneeId,
    required this.workerId,
    required this.creatorId,
    this.status = TaskStatus.assigned,
    this.dueAt,
    this.checklist = const [],
  }) : original = null;

  /// An edit of [original], the task as the form loaded it.
  ///
  /// [dueAt] and [checklist] are the form's current values; pass the
  /// original's when the form does not show them. Set [assigneeChanged] only
  /// when the user picked an assignee themselves: [assigneeId] is ignored
  /// otherwise, so a form that cannot display the current assignee does not
  /// clear it.
  TaskDraft.edit({
    required TaskModel this.original,
    required this.title,
    required this.description,
    required this.priority,
    required this.dueAt,
    required this.checklist,
    bool assigneeChanged = false,
    String? assigneeId,
  }) : workspaceId = original.workspaceId,
       creatorId = original.creatorId,
       status = original.taskStatus,
       assigneeId = assigneeChanged ? assigneeId : original.assigneeId,
       workerId =
           assigneeChanged &&
               assigneeId != original.assigneeId &&
               original.taskStatus == TaskStatus.assigned
           ? assigneeId
           : original.workerId;

  /// The task being edited, or null when this draft creates a new one.
  final TaskModel? original;

  final String workspaceId;
  final String title;
  final String description;
  final TaskPriority priority;
  final String? assigneeId;

  /// Who does the work. Defaults to [assigneeId] when null on a new task.
  final String? workerId;
  final String creatorId;

  /// New tasks start as assigned. An edit never writes it.
  final TaskStatus status;
  final DateTime? dueAt;
  final List<ChecklistItem> checklist;

  bool get isEdit => original != null;

  /// The fields to store, trimmed, with enum wire values: the whole document
  /// for a new task, only the changed fields for an edit (possibly none).
  ///
  /// `dueAt` is a UTC [DateTime]; `taskDraftToFirestore` in the data layer
  /// turns it into a timestamp.
  Map<String, dynamic> toFirestore() => switch (original) {
    null => _newTaskFields(),
    final task => _changedFields(task),
  };

  List<Map<String, dynamic>> get _checklistJson => [
    for (final item in checklist) item.toJson(),
  ];

  Map<String, dynamic> _newTaskFields() => {
    'workspaceId': workspaceId,
    'title': title.trim(),
    'description': description.trim(),
    'type': priority.value,
    'assigneeId': assigneeId,
    'workerId': workerId ?? assigneeId,
    'creatorId': creatorId,
    'status': status.value,
    // Omitted when unused: security rules older than schema v2 reject them.
    if (dueAt != null) 'dueAt': dueAt?.toUtc(),
    if (checklist.isNotEmpty) 'checklist': _checklistJson,
  };

  Map<String, dynamic> _changedFields(TaskModel task) => {
    if (title.trim() != task.title) 'title': title.trim(),
    if (description.trim() != task.description)
      'description': description.trim(),
    if (priority.value != task.type) 'type': priority.value,
    if (assigneeId != task.assigneeId) ...{
      'assigneeId': assigneeId,
      if (task.taskStatus == TaskStatus.assigned) 'workerId': workerId,
    },
    if (dueAt?.toUtc() != task.dueAt?.toUtc()) 'dueAt': dueAt?.toUtc(),
    if (!const DeepCollectionEquality().equals(checklist, task.checklist))
      'checklist': _checklistJson,
  };
}
