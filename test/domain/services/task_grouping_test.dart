import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/services/task_grouping.dart';

import 'fixtures.dart';

void main() {
  TodayGroups group(List<TaskModel> tasks) =>
      groupForToday(tasks, now: now, uid: 'me');

  final yesterday = DateTime(2026, 6, 9);

  test('nothing to do', () {
    expect(group([]).isEmpty, isTrue);
    expect(group([]).total, 0);
  });

  test('splits my open tasks at midnight and at the week boundary', () {
    final groups = group([
      task('last-night', dueAt: DateTime(2026, 6, 9, 23, 59)),
      task('this-morning', dueAt: DateTime(2026, 6, 10, 9)),
      task('tonight', dueAt: DateTime(2026, 6, 10, 23, 59)),
      task('day-7', dueAt: DateTime(2026, 6, 17, 23, 59)),
      task('after-midnight', dueAt: DateTime(2026, 6, 11, 0, 1)),
      task('day-8', dueAt: DateTime(2026, 6, 18)),
      task('no-date'),
    ]);
    expect(ids(groups.overdue), ['last-night', 'this-morning']);
    expect(ids(groups.dueToday), ['tonight']);
    expect(ids(groups.upcoming), ['after-midnight', 'day-7']);
    expect(groups.total, 5);
    expect(groups.isEmpty, isFalse);
  });

  test('review and rejection win over an overdue date', () {
    final groups = group([
      for (final status in [
        TaskStatus.submittedForReview,
        TaskStatus.underReview,
      ])
        task(status.name, status: status, workerId: 'other', dueAt: yesterday),
      task('rejected', status: TaskStatus.rejected, dueAt: yesterday),
    ]);
    expect(ids(groups.awaitingMyReview), ['submittedForReview', 'underReview']);
    expect(ids(groups.returnedToMe), ['rejected']);
    expect(groups.total, 3);
  });

  test('my own work is never waiting for my review', () {
    final groups = group([
      task('self', status: TaskStatus.submittedForReview, dueAt: yesterday),
    ]);
    expect(groups.awaitingMyReview, isEmpty);
    expect(ids(groups.overdue), ['self']);
  });

  test("leaves out other people's tasks and work I handed in", () {
    expect(
      group([
        task('other', assigneeId: 'x', workerId: 'x', dueAt: yesterday),
        task(
          'handed-in',
          status: TaskStatus.submittedForReview,
          assigneeId: 'boss',
          dueAt: yesterday,
        ),
      ]).isEmpty,
      isTrue,
    );
  });

  test('a rejected task counts as returned to whoever has it now', () {
    TaskModel rejected(String id, {String? assignee, String? worker}) => task(
      id,
      status: TaskStatus.rejected,
      assigneeId: assignee,
      workerId: worker,
    );
    final groups = group([
      rejected('assigned-to-me', assignee: 'me', worker: 'x'),
      rejected('unassigned', worker: 'me'),
      rejected('passed-on', assignee: 'x', worker: 'me'),
    ]);
    expect(ids(groups.returnedToMe), ['assigned-to-me', 'unassigned']);
  });

  test('every combination lands in at most one group, completed in none', () {
    final tasks = [
      for (final status in TaskStatus.values)
        for (final assignee in ['me', 'x', null])
          for (final worker in ['me', 'x', null])
            for (final day in [8, 10, 12, 30, null])
              task(
                '${status.name}/$assignee/$worker/$day',
                status: status,
                assigneeId: assignee,
                workerId: worker,
                dueAt: day == null ? null : DateTime(2026, 6, day, 18),
              ),
    ];
    final groups = group(tasks);
    final all = ids([
      ...groups.overdue,
      ...groups.dueToday,
      ...groups.awaitingMyReview,
      ...groups.returnedToMe,
      ...groups.upcoming,
    ]);
    expect(all, hasLength(groups.total));
    expect(all.toSet(), hasLength(groups.total));
    expect(all.where((id) => id.startsWith('completed')), isEmpty);
  });

  test('groups are sorted by due date', () {
    TaskModel review(String id, DateTime? dueAt) =>
        task(id, status: TaskStatus.underReview, workerId: 'x', dueAt: dueAt);
    final groups = group([
      review('none', null),
      review('late', DateTime(2026, 7)),
      review('early', yesterday),
    ]);
    expect(ids(groups.awaitingMyReview), ['early', 'late', 'none']);
  });
}
