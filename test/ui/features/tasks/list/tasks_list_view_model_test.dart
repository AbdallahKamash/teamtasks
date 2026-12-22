import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/services/task_query.dart';
import 'package:teamtasks/domain/services/task_sort.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/features/tasks/view_models/tasks_list_view_model.dart';

import 'tasks_harness.dart';

void main() {
  test('a task is in one due group only', () {
    final groups = groupByDue([
      testTask('late', dueAt: DateTime(2026, 5, 10)),
      testTask('morning', dueAt: DateTime(2026, 5, 13, 9)),
      testTask('evening', dueAt: DateTime(2026, 5, 13, 18)),
      testTask('tomorrow', dueAt: DateTime(2026, 5, 14)),
      testTask('day6', dueAt: DateTime(2026, 5, 19, 23)),
      testTask('day7', dueAt: DateTime(2026, 5, 20)),
      testTask('never'),
    ], now: kNow);
    expect(
      {
        for (final g in groups) g.window: [for (final t in g.tasks) t.id],
      },
      {
        DueWindow.overdue: ['late', 'morning'],
        DueWindow.today: ['evening'],
        DueWindow.thisWeek: ['tomorrow', 'day6'],
        DueWindow.later: ['day7'],
        DueWindow.noDate: ['never'],
      },
    );
  });

  group('the list', () {
    late ProviderContainer container;
    const mine = (workspaceId: 'w1', tab: TasksTab.mine);

    setUp(() async {
      container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(() => kNow),
          myOpenTasksProvider('w1').overrideWith(
            (_) => Stream.value([
              testTask(
                'a',
                title: 'Bravo',
                priority: TaskPriority.urgent,
                createdAt: DateTime(2026, 5),
              ),
              testTask(
                'b',
                title: 'Alpha',
                dueAt: DateTime(2026, 5, 20),
                createdAt: DateTime(2026, 5, 3),
              ),
              testTask(
                'c',
                title: 'Charlie',
                status: TaskStatus.rejected,
                dueAt: DateTime(2026, 5, 13, 18),
                createdAt: DateTime(2026, 5, 2),
              ),
            ]),
          ),
          assignedByMeOpenTasksProvider(
            'w1',
          ).overrideWith((_) => Stream.value([testTask('a'), testTask('z')])),
          doneTasksProvider('w1').overrideWith(
            () => FakeDoneTasks(
              DoneTasksState(items: [testTask('d')], hasMore: true),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      container
        ..listen(tasksListViewProvider(mine), (_, _) {})
        ..listen(tasksCountsProvider('w1'), (_, _) {});
      await container.read(myOpenTasksProvider('w1').future);
      await container.read(assignedByMeOpenTasksProvider('w1').future);
      await container.read(doneTasksProvider('w1').future);
    });

    TasksListController controls() =>
        container.read(tasksListControlsProvider('w1').notifier);
    List<String> ids() => [
      for (final t in container.read(tasksListViewProvider(mine)).value!.tasks)
        t.id,
    ];

    test('is sorted as asked, and grouped only by due date', () {
      expect(ids(), ['c', 'b', 'a']);
      for (final (sort, order) in [
        (TaskSort.priority, ['a', 'c', 'b']),
        (TaskSort.newest, ['b', 'c', 'a']),
        (TaskSort.title, ['b', 'a', 'c']),
      ]) {
        controls().setSort(TasksTab.mine, sort);
        expect(ids(), order, reason: '$sort');
        expect(
          container.read(tasksListViewProvider(mine)).value!.groups,
          isNull,
        );
      }
    });

    test('is filtered per tab', () {
      controls().setFilters(
        TasksTab.mine,
        const TaskQuery(statuses: {TaskStatus.rejected}),
      );
      expect(ids(), ['c']);
      controls().setFilters(
        TasksTab.mine,
        const TaskQuery(priorities: {TaskPriority.urgent}),
      );
      expect(ids(), ['a']);
      controls().setFilters(
        TasksTab.mine,
        const TaskQuery(due: {DueWindow.later}),
      );
      expect(ids(), ['b']);
      expect(
        container
            .read(tasksListControlsProvider('w1'))
            .queryOf(TasksTab.assigned)
            .isEmpty,
        isTrue,
      );
    });

    test('is searched once typing pauses, and cleared at once', () async {
      controls().search('alp');
      expect(ids(), hasLength(3));
      await Future<void>.delayed(
        TasksListController.searchDelay + const Duration(milliseconds: 50),
      );
      expect(ids(), ['b']);
      controls().search('brav');
      controls().clear(TasksTab.mine);
      await Future<void>.delayed(
        TasksListController.searchDelay + const Duration(milliseconds: 50),
      );
      expect(ids(), hasLength(3));
    });

    test('counts an open task once and leaves an unknown total out', () {
      expect(container.read(tasksCountsProvider('w1')), (
        mine: 3,
        assigned: 2,
        done: null,
        open: 4,
      ));
    });
  });
}
