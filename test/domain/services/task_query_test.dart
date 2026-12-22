import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/services/task_query.dart';

import 'fixtures.dart';

void main() {
  List<String> run(TaskQuery query, List<TaskModel> tasks) =>
      ids(query.apply(tasks, now: now));

  group('apply', () {
    test('an empty query returns everything in order', () {
      expect(run(const TaskQuery(), [task('b'), task('a')]), ['b', 'a']);
    });

    test('values in a set are alternatives, filters combine', () {
      final tasks = [
        task('1', priority: TaskPriority.urgent),
        task('2', priority: TaskPriority.veryUrgent),
        task('3', priority: TaskPriority.urgent, assigneeId: 'other'),
        task('4', priority: TaskPriority.urgent, status: TaskStatus.completed),
        task('5'),
      ];
      const urgent = TaskQuery(
        priorities: {TaskPriority.urgent, TaskPriority.veryUrgent},
      );
      expect(run(urgent, tasks), ['1', '2', '3', '4']);
      expect(run(urgent.copyWith(assigneeId: 'me'), tasks), ['1', '2', '4']);
      expect(
        run(
          urgent.copyWith(assigneeId: 'me', statuses: {TaskStatus.assigned}),
          tasks,
        ),
        ['1', '2'],
      );
    });

    test('text searches the title and description together', () {
      final tasks = [
        task('1', title: 'مهمة أحمد', description: 'تقرير ٢٠٢٦'),
        task('2', title: 'Report'),
      ];
      expect(run(const TaskQuery(text: 'احمد 2026'), tasks), ['1']);
      expect(run(const TaskQuery(text: ' REPORT '), tasks), ['2']);
      expect(run(const TaskQuery(text: 'missing'), tasks), isEmpty);
    });
  });

  group('due windows', () {
    final tasks = [
      task('yesterday', dueAt: DateTime(2026, 6, 9, 23, 59)),
      task('this-morning', dueAt: DateTime(2026, 6, 10, 9)),
      task('tonight', dueAt: DateTime(2026, 6, 10, 23, 59)),
      task('after-midnight', dueAt: DateTime(2026, 6, 11, 0, 1)),
      task('day-6', dueAt: DateTime(2026, 6, 16, 23, 59)),
      task('day-7', dueAt: DateTime(2026, 6, 17)),
      task('none'),
      task(
        'done-yesterday',
        dueAt: DateTime(2026, 6, 9),
        status: TaskStatus.completed,
      ),
      task(
        'done-today',
        dueAt: DateTime(2026, 6, 10, 9),
        status: TaskStatus.completed,
      ),
    ];
    const cases = {
      DueWindow.overdue: ['yesterday', 'this-morning'],
      DueWindow.today: ['this-morning', 'tonight', 'done-today'],
      DueWindow.thisWeek: [
        'this-morning',
        'tonight',
        'after-midnight',
        'day-6',
        'done-today',
      ],
      DueWindow.later: ['day-7'],
      DueWindow.noDate: ['none'],
    };
    for (final MapEntry(key: window, value: expected) in cases.entries) {
      test(window.name, () {
        expect(run(TaskQuery(due: {window}), tasks), expected);
      });
    }

    test('several windows are alternatives', () {
      expect(
        run(const TaskQuery(due: {DueWindow.later, DueWindow.noDate}), tasks),
        ['day-7', 'none'],
      );
    });
  });

  test('isEmpty and activeFilterCount', () {
    expect(const TaskQuery().isEmpty, isTrue);
    expect(const TaskQuery(text: '  ').isEmpty, isTrue);
    expect(const TaskQuery(text: 'x').isEmpty, isFalse);
    expect(const TaskQuery(text: 'x').activeFilterCount, 0);
    const query = TaskQuery(
      statuses: {TaskStatus.assigned, TaskStatus.rejected},
      priorities: {TaskPriority.urgent},
      due: {DueWindow.today},
      assigneeId: 'me',
    );
    expect(query.isEmpty, isFalse);
    expect(query.activeFilterCount, 5);
  });

  test('copyWith keeps, replaces and clears', () {
    const query = TaskQuery(assigneeId: 'me', text: 'x');
    expect(query.copyWith(), query);
    expect(query.copyWith(text: '').assigneeId, 'me');
    expect(query.copyWith(clearAssignee: true), const TaskQuery(text: 'x'));
  });

  test('compares by value, whatever the order of the sets', () {
    const a = TaskQuery(
      statuses: {TaskStatus.assigned, TaskStatus.rejected},
      due: {DueWindow.today},
    );
    const b = TaskQuery(
      statuses: {TaskStatus.rejected, TaskStatus.assigned},
      due: {DueWindow.today},
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(b.copyWith(due: {DueWindow.later})));
    expect(a, isNot(b.copyWith(statuses: {TaskStatus.assigned})));
  });
}
