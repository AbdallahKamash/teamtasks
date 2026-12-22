import 'dart:async';

import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_tabs.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/shell/view_models/shell_view_model.dart';
import 'package:teamtasks/ui/features/tasks/views/task_detail_screen.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/list/tasks_active_filters.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/list/tasks_list_row.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/list/tasks_search_field.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/task_row.dart';

import '../../../../helpers/haptics.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../router/router_harness.dart';
import 'tasks_harness.dart';

/// The desktop size without the shell's sidebar.
const _body = Size(1016, 900);

List<TaskModel> _done(int from, int count) => [
  for (var i = from; i < from + count; i++)
    testTask('d$i', title: 'Finished $i', status: TaskStatus.completed),
];

List<String> _shown(WidgetTester tester) => [
  for (final row in tester.widgetList<TaskRow>(find.byType(TaskRow)))
    row.task.id,
];

/// What each tab counts, as it is drawn.
List<String?> _counts(WidgetTester tester) => [
  for (final count in tester.widget<TTTabs>(find.byType(TTTabs)).counts!)
    count?.toString(),
];

void main() {
  late TasksHarness h;
  setUp(() => h = TasksHarness());

  group('tabs', () {
    testWidgets('show their own lists and are in the location', (tester) async {
      await h.pump(
        tester,
        mine: [testTask('mine')],
        assigned: [
          testTask('given', assigneeId: 'omar'),
          testTask('mine'),
        ],
        done: () => FakeDoneTasks(DoneTasksState(items: _done(0, 1))),
      );
      expect(_shown(tester), ['mine']);
      expect(find.text('2 open tasks'), findsOneWidget);
      expect(find.widgetWithText(TasksListRow, 'Task mine'), findsOneWidget);

      await h.tap(tester, find.text('Assigned by me').last);
      expect(h.location, '/tasks?tab=assigned');
      expect(_shown(tester), ['given', 'mine']);
      expect(
        find.descendant(
          of: find.byType(TaskRow),
          matching: find.byType(TTAvatar),
        ),
        findsNWidgets(2),
      );

      await h.tap(tester, find.text('Done').last);
      expect(h.location, '/tasks?tab=done');
      expect(_shown(tester), ['d0']);
    });

    testWidgets('finished tasks are not loaded to be counted', (tester) async {
      var loads = 0;
      await h.pump(
        tester,
        mine: [testTask('mine')],
        done: () {
          loads++;
          return FakeDoneTasks(DoneTasksState(items: _done(0, 3)));
        },
      );
      expect(_counts(tester), ['1', '0', null]);
      expect(loads, 0);
      await h.tap(tester, find.text('Done').last);
      expect(_counts(tester), ['1', '0', '3']);
      await h.tap(tester, find.text('Mine').last);
      expect(_counts(tester), ['1', '0', '3'], reason: 'known by now');
      expect(loads, 1);
    });

    testWidgets('keep their own filters and order', (tester) async {
      await h.pump(
        tester,
        mine: [testTask('b'), testTask('a')],
        assigned: [testTask('b'), testTask('a')],
      );
      await h.tap(tester, find.byIcon(AppIcons.sort));
      await h.tap(tester, find.text('Title'));
      expect(_shown(tester), ['a', 'b']);
      await h.tap(tester, find.byIcon(AppIcons.sort));
      expect(
        find.descendant(
          of: find.widgetWithText(TTListRow, 'Title'),
          matching: find.byIcon(AppIcons.check),
        ),
        findsOneWidget,
      );
      await h.tap(tester, find.text('Title'));
      await h.tap(tester, find.text('Assigned by me').last);
      expect(_shown(tester), ['b', 'a']);
      await h.tap(tester, find.text('Mine').last);
      expect(_shown(tester), ['a', 'b']);
    });
  });

  testWidgets('search folds Arabic letters', (tester) async {
    await h.pump(
      tester,
      mine: [
        testTask('1', title: 'مراجعة العقد مع أحمد'),
        testTask('2', title: 'إرسال الفاتورة'),
      ],
      locale: kArabic,
    );
    await h.tap(tester, find.byIcon(AppIcons.search));
    await tester.enterText(find.byType(TextField), 'احمد');
    await h.settle(tester);
    expect(_shown(tester), ['1']);
    expect(find.text('مهمة مطابقة واحدة'), findsOneWidget);

    await h.tap(
      tester,
      find.descendant(
        of: find.byType(TasksSearchField),
        matching: find.byIcon(AppIcons.close),
      ),
    );
    expect(_shown(tester), ['1', '2']);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
  });

  group('filters', () {
    final tasks = [
      testTask('a', priority: TaskPriority.urgent),
      testTask('b', status: TaskStatus.rejected, dueAt: DateTime(2026, 5, 10)),
      testTask('c', assigneeId: 'omar'),
    ];

    testWidgets('apply, show as chips and can be removed', (tester) async {
      final semantics = tester.ensureSemantics();
      await h.pump(tester, mine: tasks);
      await h.tap(tester, find.byIcon(AppIcons.filter));
      await tester.tap(find.text('Urgent'));
      await tester.tap(find.text('Rejected'));
      await h.settle(tester);
      expect(_shown(tester), hasLength(3), reason: 'not applied yet');
      await h.tap(tester, find.text('Apply'));
      expect(_shown(tester), isEmpty);
      expect(find.text('No tasks match'), findsOneWidget);

      await h.tap(tester, find.bySemanticsLabel('Remove filter: Rejected'));
      expect(_shown(tester), ['a']);
      expect(find.text('1 matching task'), findsOneWidget);
      expect(
        tester.getSemantics(find.text('1 matching task')),
        isSemantics(isLiveRegion: true),
      );

      await h.tap(tester, find.text('Clear'));
      expect(_shown(tester), hasLength(3));
      expect(find.text('Clear'), findsNothing);
      semantics.dispose();
    });

    testWidgets('by due date, and Reset empties the sheet', (tester) async {
      await h.pump(tester, mine: tasks);
      await h.tap(tester, find.byIcon(AppIcons.filter));
      await tester.tap(find.text('Overdue').last);
      await tester.pump();
      await h.tap(tester, find.text('Apply'));
      expect(_shown(tester), ['b']);
      await h.tap(tester, find.byIcon(AppIcons.filter));
      await tester.tap(find.text('Reset'));
      await tester.pump();
      await h.tap(tester, find.text('Apply'));
      expect(_shown(tester), hasLength(3));
    });

    testWidgets('by assignee on the assigned tab only', (tester) async {
      await h.pump(tester, mine: tasks, assigned: tasks);
      await h.tap(tester, find.byIcon(AppIcons.filter));
      expect(find.text('Assignee'), findsNothing);
      await h.tap(tester, find.byIcon(AppIcons.close));
      await h.tap(tester, find.text('Assigned by me').last);
      await h.tap(tester, find.byIcon(AppIcons.filter));
      await h.tap(tester, find.text('Anyone'));
      await h.tap(tester, find.text('عمر حسن').last);
      await h.tap(tester, find.text('Apply'));
      expect(_shown(tester), ['c']);
    });
  });

  testWidgets('due dates get headers that stay on top', (tester) async {
    await h.pump(tester, mine: sampleTasks());
    expect([
      for (final header in tester.widgetList<TTSectionHeader>(
        find.byType(TTSectionHeader),
      ))
        (header.title, header.count),
    ], containsAllInOrder([('Overdue', 2), ('Today', 2), ('This week', 4)]));
    await tester.drag(find.byType(TaskRow).at(2), const Offset(0, -500));
    await h.settle(tester);
    expect(find.text('This week').hitTestable(), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(TTSectionHeader).hitTestable().first).dy,
      lessThan(80),
    );
  });

  group('finished tasks', () {
    late FakeDoneTasks fake;
    Future<void> open(WidgetTester tester, FakeDoneTasks tasks) =>
        h.pump(tester, done: () => fake = tasks, at: '/tasks?tab=done');

    testWidgets('load on when the list is short', (tester) async {
      await open(
        tester,
        FakeDoneTasks(
          DoneTasksState(items: _done(0, 2), hasMore: true),
          pages: [_done(2, 2), _done(4, 2)],
        ),
      );
      expect(fake.loads, 2);
      expect(_shown(tester), hasLength(6));
    });

    testWidgets('load on near the end', (tester) async {
      await open(
        tester,
        FakeDoneTasks(
          DoneTasksState(items: _done(0, 60), hasMore: true),
          pages: [_done(60, 5)],
        ),
      );
      expect(fake.loads, 0);
      await tester.fling(
        find.byType(TaskRow).at(4),
        const Offset(0, -3000),
        9000,
      );
      await h.settle(tester);
      await h.settle(tester);
      expect(fake.loads, 1);
    });

    testWidgets('are counted as far as they are loaded', (tester) async {
      await h.pump(
        tester,
        done: () => fake = FakeDoneTasks(
          DoneTasksState(items: _done(0, 60), hasMore: true),
          pages: [_done(60, 5)],
        ),
      );
      expect(_counts(tester).last, isNull, reason: 'never opened');

      await h.tap(tester, find.text('Done').last);
      expect(fake.loads, 0);
      expect(find.text('60+'), findsOneWidget);
      await h.tap(tester, find.text('Mine').last);
      expect(find.text('60+'), findsOneWidget, reason: 'opened before');

      await h.tap(tester, find.text('Done').last);
      unawaited(fake.loadMore());
      await tester.pump();
      expect(_counts(tester).last, '60+', reason: 'while loading');
      await h.settle(tester);
      expect(_counts(tester).last, '65');
      expect(find.text('65'), findsOneWidget);
    });

    testWidgets('load on through pages without a match', (tester) async {
      await open(
        tester,
        FakeDoneTasks(
          DoneTasksState(items: _done(0, 60), hasMore: true),
          pages: [
            _done(60, 5),
            _done(65, 5),
            [testTask('x', title: 'Needle', status: TaskStatus.completed)],
          ],
        ),
      );
      await h.tap(tester, find.byIcon(AppIcons.search));
      await tester.enterText(find.byType(TextField), 'needle');
      await h.settle(tester);
      await h.settle(tester);
      expect(fake.loads, 3);
      expect(_shown(tester), ['x']);
    });

    testWidgets('wait for the user after a failure', (tester) async {
      await open(
        tester,
        FakeDoneTasks(
          DoneTasksState(items: _done(0, 1), hasMore: true),
          pages: [_done(1, 1), _done(2, 1)],
          fails: true,
        ),
      );
      expect(fake.loads, 1);
      expect(find.text('Older tasks did not load'), findsOneWidget);
      fake.fails = false;
      await h.tap(tester, find.text('Retry'));
      expect(fake.loads, 2);
      expect(_shown(tester), ['d0', 'd2']);
    });
  });

  group('actions', () {
    Future<void> openMenu(WidgetTester tester) async {
      final press = await tester.startGesture(
        tester.getCenter(find.byType(TaskRow).first),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await press.up();
      await h.settle(tester);
    }

    testWidgets('are only those the user may take', (tester) async {
      await h.pump(tester, mine: [testTask('a')]);
      await openMenu(tester);
      expect(find.text('Open'), findsOneWidget);
      expect(find.text('Submit for review'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('leave Submit out for somebody else’s work', (tester) async {
      await h.pump(
        tester,
        assigned: [testTask('a', assigneeId: 'omar')],
        workspace: testWorkspace(edit: true, delete: true),
        at: '/tasks?tab=assigned',
      );
      await openMenu(tester);
      expect(find.text('Submit for review'), findsNothing);
      expect(find.text('Delete'), findsOneWidget);
      await h.tap(tester, find.text('Edit'));
      expect(find.text('edit a'), findsOneWidget);
    });

    testWidgets('leave Edit out for a completed task', (tester) async {
      await h.pump(
        tester,
        done: () => FakeDoneTasks(DoneTasksState(items: _done(0, 1))),
        workspace: testWorkspace(edit: true, delete: true),
        at: '/tasks?tab=done',
      );
      await openMenu(tester);
      expect(find.text('Open'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('submit from the menu', (tester) async {
      await h.pump(tester, mine: [testTask('a')]);
      await openMenu(tester);
      await h.tap(tester, find.text('Submit for review'));
      expect(h.log.calls, ['submit a']);
      expect(find.text('Submitted for review'), findsOneWidget);
    });

    testWidgets('say Complete when nobody reviews the user', (tester) async {
      await h.pump(
        tester,
        mine: [testTask('a')],
        workspace: testWorkspace(hasManager: false),
      );
      await openMenu(tester);
      await h.tap(tester, find.text('Complete task'));
      expect(find.text('Task completed'), findsOneWidget);
    });

    testWidgets('explain a missing reviewer', (tester) async {
      h.log.noReviewer = true;
      await h.pump(tester, mine: [testTask('a')]);
      await openMenu(tester);
      await h.tap(tester, find.text('Submit for review'));
      expect(
        find.textContaining('Not submitted: nobody holds'),
        findsOneWidget,
      );
    });

    testWidgets('do not claim success after a failure', (tester) async {
      h.log.succeeds = false;
      await h.pump(tester, mine: [testTask('a')]);
      await openMenu(tester);
      await h.tap(tester, find.text('Submit for review'));
      expect(h.log.calls, ['submit a']);
      expect(find.text('Submitted for review'), findsNothing);
    });

    testWidgets('delete only once confirmed', (tester) async {
      await h.pump(
        tester,
        mine: [testTask('a')],
        workspace: testWorkspace(delete: true),
      );
      await openMenu(tester);
      await h.tap(tester, find.text('Delete'));
      await h.tap(tester, find.text('Cancel'));
      expect(h.log.calls, isEmpty);
      await openMenu(tester);
      await h.tap(tester, find.text('Delete'));
      await h.tap(tester, find.text('Delete').last);
      expect(h.log.calls, ['delete a']);
      expect(find.text('Task deleted'), findsOneWidget);
    });

    for (final (locale, sign) in [(kEnglish, 1.0), (kArabic, -1.0)]) {
      testWidgets('swipe to submit: $locale', (tester) async {
        final haptics = recordHaptics(tester);
        await h.pump(tester, mine: [testTask('a')], locale: locale);
        final row = find.byType(TaskRow);

        await tester.drag(row, Offset(60 * sign, 0));
        await h.settle(tester);
        expect(h.log.calls, isEmpty, reason: 'too short');
        await tester.drag(row, Offset(-300 * sign, 0));
        await h.settle(tester);
        expect(h.log.calls, isEmpty, reason: 'the wrong way');
        expect(haptics, isEmpty);

        await tester.drag(row, Offset(220 * sign, 0));
        await h.settle(tester);
        expect(h.log.calls, ['submit a']);
        expect(haptics, ['selectionClick']);
      });
    }
  });

  group('beside the list', () {
    testWidgets('a task is selected, not pushed', (tester) async {
      await h.pump(tester, mine: [testTask('a'), testTask('b')], size: _body);
      expect(find.text('Select a task'), findsOneWidget);
      await h.tap(tester, find.text('Task b'));
      expect(h.location, '/tasks?tab=mine&task=b');
      expect(find.byType(TasksListRow), findsNWidgets(2));
      final detail = tester.widget<TaskDetailScreen>(
        find.byType(TaskDetailScreen),
      );
      expect((detail.taskId, detail.embedded), ('b', true));
      expect(
        [
          for (final row in tester.widgetList<TaskRow>(find.byType(TaskRow)))
            row.selected,
        ],
        [false, true],
      );
      detail.onClose!();
      await h.settle(tester);
      expect(h.location, '/tasks?tab=mine');
      expect(find.text('Select a task'), findsOneWidget);
    });

    testWidgets('deleting the selected task empties the pane', (tester) async {
      await h.pump(
        tester,
        mine: [testTask('a')],
        size: _body,
        at: '/tasks?tab=mine&task=a',
        workspace: testWorkspace(delete: true),
      );
      expect(find.byType(TaskDetailScreen), findsOneWidget);
      await h.tap(
        tester,
        find.descendant(
          of: find.byType(TaskRow),
          matching: find.byIcon(AppIcons.more),
        ),
      );
      await h.tap(tester, find.text('Delete'));
      await h.tap(tester, find.text('Delete').last);
      expect(find.byType(TaskDetailScreen), findsNothing);
    });

    testWidgets('is not where a phone opens it', (tester) async {
      await h.pump(tester, mine: [testTask('a')]);
      await h.tap(tester, find.text('Task a'));
      expect(find.text('page a'), findsOneWidget);
    });

    // At 840 dp the sidebar leaves too little for a list and a task.
    for (final (size, beside) in [
      (TestSizes.desktop, true),
      (TestSizes.tablet, false),
      (const Size(943, 900), false),
      (const Size(944, 900), true),
    ]) {
      testWidgets('in the real shell at ${size.width} dp: $beside', (
        tester,
      ) async {
        final shell = RouterHarness(user: TestUser());
        await shell.pump(
          tester,
          at: '/tasks',
          size: size,
          overrides: [
            myOpenTasksProvider(
              'w1',
            ).overrideWith((_) => Stream.value([testTask('a')])),
            assignedByMeOpenTasksProvider(
              'w1',
            ).overrideWith((_) => Stream.value(const [])),
            doneTasksProvider(
              'w1',
            ).overrideWith(() => FakeDoneTasks(const DoneTasksState())),
            taskProvider.overrideWith((_, _) => const Stream.empty()),
          ],
        );
        await shell.loadWorkspaces(tester);
        await tester.tap(find.text('Task a'));
        await shell.settle(tester);
        expect(shell.location, beside ? '/tasks?tab=mine&task=a' : '/tasks/a');
        expect(
          tester
              .widget<TaskDetailScreen>(find.byType(TaskDetailScreen))
              .embedded,
          beside,
        );
        expectNoLayoutErrors(tester);
      });
    }
  });

  group('states', () {
    testWidgets('loading, then failed with a retry', (tester) async {
      var attempts = 0;
      final first = StreamController<List<TaskModel>>();
      addTearDown(first.close);
      await h.pump(
        tester,
        mineStream: () =>
            attempts++ == 0 ? first.stream : Stream.value([testTask('a')]),
      );
      expect(find.byType(TTSkeletonList), findsOneWidget);
      first.addError(StateError('down'));
      await h.settle(tester);
      await h.tap(
        tester,
        find.descendant(
          of: find.byType(TTErrorState),
          matching: find.byType(TTButton),
        ),
      );
      expect(_shown(tester), ['a']);
    });

    testWidgets('a later failure leaves the tasks in place', (tester) async {
      final tasks = StreamController<List<TaskModel>>();
      addTearDown(tasks.close);
      await h.pump(tester, mineStream: () => tasks.stream);
      tasks.add([testTask('a')]);
      await h.settle(tester);
      tasks.addError(StateError('down'));
      await h.settle(tester);
      expect(_shown(tester), ['a']);
      expect(find.byType(TTErrorState), findsNothing);
    });

    testWidgets('a refresh that fails says so above the tasks', (tester) async {
      var loads = 0;
      await h.pump(
        tester,
        mineStream: () => loads++ == 0
            ? Stream.value([testTask('a')])
            : Stream.error(StateError('down')),
      );
      await tester.drag(find.byType(TaskRow), const Offset(0, 400));
      await h.settle(tester);
      expect(_shown(tester), ['a']);
      expect(find.text('Could not load tasks'), findsOneWidget);
    });

    testWidgets('failed while it retries by itself', (tester) async {
      await h.pump(
        tester,
        mineStream: () => Stream.error(StateError('down')),
        retryAfter: const Duration(minutes: 1),
      );
      expect(find.byType(TTErrorState), findsOneWidget);
      expect(find.byType(TTSkeletonList), findsNothing);
      h.container.dispose();
    });

    for (final (tab, title) in [
      ('mine', 'Nothing assigned to you'),
      ('assigned', 'You have not assigned any tasks'),
      ('done', 'Nothing finished yet'),
    ]) {
      testWidgets('empty: $tab', (tester) async {
        await h.pump(tester, at: '/tasks?tab=$tab', canAdd: true);
        expect(find.text(title), findsOneWidget);
        expect(find.text('New task'), findsOneWidget);
      });
    }

    testWidgets('offers no new task to those who may not add one', (
      tester,
    ) async {
      await h.pump(tester);
      expect(find.text('New task'), findsNothing);
    });

    testWidgets('empty because of the filters', (tester) async {
      await h.pump(tester, mine: [testTask('a')], canAdd: true);
      await h.tap(tester, find.byIcon(AppIcons.search));
      await tester.enterText(find.byType(TextField), 'zzz');
      await h.settle(tester);
      expect(find.text('No tasks match'), findsOneWidget);
      expect(find.text('New task'), findsNothing);
      await h.tap(tester, find.text('Clear filters'));
      expect(_shown(tester), ['a']);
    });

    testWidgets('pull to refresh asks again', (tester) async {
      var loads = 0;
      await h.pump(
        tester,
        mineStream: () {
          loads++;
          return Stream.value([testTask('a')]);
        },
      );
      await tester.drag(find.byType(TaskRow), const Offset(0, 400));
      await h.settle(tester);
      expect(loads, 2);
    });

    testWidgets('a second tap on the destination scrolls up', (tester) async {
      await h.pump(tester, mine: sampleTasks());
      await tester.drag(find.byType(TaskRow).at(2), const Offset(0, -400));
      await h.settle(tester);
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      expect(position.pixels, greaterThan(100));
      h.container
          .read(shellTabReselectProvider.notifier)
          .notify(ShellTab.tasks);
      await h.settle(tester);
      expect(position.pixels, 0);
    });
  });

  group('looks right', () {
    for (final c in kThemeMatrix) {
      for (final size in [TestSizes.phone, TestSizes.tablet, _body]) {
        testWidgets('${c.name} at ${size.width} dp', (tester) async {
          await h.pump(
            tester,
            assigned: sampleTasks(arabic: c.locale == kArabic),
            at: '/tasks?tab=assigned',
            size: size,
            locale: c.locale,
            brightness: c.brightness,
            workspace: testWorkspace(edit: true, delete: true),
          );
          await expectMeetsA11yGuidelines(tester);
          await h.tap(tester, find.byIcon(AppIcons.search));
          await tester.enterText(find.byType(TextField), 'ا');
          await h.settle(tester);
          await expectMeetsA11yGuidelines(tester);
          expectNoLayoutErrors(tester);
        });
      }
    }

    testWidgets('Arabic at 200% on a 360 dp phone', (tester) async {
      await h.pump(
        tester,
        assigned: sampleTasks(arabic: true),
        done: () => FakeDoneTasks(
          DoneTasksState(items: _done(0, 1), hasMore: true),
          fails: true,
        ),
        at: '/tasks?tab=assigned',
        size: TestSizes.smallPhone,
        locale: kArabic,
        textScale: 2,
      );
      expectNoLayoutErrors(tester);
      await h.tap(tester, find.byIcon(AppIcons.filter));
      expectNoLayoutErrors(tester);
      await tester.tap(find.text('مُعينة').last);
      await tester.ensureVisible(find.text('تطبيق'));
      await h.settle(tester);
      await h.tap(tester, find.text('تطبيق'));
      await h.tap(tester, find.byIcon(AppIcons.search));
      await tester.enterText(find.byType(TextField), 'zz');
      await h.settle(tester);
      expectNoLayoutErrors(tester);
      h.router.go('/tasks?tab=done');
      await h.settle(tester);
      expectNoLayoutErrors(tester);
    });

    testWidgets('the collapsed title is whole in Arabic at 200%', (
      tester,
    ) async {
      await h.pump(
        tester,
        mine: sampleTasks(arabic: true),
        size: TestSizes.smallPhone,
        locale: kArabic,
        textScale: 2,
      );
      tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .jumpTo(300);
      await h.settle(tester);
      // The bar's title comes first, the large one second.
      final title = find.descendant(
        of: find.byType(TTTopBar),
        matching: find.text('المهام'),
      );
      final text = tester.renderObject<RenderParagraph>(
        find.descendant(of: title.first, matching: find.byType(RichText)).first,
      );
      expect(text.didExceedMaxLines, isFalse);
      expect(tester.getSize(title.first).width, greaterThan(40));
    });
  });

  group('for a screen reader', () {
    testWidgets('a row says everything and offers its actions', (tester) async {
      await h.pump(
        tester,
        mine: [testTask('a', dueAt: DateTime(2026, 5, 14, 17))],
        workspace: testWorkspace(edit: true, delete: true),
      );
      final node = tester.getSemantics(find.byType(TasksListRow));
      expect(node.getSemanticsData().label, 'Task a, Assigned, Due Tomorrow');
      expect(node.mergeAllDescendantsIntoThisNode, isTrue);
      expect(_customActions(node), {'Submit', 'Edit', 'Delete'});

      node.owner!.performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'Edit'),
        ),
      );
      await h.settle(tester);
      expect(find.text('edit a'), findsOneWidget);
    });

    testWidgets('a row offers only what the user may do', (tester) async {
      await h.pump(
        tester,
        assigned: [testTask('a', assigneeId: 'omar')],
        at: '/tasks?tab=assigned',
      );
      final node = tester.getSemantics(find.byType(TasksListRow));
      expect(node.getSemanticsData().label, endsWith('Assigned to عمر حسن'));
      expect(_customActions(node), isEmpty);
    });

    testWidgets('groups, tabs and the order say where one is', (tester) async {
      await h.pump(
        tester,
        mine: [
          testTask('a', dueAt: DateTime(2026, 5, 11)),
          testTask('b', dueAt: DateTime(2026, 5, 12)),
        ],
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Overdue, 2 tasks')),
        isSemantics(isHeader: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Mine'))),
        isSemantics(isSelected: true),
      );
      expect(find.bySemanticsLabel(RegExp('^Sort')), findsWidgets);
      await h.tap(tester, find.byIcon(AppIcons.filter));
      await h.tap(tester, find.text('Urgent').last);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Urgent').last),
        isSemantics(isSelected: true),
      );
    });
  });

  testWidgets('a keyboard moves through the rows and opens one', (
    tester,
  ) async {
    await h.pump(
      tester,
      mine: [testTask('a'), testTask('b'), testTask('c')],
      size: _body,
    );
    String? focused() => FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<TaskRow>()
        ?.task
        .id;
    for (var i = 0; i < 20 && focused() == null; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(focused(), 'a');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(focused(), 'b');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(focused(), 'c');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(focused(), 'b');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await h.settle(tester);
    expect(h.location, '/tasks?tab=mine&task=b');
  });

  testWidgets('a title in the other script ends where it ends', (tester) async {
    await h.pump(
      tester,
      mine: [
        testTask('a', title: 'Ready?'),
        testTask('b', title: 'جاهز؟'),
      ],
      locale: kArabic,
    );
    for (final (title, direction) in [
      ('Ready?', TextDirection.ltr),
      ('جاهز؟', TextDirection.rtl),
    ]) {
      final text = tester.renderObject<RenderParagraph>(
        find.descendant(of: find.text(title), matching: find.byType(RichText)),
      );
      expect(text.textDirection, direction);
      expect(text.textAlign, TextAlign.right);
    }
    expect(
      tester.getTopRight(find.text('Ready?')).dx,
      tester.getTopRight(find.text('جاهز؟')).dx,
    );
  });

  for (final locale in [kEnglish, kArabic]) {
    for (final tab in TasksTab.values) {
      testWidgets('filtered ${tab.name} at 200% on 360 dp: $locale', (
        tester,
      ) async {
        final tasks = sampleTasks(arabic: locale == kArabic);
        await h.pump(
          tester,
          mine: tasks,
          assigned: tasks,
          done: () => FakeDoneTasks(DoneTasksState(items: _done(0, 6))),
          at: '/tasks?tab=${tab.name}',
          size: TestSizes.smallPhone,
          locale: locale,
          textScale: 2,
        );
        final l10n = lookupAppLocalizations(locale);
        await h.tap(tester, find.byIcon(AppIcons.filter));
        expectNoLayoutErrors(tester);
        await tester.tap(find.text(TaskPriority.normal.localizedLabel(l10n)));
        await tester.pump();
        final apply = find.widgetWithText(TTButton, l10n.tslApply);
        await tester.ensureVisible(apply);
        await h.settle(tester);
        expect(tester.getRect(apply).bottom, lessThanOrEqualTo(740));
        await h.tap(tester, apply);
        expectNoLayoutErrors(tester);
        expect(find.byType(TasksActiveFilters), findsOneWidget);
        expect(find.byType(TaskRow), findsWidgets);
        await expectMeetsA11yGuidelines(tester);
      });
    }

    testWidgets('the filter sheet is accessible at 200%: $locale', (
      tester,
    ) async {
      await h.pump(
        tester,
        at: '/tasks?tab=assigned',
        // Tall enough to cut no chip in half.
        size: const Size(360, 2000),
        locale: locale,
        textScale: 2,
      );
      await h.tap(tester, find.byIcon(AppIcons.filter));
      await expectMeetsA11yGuidelines(tester);
    });

    testWidgets('fits a phone on its side: $locale', (tester) async {
      await h.pump(
        tester,
        mine: sampleTasks(arabic: locale == kArabic),
        size: const Size(740, 360),
        locale: locale,
      );
      expectNoLayoutErrors(tester);
      expect(find.byType(TaskRow), findsWidgets);
      await h.tap(tester, find.byIcon(AppIcons.search));
      tester.view.viewInsets = const FakeViewPadding(bottom: 200);
      await h.settle(tester);
      expectNoLayoutErrors(tester);
      expect(
        tester.getRect(find.byType(TextField)).bottom,
        lessThanOrEqualTo(160),
      );
    });
  }
}

Set<String> _customActions(SemanticsNode node) => {
  for (final id in node.getSemanticsData().customSemanticsActionIds ?? <int>[])
    CustomSemanticsAction.getAction(id)!.label!,
};
