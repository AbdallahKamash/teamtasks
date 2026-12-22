import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/task_activity.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/checklist_step.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_properties.dart';

import '../../../../helpers/pump_app.dart';
import 'detail_fixtures.dart';
import 'detail_pump.dart';

final _history = [
  entry(
    'e1',
    TaskActivityType.created,
    author: 'nour',
    name: 'Nour Aziz',
    ago: const Duration(days: 9),
  ),
  entry(
    'e2',
    TaskActivityType.comment,
    author: 'omar',
    name: 'Omar Saleh',
    body: 'Ask for the certificate too.',
    ago: const Duration(hours: 5),
  ),
  entry('e3', TaskActivityType.comment, body: 'Done.'),
];

bool _ticked(WidgetTester tester, String title) => tester
    .widget<ChecklistStep>(find.widgetWithText(ChecklistStep, title))
    .done;

List<String> _steps(WidgetTester tester) => [
  for (final box in tester.widgetList<ChecklistStep>(
    find.byType(ChecklistStep),
  ))
    box.title,
];

void main() {
  group('header', () {
    testWidgets('a rejected task says why and by whom', (tester) async {
      await tester.pumpDetail(
        task: sampleTask(
          status: TaskStatus.rejected,
          meta: {'rejectionReason': 'No prices.'},
        ),
        activity: [
          entry(
            'e1',
            TaskActivityType.rejected,
            author: 'omar',
            name: 'Omar Saleh',
          ),
        ],
      );
      expect(find.byType(TTBanner), findsOneWidget);
      expect(find.textContaining('No prices.'), findsOneWidget);
    });

    for (final status in TaskStatus.values) {
      if (status == TaskStatus.rejected) continue;
      testWidgets('no rejection shown while ${status.name}', (tester) async {
        await tester.pumpDetail(
          task: sampleTask(
            status: status,
            meta: {'rejectionReason': 'An old reason.'},
          ),
        );
        expect(find.byType(TTBanner), findsNothing);
      });
    }
  });

  group('properties', () {
    testWidgets('someone who left is a former member', (tester) async {
      await tester.pumpDetail(task: sampleTask(creatorId: 'gone'));
      expect(find.text('Former member'), findsOneWidget);
    });

    testWidgets('the people come from the task’s own workspace', (
      tester,
    ) async {
      await tester.pumpDetail(
        task: sampleTask(workspaceId: 'w2'),
        context: team(
          'lina',
          id: 'w2',
          members: [
            member('lina', 'Lina Elsewhere', 'field'),
            member('omar', 'Omar Elsewhere', 'lead'),
          ],
        ),
        overrides: [
          // The selected one, where the same people have other names.
          workspaceContextProvider('w1').overrideWith((_) => team('lina')),
        ],
      );
      expect(find.text('Lina Elsewhere'), findsWidgets);
      expect(find.text('Omar Elsewhere'), findsWidgets);
      expect(find.text('Lina Haddad'), findsNothing);
    });

    testWidgets('an editor changes the due date', (tester) async {
      final log = ActionLog();
      await tester.pumpDetail(
        context: team('omar', permissions: kEditor),
        log: log,
      );
      await tester.tapText('Due');
      await tester.tapText('Tomorrow');
      expect(log.calls, ['due:2026-05-14 23:59:59.000']);
    });

    testWidgets('due today is not overdue at noon', (tester) async {
      final log = ActionLog();
      await tester.pumpDetail(
        context: team('omar', permissions: kEditor),
        log: log,
      );
      await tester.tapText('Due');
      await tester.tapText('Today');
      final saved = DateTime.parse(log.calls.single.substring('due:'.length));
      expect(saved, DateTime(2026, 5, 13, 23, 59, 59));
      expect(sampleTask(dueAt: saved).isOverdue(kNow), isFalse);
    });

    testWidgets('a reader does not', (tester) async {
      final log = ActionLog();
      await tester.pumpDetail(log: log);
      await tester.tapText('Due');
      expect(find.text('Tomorrow'), findsNothing);
    });

    testWidgets('a completed task can only be read, discussed and deleted', (
      tester,
    ) async {
      final log = ActionLog();
      await tester.pumpDetail(
        task: sampleTask(status: TaskStatus.completed, description: ''),
        context: team('omar', permissions: kEditor),
        log: log,
      );
      expect(find.byIcon(AppIcons.chevronDown), findsNothing);
      expect(find.byType(ReorderableDragStartListener), findsNothing);
      expect(
        labelled('Options for \u2068Call the second supplier\u2069'),
        findsNothing,
      );
      expect(find.text('Add a step'), findsNothing);
      expect(find.text('Add a description'), findsNothing);
      await tester.tapText('Assignee');
      await tester.tapText('Due');
      await tester.tapText('Call the second supplier');
      expect(find.text('Tomorrow'), findsNothing);
      expect(log.calls, isEmpty);

      expect(field('Write a comment'), findsOneWidget);
      await tester.tap(labelled('Task options'));
      await tester.pumpAndSettle();
      expect(find.text('Edit task'), findsNothing);
      expect(find.text('Delete task'), findsOneWidget);
    });
  });

  group('description', () {
    testWidgets('empty: a reader sees nothing, an editor may add one', (
      tester,
    ) async {
      await tester.pumpDetail(task: sampleTask(description: ''));
      expect(find.text('Add a description'), findsNothing);
    });

    testWidgets('empty: an editor may add one', (tester) async {
      final routes = RouteLog();
      await tester.pumpDetail(
        task: sampleTask(description: ''),
        context: team('omar', permissions: kEditor),
        routes: routes,
      );
      await tester.tapText('Add a description');
      expect(
        routes.router.routeInformationProvider.value.uri.path,
        '/tasks/t1/edit',
      );
    });
  });

  group('checklist', () {
    testWidgets('a tick shows before it is saved', (tester) async {
      final log = ActionLog()..gate = Completer<void>();
      await tester.pumpDetail(log: log);
      expect(find.text('1 of 3'), findsOneWidget);
      await tester.tap(find.text('Call the second supplier'));
      await tester.pump();
      expect(log.calls, ['toggle:b:true']);
      expect(_ticked(tester, 'Call the second supplier'), isTrue);
      expect(find.text('2 of 3'), findsOneWidget);
      log.gate!.complete();
      await tester.pumpAndSettle();
      expect(_ticked(tester, 'Call the second supplier'), isTrue);
    });

    testWidgets('a tick that fails is taken back', (tester) async {
      await tester.pumpDetail(log: ActionLog()..result = false);
      await tester.tapText('Call the second supplier');
      expect(_ticked(tester, 'Call the second supplier'), isFalse);
      expect(find.text('1 of 3'), findsOneWidget);
    });

    testWidgets('ticking twice quickly saves the last wish', (tester) async {
      final log = ActionLog()..gate = Completer<void>();
      await tester.pumpDetail(log: log);
      await tester.tap(find.text('Call the second supplier'));
      await tester.pump();
      await tester.tap(find.text('Call the second supplier'));
      await tester.pump();
      log.gate!.complete();
      await tester.pumpAndSettle();
      expect(log.calls, ['toggle:b:true', 'toggle:b:false']);
    });

    testWidgets('the last wish is sent even after leaving', (tester) async {
      final log = ActionLog()..gate = Completer<void>();
      final shown = ValueNotifier(true);
      addTearDown(shown.dispose);
      await tester.pumpDetail(log: log, shown: shown);
      await tester.tap(find.text('Call the second supplier'));
      await tester.pump();
      await tester.tap(find.text('Call the second supplier'));
      await tester.pump();
      shown.value = false;
      await tester.pump();
      expect(find.byType(ChecklistStep), findsNothing);
      log.gate!.complete();
      await tester.pumpAndSettle();
      expect(log.calls, ['toggle:b:true', 'toggle:b:false']);
      expectNoLayoutErrors(tester);
    });

    testWidgets('a step is not held back by one still being saved', (
      tester,
    ) async {
      final log = ActionLog()..gate = Completer<void>();
      await tester.pumpDetail(log: log);
      for (final title in ['One', 'Two']) {
        await tester.enterText(field('Add a step'), title);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();
      }
      expect(log.checklists, hasLength(2));
      expect(log.checklists.last.map((i) => i.title).skip(3), ['One', 'Two']);
      log.gate!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('Enter adds a step and keeps the focus', (tester) async {
      final log = ActionLog();
      await tester.pumpDetail(log: log);
      await tester.enterText(field('Add a step'), ' Book a van ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      final saved = log.checklists.single;
      expect(saved.map((i) => i.title).last, 'Book a van');
      expect(saved, hasLength(4));
      expect(saved.map((i) => i.id).toSet(), hasLength(4));
      final input = tester.widget<TextField>(field('Add a step'));
      expect(input.focusNode!.hasFocus, isTrue);
      expect(input.controller!.text, isEmpty);
    });

    testWidgets('a step that cannot be saved is given back', (tester) async {
      await tester.pumpDetail(log: ActionLog()..result = false);
      await tester.enterText(field('Add a step'), 'Book a van');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ChecklistStep, 'Book a van'), findsNothing);
      expect(find.widgetWithText(TextField, 'Book a van'), findsOneWidget);
    });

    testWidgets('rename, delete and move from the menu', (tester) async {
      final log = ActionLog();
      await tester.pumpDetail(log: log);
      const menu = 'Options for \u2068Call the second supplier\u2069';

      await tester.pick(menu, 'Edit');
      await tester.enterText(
        find.widgetWithText(TextField, 'Call the second supplier'),
        'Email them',
      );
      await tester.tap(labelled('Save step'));
      await tester.pumpAndSettle();
      expect(log.checklists.last[1].title, 'Email them');

      await tester.pick(menu, 'Move up');
      expect(log.checklists.last.map((i) => i.id), ['b', 'a', 'c']);
      await tester.pick(menu, 'Move down');
      expect(log.checklists.last.map((i) => i.id), ['a', 'c', 'b']);
      await tester.pick(menu, 'Delete');
      expect(log.checklists.last.map((i) => i.id), ['a', 'c']);
    });

    testWidgets('dragging the handle reorders', (tester) async {
      final log = ActionLog()..gate = Completer<void>();
      await tester.pumpDetail(log: log);
      final drag = await tester.startGesture(
        tester.getCenter(find.byType(ReorderableDragStartListener).first),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await drag.moveBy(const Offset(0, 40));
      await tester.pump();
      await drag.moveBy(const Offset(0, 160));
      await tester.pumpAndSettle();
      await drag.up();
      await tester.pumpAndSettle();
      expect(log.checklists.single.map((i) => i.id).last, 'a');
      expect(_steps(tester).last, 'Call the first supplier');
    });

    testWidgets('an edit is applied to what a teammate changed meanwhile', (
      tester,
    ) async {
      final log = ActionLog()..gate = Completer<void>();
      final tasks = StreamController<TaskModel?>();
      addTearDown(tasks.close);
      tasks.add(sampleTask());
      await tester.pumpDetail(tasks: tasks.stream, log: log);
      const menu = 'Options for \u2068Send the comparison\u2069';
      await tester.pick(menu, 'Move up');
      tasks.add(
        sampleTask(
          checklist: const [
            ChecklistItem(id: 'a', title: 'Call the first supplier'),
            ChecklistItem(id: 'b', title: 'Call the second supplier'),
            ChecklistItem(id: 'c', title: 'Send the comparison'),
            ChecklistItem(id: 'd', title: 'From a teammate'),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await tester.pick(menu, 'Delete');
      log.gate!.complete();
      await tester.pumpAndSettle();
      expect(log.checklists.last.map((i) => i.id), ['a', 'b', 'd']);
    });

    testWidgets('the limits are explained', (tester) async {
      await tester.pumpDetail();
      await tester.enterText(
        field('Add a step'),
        'x' * (ChecklistItem.maxTitleLength + 3),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('3 characters too long'), findsOneWidget);
    });

    testWidgets('a full list says so instead of taking more', (tester) async {
      await tester.pumpDetail(
        size: const Size(412, 6000),
        task: sampleTask(
          checklist: [
            for (var i = 0; i < ChecklistItem.maxItems; i++)
              ChecklistItem(id: '$i', title: 'Step $i'),
          ],
        ),
      );
      expect(find.text('Add a step'), findsNothing);
      expect(find.textContaining('holds up to 50 steps'), findsOneWidget);
    });

    testWidgets('a reader cannot tick, and sees no empty list', (tester) async {
      final log = ActionLog();
      await tester.pumpDetail(context: team('sami'), log: log);
      await tester.tapText('Call the second supplier');
      expect(log.calls, isEmpty);
      expect(find.text('Add a step'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpDetail(
        context: team('sami'),
        task: sampleTask(checklist: const []),
      );
      expect(find.text('Checklist'), findsNothing);
    });
  });

  group('activity', () {
    testWidgets('tells events and comments in order', (tester) async {
      await tester.pumpDetail(activity: _history);
      expect(find.textContaining('created this task'), findsOneWidget);
      expect(find.text('5 h ago'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Ask for the certificate too.')).dy,
        lessThan(tester.getTopLeft(find.text('Done.')).dy),
      );
    });

    testWidgets('sends a comment and clears the field', (tester) async {
      final log = ActionLog();
      await tester.pumpDetail(log: log);
      TTIconButton send() => tester.widget(labelled('Send comment'));
      expect(send().onPressed, isNull);
      await tester.enterText(field('Write a comment'), ' On it. ');
      await tester.pump();
      await tester.tap(labelled('Send comment'));
      await tester.pumpAndSettle();
      expect(log.calls, ['comment:On it.']);
      expect(find.textContaining('On it.'), findsNothing);
      expect(send().onPressed, isNull);
    });

    testWidgets('a comment that fails keeps its text', (tester) async {
      await tester.pumpDetail(log: ActionLog()..result = false);
      await tester.enterText(field('Write a comment'), 'On it.');
      await tester.pump();
      await tester.tap(labelled('Send comment'));
      await tester.pumpAndSettle();
      expect(find.text('On it.'), findsOneWidget);
    });

    testWidgets('an overlong comment is counted and not sent', (tester) async {
      final log = ActionLog();
      await tester.pumpDetail(log: log);
      const max = TaskActivity.maxBodyLength;
      await tester.enterText(field('Write a comment'), 'x' * (max + 5));
      await tester.pump();
      expect(find.text('${max + 5}/$max'), findsOneWidget);
      expect(find.textContaining('5 characters too long'), findsOneWidget);
      await tester.tap(labelled('Send comment'), warnIfMissed: false);
      expect(log.calls, isEmpty);
    });

    testWidgets('only one’s own comment can be deleted', (tester) async {
      final log = ActionLog();
      await tester.pumpDetail(activity: _history, log: log);
      expect(labelled('Comment options'), findsOneWidget);
      await tester.pick('Comment options', 'Delete comment');
      expect(log.calls, ['deleteComment:e3']);
    });

    testWidgets('a live update keeps the comment being written', (
      tester,
    ) async {
      final tasks = StreamController<TaskModel?>();
      final activity = StreamController<List<TaskActivity>>();
      addTearDown(tasks.close);
      addTearDown(activity.close);
      tasks.add(sampleTask());
      activity.add(_history);
      await tester.pumpDetail(
        tasks: tasks.stream,
        activityStream: activity.stream,
      );
      await tester.enterText(field('Write a comment'), 'Half a thou');
      await tester.pick('Options for \u2068Send the comparison\u2069', 'Edit');
      tasks.add(sampleTask(title: 'A new title'));
      activity.add([
        ..._history,
        entry('e4', TaskActivityType.edited, ago: Duration.zero),
      ]);
      await tester.pumpAndSettle();
      expect(find.text('A new title'), findsOneWidget);
      expect(find.text('Half a thou'), findsOneWidget);
      expect(labelled('Save step'), findsOneWidget);
    });

    testWidgets('the composer stays above the keyboard', (tester) async {
      await tester.pumpDetail(activity: _history, size: TestSizes.phone);
      final composer = labelled('Send comment');
      await tester.scrollUntilVisible(
        composer,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.enterText(field('Write a comment'), 'Hello');
      tester.view.viewInsets = const FakeViewPadding(bottom: 336);
      await tester.pumpAndSettle();
      expect(
        tester.getBottomLeft(composer).dy,
        lessThanOrEqualTo(TestSizes.phone.height - 336),
      );
      expect(
        tester.getTopLeft(composer).dy,
        greaterThan(TestSizes.phone.height - 336 - 100),
      );
      final input = find.widgetWithText(TextField, 'Hello');
      expect(tester.widget<TextField>(input).focusNode!.hasFocus, isTrue);
      expectNoLayoutErrors(tester);
    });
  });

  group('states', () {
    testWidgets('loading: a skeleton', (tester) async {
      await tester.pumpDetail(tasks: const Stream.empty(), settle: false);
      expect(find.byType(TTSkeletonGroup), findsOneWidget);
    });

    testWidgets('an error can be retried', (tester) async {
      var attempts = 0;
      await tester.pumpDetail(
        overrides: [
          taskProvider('t2').overrideWith((_) => const Stream.empty()),
        ],
        tasks: Stream<TaskModel?>.multi((controller) {
          attempts++;
          if (attempts == 1) {
            controller.addError(StateError('offline'));
          } else {
            controller.add(sampleTask());
          }
        }),
        settle: false,
      );
      await tester.pump();
      expect(find.textContaining('did not load'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text(sampleTask().title), findsOneWidget);
    });

    testWidgets('deleted by somebody else', (tester) async {
      final tasks = StreamController<TaskModel?>();
      addTearDown(tasks.close);
      tasks.add(sampleTask());
      final routes = RouteLog();
      await tester.pumpDetail(tasks: tasks.stream, routes: routes);
      tasks.add(null);
      await tester.pumpAndSettle();
      expect(find.text('This task was deleted'), findsOneWidget);
      await tester.tapText('Back to tasks');
      expect(routes.router.routeInformationProvider.value.uri.path, '/tasks');
    });

    testWidgets('no longer a member', (tester) async {
      await tester.pumpDetail(context: team('nobody'));
      expect(find.text('You no longer have access'), findsOneWidget);
      expect(find.text(sampleTask().title), findsNothing);
    });
  });

  group('embedded', () {
    testWidgets('closes through onClose, without a bar of its own', (
      tester,
    ) async {
      var closed = 0;
      await tester.pumpDetail(
        embedded: true,
        onClose: () => closed++,
        size: TestSizes.desktop,
      );
      expect(find.byType(TTTopBar), findsNothing);
      expect(find.byType(BackButton), findsNothing);
      await tester.tap(labelled('Close'));
      expect(closed, 1);
    });

    testWidgets('a deleted task leads back through onClose', (tester) async {
      var closed = 0;
      await tester.pumpDetail(
        tasks: Stream.value(null),
        embedded: true,
        onClose: () => closed++,
        size: TestSizes.desktop,
      );
      await tester.tapText('Back to tasks');
      expect(closed, 1);
    });
  });

  testWidgets('the workspace is a quiet title in line with the document', (
    tester,
  ) async {
    await tester.pumpDetail(size: TestSizes.tablet);
    final bar = find.byType(TTTopBar);
    expect(tester.widget<TTTopBar>(bar).quiet, isTrue);
    final title = find.descendant(of: bar, matching: find.byType(Text));
    expect(
      tester.getTopLeft(title).dx,
      tester.getTopLeft(find.byType(DetailProperties)).dx,
    );
  });

  group('appearance', () {
    final task = sampleTask(status: TaskStatus.submittedForReview);
    for (final theme in kThemeMatrix) {
      for (final size in [TestSizes.phone, TestSizes.desktop]) {
        testWidgets('${theme.name} at ${size.width}', (tester) async {
          await tester.pumpDetail(
            task: task,
            context: team('omar', permissions: kEditor),
            activity: _history,
            locale: theme.locale,
            brightness: theme.brightness,
            size: size,
          );
          expectNoLayoutErrors(tester);
          await expectMeetsA11yGuidelines(tester);
        });
      }
    }

    testWidgets('large Arabic text on a small phone', (tester) async {
      await tester.pumpDetail(
        task: task,
        context: team('omar', permissions: kEditor),
        activity: _history,
        locale: kArabic,
        textScale: 2,
        size: TestSizes.smallPhone,
      );
      for (var i = 0; i < 12; i++) {
        expectNoLayoutErrors(tester);
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
        await tester.pumpAndSettle();
      }
      expectNoLayoutErrors(tester);
    });

    testWidgets('large Arabic text with the keyboard open', (tester) async {
      await tester.pumpDetail(
        task: task,
        context: team('omar', permissions: kEditor),
        activity: _history,
        locale: kArabic,
        textScale: 2,
        size: TestSizes.smallPhone,
      );
      final send = labelled('إرسال التعليق');
      await tester.scrollUntilVisible(
        send,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).last,
        'نص طويل ' * (TaskActivity.maxBodyLength ~/ 8 + 5),
      );
      tester.view.viewInsets = const FakeViewPadding(bottom: 336);
      await tester.pumpAndSettle();
      expectNoLayoutErrors(tester);
      final bottom = TestSizes.smallPhone.height - 336;
      expect(tester.getRect(send).bottom, lessThanOrEqualTo(bottom));
      expect(tester.getRect(send).top, greaterThan(56));
      // Some of the document stays in view.
      expect(
        tester.getSize(find.byType(CustomScrollView)).height,
        greaterThan(40),
      );
    });

    testWidgets('rejecting in large Arabic text with the keyboard open', (
      tester,
    ) async {
      await tester.pumpDetail(
        task: task,
        context: team('omar'),
        locale: kArabic,
        textScale: 2,
        size: TestSizes.smallPhone,
      );
      await tester.tapText('رفض');
      tester.view.viewInsets = const FakeViewPadding(bottom: 336);
      await tester.pumpAndSettle();
      expectNoLayoutErrors(tester);
      await tester.enterText(find.byType(TextField).last, 'سبب ' * 60);
      await tester.pumpAndSettle();
      expectNoLayoutErrors(tester);
    });

    testWidgets('the whole document meets the guidelines', (tester) async {
      await tester.pumpDetail(
        task: sampleTask(
          status: TaskStatus.rejected,
          meta: {'rejectionReason': 'No prices.'},
        ),
        context: team('lina', permissions: kEditor),
        activity: _history,
      );
      await expectMeetsA11yGuidelines(tester);
    });
  });
}
