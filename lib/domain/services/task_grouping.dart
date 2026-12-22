import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/services/due_date.dart';
import 'package:teamtasks/domain/services/task_sort.dart';

/// The sections of the Today screen. No task is in more than one.
class TodayGroups {
  const TodayGroups({
    this.overdue = const [],
    this.dueToday = const [],
    this.awaitingMyReview = const [],
    this.returnedToMe = const [],
    this.upcoming = const [],
  });

  final List<TaskModel> overdue;
  final List<TaskModel> dueToday;
  final List<TaskModel> awaitingMyReview;
  final List<TaskModel> returnedToMe;
  final List<TaskModel> upcoming;

  int get total =>
      overdue.length +
      dueToday.length +
      awaitingMyReview.length +
      returnedToMe.length +
      upcoming.length;

  bool get isEmpty => total == 0;
}

/// Sorts out what [uid] has to deal with at [now].
///
/// A task goes to the first group that fits: waiting for my review, rejected
/// and returned to me, overdue, due today, then due in the seven days after
/// today. The last three hold open tasks assigned to me. Completed tasks, and
/// tasks that are someone else's to act on, are left out. Every group is
/// sorted by due date.
TodayGroups groupForToday(
  Iterable<TaskModel> tasks, {
  required DateTime now,
  required String uid,
}) {
  final overdue = <TaskModel>[];
  final dueToday = <TaskModel>[];
  final awaitingMyReview = <TaskModel>[];
  final returnedToMe = <TaskModel>[];
  final upcoming = <TaskModel>[];

  for (final task in tasks) {
    final status = task.taskStatus;
    // The worker stands in only when nobody is assigned: a rejected task that
    // was passed on to a teammate is no longer returned to its first worker.
    final isMine = (task.assigneeId ?? task.workerId) == uid;
    if (status.isCompleted || !isMine) continue;

    if (status.isPendingReview &&
        task.assigneeId == uid &&
        task.workerId != uid) {
      awaitingMyReview.add(task);
      continue;
    }
    if (status == TaskStatus.rejected) {
      returnedToMe.add(task);
      continue;
    }

    final dueAt = task.dueAt;
    if (dueAt == null || task.assigneeId != uid) continue;
    if (task.isOverdue(now)) {
      overdue.add(task);
      continue;
    }
    final days = calendarDaysBetween(now, dueAt);
    if (days == 0) {
      dueToday.add(task);
    } else if (days <= 7) {
      upcoming.add(task);
    }
  }

  List<TaskModel> sorted(List<TaskModel> group) =>
      sortTasks(group, TaskSort.dueDate);
  return TodayGroups(
    overdue: sorted(overdue),
    dueToday: sorted(dueToday),
    awaitingMyReview: sorted(awaitingMyReview),
    returnedToMe: sorted(returnedToMe),
    upcoming: sorted(upcoming),
  );
}
