import 'package:flutter/foundation.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';

/// The longest title and description the security rules accept.
const int kTaskTitleMaxLength = 200;
const int kTaskDescriptionMaxLength = 5000;

/// The due moment of a task due on [day]: the last second of it. At midnight
/// it would be overdue all day.
///
/// When [current] already lies on that day it is kept, with its time.
DateTime? dueAtForDay(DateTime? day, {DateTime? current}) {
  if (day == null) return null;
  final local = current?.toLocal();
  if (local != null &&
      local.year == day.year &&
      local.month == day.month &&
      local.day == day.day) {
    return current;
  }
  return DateTime(day.year, day.month, day.day, 23, 59, 59);
}

/// Who gets a new task unless the user says otherwise: themself when they may,
/// or the first person they may give tasks to.
String? defaultAssigneeOf(WorkspaceContext context) {
  final uids = [for (final member in context.assignees) member.uid];
  return uids.contains(context.uid) ? context.uid : uids.firstOrNull;
}

/// The user's [edited] checklist on top of the [latest] one, both of which
/// started as [original].
///
/// The checklist is stored as one value, so writing the edited list alone
/// would undo what a teammate ticked, added or deleted meanwhile.
List<ChecklistItem> mergeChecklist({
  required List<ChecklistItem> original,
  required List<ChecklistItem> latest,
  required List<ChecklistItem> edited,
}) {
  if (listEquals(original, latest) || listEquals(original, edited)) {
    return edited;
  }
  Map<String, ChecklistItem> byId(List<ChecklistItem> items) => {
    for (final item in items) item.id: item,
  };
  final before = byId(original);
  final now = byId(latest);
  final mine = byId(edited);

  return [
    for (final item in edited)
      if (now[item.id] case final current?)
        item.copyWith(
          done: current.done,
          // Theirs, unless the user renamed it.
          title: item.title == before[item.id]?.title
              ? current.title
              : item.title,
        )
      // Deleted by somebody else, unless the user worked on it or added it.
      else if (before[item.id]?.title != item.title)
        item,
    for (final item in latest)
      if (!before.containsKey(item.id) && !mine.containsKey(item.id)) item,
  ];
}

/// Whether somebody changed anything but the time of the last write.
bool taskDiffers(TaskModel a, TaskModel b) =>
    a.copyWith(updatedAt: b.updatedAt) != b;

/// Whom [task], or a new one when null, may be given to. While a task is in
/// review its worker is left out: they cannot review their own work.
List<WorkspaceMemberModel> taskAssigneesFor(
  WorkspaceContext context,
  TaskModel? task,
) => [
  for (final member in context.assignees)
    if (task == null ||
        !task.taskStatus.isPendingReview ||
        member.uid != task.workerId)
      member,
];
