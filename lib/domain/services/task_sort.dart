import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/services/search_folding.dart';

/// The orders a task list can be shown in.
enum TaskSort { dueDate, priority, newest, title }

/// Returns [tasks] in the order [sort], leaving the input untouched. Tasks
/// that compare equal keep their original order.
///
/// * [TaskSort.dueDate]: earliest first, no due date last; ties by priority,
///   then newest.
/// * [TaskSort.priority]: very urgent, urgent, suggestion, normal. A
///   suggestion was marked deliberately, so it ranks above the default. Ties
///   by due date, then newest.
/// * [TaskSort.newest]: latest `createdAt` first, unknown last.
/// * [TaskSort.title]: alphabetical by folded title.
List<TaskModel> sortTasks(Iterable<TaskModel> tasks, TaskSort sort) {
  // List.sort is not stable, so the original position breaks ties. Folding a
  // title is not free, so it happens once per task, not once per comparison.
  final entries = [
    for (final (index, task) in tasks.indexed)
      (
        index: index,
        task: task,
        title: sort == TaskSort.title ? foldForSearch(task.title) : '',
      ),
  ];
  entries.sort((a, b) {
    final order = switch (sort) {
      TaskSort.dueDate => _firstNonZero(
        _byDueDate(a.task, b.task),
        () => _byPriority(a.task, b.task),
        () => TaskModel.newestFirst(a.task, b.task),
      ),
      TaskSort.priority => _firstNonZero(
        _byPriority(a.task, b.task),
        () => _byDueDate(a.task, b.task),
        () => TaskModel.newestFirst(a.task, b.task),
      ),
      TaskSort.newest => TaskModel.newestFirst(a.task, b.task),
      TaskSort.title => a.title.compareTo(b.title),
    };
    return order != 0 ? order : a.index.compareTo(b.index);
  });
  return [for (final entry in entries) entry.task];
}

int _firstNonZero(int first, int Function() second, int Function() third) {
  if (first != 0) return first;
  final next = second();
  return next != 0 ? next : third();
}

int _byDueDate(TaskModel a, TaskModel b) => switch ((a.dueAt, b.dueAt)) {
  (null, null) => 0,
  (null, _) => 1,
  (_, null) => -1,
  (final x?, final y?) => x.compareTo(y),
};

int _byPriority(TaskModel a, TaskModel b) =>
    _rank(a.priority).compareTo(_rank(b.priority));

int _rank(TaskPriority priority) => switch (priority) {
  TaskPriority.veryUrgent => 0,
  TaskPriority.urgent => 1,
  TaskPriority.suggestion => 2,
  TaskPriority.normal => 3,
};
