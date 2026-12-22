import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/services/due_date.dart';
import 'package:teamtasks/domain/services/search_folding.dart';

/// Due-date filters. They overlap: a task due earlier today is in [overdue],
/// [today] and [thisWeek]. A completed task due on an earlier day is in none.
enum DueWindow {
  /// Due before now and not completed.
  overdue,

  /// Due on today's date.
  today,

  /// Due today or in the six days after it.
  thisWeek,

  /// Due after [thisWeek].
  later,

  /// Without a due date.
  noDate;

  bool _contains(TaskModel task, DateTime now) {
    final dueAt = task.dueAt;
    if (dueAt == null) return this == noDate;
    final days = calendarDaysBetween(now, dueAt);
    return switch (this) {
      overdue => task.isOverdue(now),
      today => days == 0,
      thisWeek => days >= 0 && days <= 6,
      later => days > 6,
      noDate => false,
    };
  }
}

/// What a task list is filtered by. An empty set, a null assignee or blank
/// text means "no restriction"; a task must pass every restriction that is
/// set, matching any one of the values inside a set.
///
/// Treat the sets as immutable: use [copyWith] instead of changing them.
class TaskQuery {
  const TaskQuery({
    this.statuses = const {},
    this.priorities = const {},
    this.assigneeId,
    this.due = const {},
    this.text = '',
  });

  final Set<TaskStatus> statuses;
  final Set<TaskPriority> priorities;

  /// Who has to act next, which is the reviewer while a task is in review.
  final String? assigneeId;
  final Set<DueWindow> due;

  /// Searched for in the title and description, see [matchesSearch].
  final String text;

  /// Whether nothing is filtered out.
  bool get isEmpty => activeFilterCount == 0 && text.trim().isEmpty;

  /// How many values are selected across all filters: two statuses and an
  /// assignee make three. [text] does not count.
  int get activeFilterCount =>
      statuses.length +
      priorities.length +
      due.length +
      (assigneeId == null ? 0 : 1);

  /// Set [clearAssignee] to remove the assignee; a null [assigneeId] keeps it.
  TaskQuery copyWith({
    Set<TaskStatus>? statuses,
    Set<TaskPriority>? priorities,
    String? assigneeId,
    bool clearAssignee = false,
    Set<DueWindow>? due,
    String? text,
  }) => TaskQuery(
    statuses: statuses ?? this.statuses,
    priorities: priorities ?? this.priorities,
    assigneeId: clearAssignee ? null : (assigneeId ?? this.assigneeId),
    due: due ?? this.due,
    text: text ?? this.text,
  );

  /// The tasks that match, in their original order.
  List<TaskModel> apply(Iterable<TaskModel> tasks, {required DateTime now}) => [
    for (final task in tasks)
      if (_matches(task, now)) task,
  ];

  bool _matches(TaskModel task, DateTime now) =>
      (statuses.isEmpty || statuses.contains(task.taskStatus)) &&
      (priorities.isEmpty || priorities.contains(task.priority)) &&
      (assigneeId == null || task.assigneeId == assigneeId) &&
      (due.isEmpty || due.any((window) => window._contains(task, now))) &&
      matchesSearch('${task.title}\n${task.description}', text);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskQuery &&
          _sameSet(other.statuses, statuses) &&
          _sameSet(other.priorities, priorities) &&
          other.assigneeId == assigneeId &&
          _sameSet(other.due, due) &&
          other.text == text;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(statuses),
    Object.hashAllUnordered(priorities),
    assigneeId,
    Object.hashAllUnordered(due),
    text,
  );

  static bool _sameSet<T>(Set<T> a, Set<T> b) =>
      a.length == b.length && a.containsAll(b);
}
