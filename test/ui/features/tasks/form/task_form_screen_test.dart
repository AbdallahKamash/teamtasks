import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/services/firestore_timeouts.dart';
import 'package:teamtasks/data/services/network_status_service.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_select.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_form_saver.dart';

import '../../../../helpers/pump_app.dart';
import 'form_fixtures.dart';

const _edit = '/tasks/t1/edit';
const _tall = Size(412, 1600);

void main() {
  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate((w) => w is TTTextField && w.label == label),
    matching: find.byType(TextField),
  );
  String textOf(WidgetTester tester, String label) =>
      tester.widget<TextField>(field(label)).controller!.text;
  bool focused(WidgetTester tester, Finder field) =>
      tester.widget<TextField>(field).focusNode!.hasFocus;
  Finder iconButton(String label) =>
      find.byWidgetPredicate((w) => w is TTIconButton && w.label == label);
  Finder step(String title) => find.widgetWithText(TextField, title);

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  Future<void> stepMenu(WidgetTester tester, int number, String action) async {
    await tester.tap(iconButton('Options for step $number'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(action));
    await tester.pumpAndSettle();
  }

  List<ChecklistItem> steps(int count) => [
    for (var i = 1; i <= count; i++) ChecklistItem(id: 'c$i', title: 'Step-$i'),
  ];

  testWidgets('the bar lines up with the fields on a wide window', (
    tester,
  ) async {
    final harness = FormHarness(tester);
    await harness.pump(location: '/tasks/new', size: TestSizes.tablet);
    final fields = tester.getRect(field('Title'));
    expect(tester.getTopLeft(find.byIcon(AppIcons.back)).dx, fields.left);
    expect(
      tester.getTopRight(find.widgetWithText(TTButton, 'Save')).dx,
      fields.right,
    );
  });

  group('a new task', () {
    testWidgets('an assignee who just left gets the focus and the error', (
      tester,
    ) async {
      final harness = FormHarness(tester);
      await harness.pump(location: '/tasks/new', size: _tall);
      await tester.enterText(field('Title'), 'Paint the sign');
      harness.repository.error = const MissingAssigneeException();
      await save(tester);
      expect(find.text(l10nEn.tfmAssigneeMissing), findsOneWidget);
      final select = tester.widget<TTSelect<String>>(
        find.byType(TTSelect<String>),
      );
      expect(select.focusNode!.hasPrimaryFocus, isTrue);
    });

    testWidgets('is saved with every field and confirmed', (tester) async {
      final harness = FormHarness(tester);
      await harness.pump(location: '/tasks/new', size: _tall);
      expect(find.text('New task'), findsOneWidget);
      expect(focused(tester, field('Title')), isTrue);

      await tester.enterText(field('Title'), 'Paint the sign');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(focused(tester, field('Description')), isTrue);
      await tester.enterText(field('Description'), 'Blue on white');

      await tester.tap(find.textContaining('(You)'));
      await tester.pumpAndSettle();
      expect(find.text('Designer'), findsNWidgets(2));
      await tester.tap(find.text('Omar Nasser'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('No date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next week'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Normal'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Suggestion'));
      await tester.pumpAndSettle();
      await tester.enterText(field('Add a step'), 'Buy paint');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      // A step that was typed but not added is kept as well.
      await tester.enterText(field('Add a step'), 'Sketch it');
      await save(tester);

      final draft = harness.repository.created.single;
      expect(draft.title, 'Paint the sign');
      expect(draft.description, 'Blue on white');
      expect(draft.assigneeId, 'u_omar');
      expect(draft.priority, TaskPriority.suggestion);
      expect(draft.dueAt, DateTime(2026, 5, 13, 23, 59, 59));
      expect(
        [for (final s in draft.checklist) s.title],
        ['Buy paint', 'Sketch it'],
      );
      expect({for (final s in draft.checklist) s.id}, hasLength(2));
      expect(find.text('home'), findsOneWidget);
      expect(find.text('Task created'), findsOneWidget);
    });

    testWidgets('without a title goes to the title and says why', (
      tester,
    ) async {
      final harness = FormHarness(tester);
      await harness.pump(location: '/tasks/new', size: TestSizes.smallPhone);
      expect(find.text('Give the task a title'), findsNothing);
      // Down at the checklist, where the title is out of sight.
      await tester.ensureVisible(field('Add a step'));
      await tester.showKeyboard(field('Add a step'));
      await tester.pumpAndSettle();
      await save(tester);

      expect(harness.repository.created, isEmpty);
      expect(find.text('Give the task a title'), findsOneWidget);
      expect(focused(tester, field('Title')), isTrue);
      expect(tester.getTopLeft(field('Title')).dy, greaterThan(56));

      final handle = tester.ensureSemantics();
      expect(
        tester.getSemantics(find.text('Give the task a title')),
        isSemantics(isLiveRegion: true),
      );
      handle.dispose();

      await tester.enterText(field('Title'), 'x');
      await tester.pump();
      expect(find.text('Give the task a title'), findsNothing);
    });

    testWidgets('checks the title when the user leaves it', (tester) async {
      final harness = FormHarness(tester);
      await harness.pump(location: '/tasks/new');
      await tester.showKeyboard(field('Description'));
      await tester.pumpAndSettle();
      expect(find.text('Give the task a title'), findsOneWidget);
    });

    testWidgets('counts characters only near the limit', (tester) async {
      final harness = FormHarness(tester);
      await harness.pump(location: '/tasks/new');
      await tester.enterText(field('Title'), 'a' * 100);
      await tester.pump();
      expect(find.text('100/200'), findsNothing);
      await tester.enterText(field('Title'), 'a' * 190);
      await tester.pump();
      expect(find.text('190/200'), findsOneWidget);
      await tester.enterText(field('Title'), 'a');
      await tester.pump();
      expect(find.textContaining('/200'), findsNothing);
    });

    testWidgets('keeps the form when saving fails', (tester) async {
      final harness = FormHarness(tester);
      await harness.pump(location: '/tasks/new');
      harness.repository.error = Exception('x');
      await tester.enterText(field('Title'), 'Paint the sign');
      await save(tester);
      expect(textOf(tester, 'Title'), 'Paint the sign');
      expect(find.textContaining('Could not create task'), findsOneWidget);
    });

    testWidgets('needs the permission to add tasks', (tester) async {
      final harness = FormHarness(tester);
      await harness.pump(
        location: '/tasks/new',
        context: () => testContext(canAdd: false),
      );
      expect(find.text('You cannot add tasks here'), findsOneWidget);
      expect(find.text('Save'), findsNothing);
    });
  });

  group('editing', () {
    testWidgets('shows the task and saves only what changed', (tester) async {
      final harness = FormHarness(tester);
      await harness.pump(location: _edit, initialTask: testTask(), size: _tall);
      expect(find.text('Edit task'), findsOneWidget);
      expect(textOf(tester, 'Title'), 'Order the fabric samples');
      expect(textOf(tester, 'Description'), 'Three swatches of each colour.');
      expect(find.text('Omar Nasser'), findsOneWidget);
      expect(find.text('Fri, May 8, 2026'), findsOneWidget);
      expect(find.text('Urgent'), findsOneWidget);
      expect(focused(tester, field('Title')), isFalse);

      await tester.enterText(field('Title'), 'Order samples');
      await save(tester);
      final draft = harness.repository.edited.single;
      expect(draft.toFirestore(), {'title': 'Order samples'});
      expect(draft.status, TaskStatus.assigned);
      expect(draft.workerId, 'u_omar');
      expect(find.text('Task updated'), findsOneWidget);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('an update from elsewhere does not reset what was typed', (
      tester,
    ) async {
      final harness = FormHarness(tester);
      await harness.pump(location: _edit, initialTask: testTask(), size: _tall);
      await tester.enterText(field('Title'), 'My new title');
      await tester.pump();
      expect(find.text(l10nEn.tfmUpdatedElsewhere), findsNothing);

      await harness.emit(
        testTask(
          title: 'Their title',
          description: 'Theirs',
          status: 'submitted_for_review',
          assigneeId: 'u_me',
        ),
      );
      expect(textOf(tester, 'Title'), 'My new title');
      expect(find.text(l10nEn.tfmUpdatedElsewhere), findsOneWidget);

      await save(tester);
      // Neither their description nor the review is written over.
      expect(harness.repository.edited.single.toFirestore(), {
        'title': 'My new title',
      });
    });

    testWidgets('a new assignee does not become the worker during a review', (
      tester,
    ) async {
      final harness = FormHarness(tester);
      await harness.pump(location: _edit, initialTask: testTask(), size: _tall);
      await tester.tap(find.text('Omar Nasser'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('سارة المصري'));
      await tester.pumpAndSettle();
      await harness.emit(
        testTask(status: 'submitted_for_review', assigneeId: 'u_me'),
      );
      await save(tester);
      expect(harness.repository.edited.single.toFirestore(), {
        'assigneeId': 'u_sara',
      });
    });

    testWidgets('keeps the steps a teammate ticked meanwhile', (tester) async {
      final task = testTask().copyWith(checklist: steps(2));
      final harness = FormHarness(tester);
      await harness.pump(location: _edit, initialTask: task, size: _tall);
      await tester.enterText(field('Add a step'), 'Mine');
      await harness.emit(
        task.copyWith(
          checklist: [steps(2).first.copyWith(done: true), steps(2).last],
        ),
      );
      await save(tester);
      final saved = harness.repository.edited.single.checklist;
      expect(
        [for (final s in saved) (s.title, s.done)],
        [('Step-1', true), ('Step-2', false), ('Mine', false)],
      );
    });

    testWidgets('an untouched form follows the task without a notice', (
      tester,
    ) async {
      final harness = FormHarness(tester);
      await harness.pump(location: _edit, initialTask: testTask());
      await harness.emit(testTask(title: 'Their title'));
      expect(textOf(tester, 'Title'), 'Their title');
      expect(find.text(l10nEn.tfmUpdatedElsewhere), findsNothing);
      await back(tester);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('the notice can be dismissed until the next change', (
      tester,
    ) async {
      final harness = FormHarness(tester);
      await harness.pump(location: _edit, initialTask: testTask());
      await tester.enterText(field('Title'), 'Mine');
      await harness.emit(testTask(title: 'A'));
      await tester.tap(iconButton('Dismiss'));
      await tester.pumpAndSettle();
      expect(find.text(l10nEn.tfmUpdatedElsewhere), findsNothing);
      await harness.emit(testTask(title: 'B'));
      expect(find.text(l10nEn.tfmUpdatedElsewhere), findsOneWidget);
    });

    testWidgets('a deleted task ends in an explanation, not a spinner', (
      tester,
    ) async {
      final harness = FormHarness(tester);
      await harness.pump(location: _edit, settle: false);
      expect(find.text('Save'), findsNothing);
      await harness.emit(null);
      expect(find.text('This task no longer exists.'), findsOneWidget);
      await tester.tap(find.text('Go back'));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('a task deleted while it is edited can be left at once', (
      tester,
    ) async {
      final harness = FormHarness(tester);
      await harness.pump(location: _edit, initialTask: testTask());
      await tester.enterText(field('Title'), 'Mine');
      await harness.emit(null);
      expect(find.text('This task no longer exists.'), findsOneWidget);
      await back(tester);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('gives up on a task that never loads', (tester) async {
      final harness = FormHarness(tester);
      await harness.pump(location: _edit, settle: false);
      await tester.pump(kFirestoreReadTimeout);
      expect(find.text('Could not load this form'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('without the permission it is explained', (tester) async {
      final harness = FormHarness(tester);
      await harness.pump(
        location: _edit,
        initialTask: testTask(),
        context: () => testContext(canEdit: false),
      );
      expect(find.text('You cannot edit this task'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('a completed task is not edited', (tester) async {
      final harness = FormHarness(tester);
      await harness.pump(
        location: _edit,
        initialTask: testTask(status: 'completed'),
      );
      expect(find.text('You cannot edit this task'), findsOneWidget);
      expect(find.text(l10nEn.polBCompletedReadOnly), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('an overdue task can be given a new date', (tester) async {
      final harness = FormHarness(tester);
      await harness.pump(
        location: _edit,
        initialTask: testTask().copyWith(dueAt: DateTime(2026, 4, 20, 15)),
        size: _tall,
      );
      await tester.tap(find.text('Mon, Apr 20, 2026'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pick a date…'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('20'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Wed, May 20, 2026'), findsOneWidget);
      await save(tester);
      final draft = harness.repository.edited.single;
      expect(draft.toFirestore().keys, ['dueAt']);
      expect(draft.dueAt!.day, 20);
    });

    testWidgets('an assignee who has left is no obstacle', (tester) async {
      final harness = FormHarness(tester);
      await harness.pump(
        location: _edit,
        initialTask: testTask(assigneeId: 'u_gone'),
        size: _tall,
      );
      expect(find.text('Member unavailable'), findsOneWidget);
      await tester.enterText(field('Title'), 'Mine');
      await save(tester);
      expect(harness.repository.edited.single.toFirestore(), {'title': 'Mine'});
    });

    testWidgets('says that an edit saved offline will sync', (tester) async {
      final harness = FormHarness(tester);
      await harness.pump(
        location: _edit,
        initialTask: testTask(),
        network: AppConnectionStatus.offline,
      );
      await tester.enterText(field('Title'), 'Mine');
      await save(tester);
      expect(find.text(l10nEn.tfmSavedOffline), findsOneWidget);
    });
  });

  group('leaving', () {
    testWidgets('a clean form leaves at once', (tester) async {
      final harness = FormHarness(tester);
      await harness.pump(location: '/tasks/new');
      await back(tester);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('a changed form asks, and stays when told to', (tester) async {
      final harness = FormHarness(tester);
      await harness.pump(location: _edit, initialTask: testTask());
      await tester.enterText(field('Title'), 'Mine');
      await tester.pump();
      await tester.tap(iconButton('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(textOf(tester, 'Title'), 'Mine');

      await back(tester);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
      expect(harness.repository.edited, isEmpty);
    });

    testWidgets('undoing the change by hand makes the form clean again', (
      tester,
    ) async {
      final harness = FormHarness(tester);
      await harness.pump(location: _edit, initialTask: testTask());
      await tester.enterText(field('Title'), 'Mine');
      await tester.pump();
      await tester.enterText(field('Title'), testTask().title);
      await tester.pump();
      await back(tester);
      expect(find.text('home'), findsOneWidget);
    });
  });

  group('checklist', () {
    Future<FormHarness> open(WidgetTester tester, int count) async {
      final harness = FormHarness(tester);
      await harness.pump(
        location: _edit,
        initialTask: testTask().copyWith(checklist: steps(count)),
        size: _tall,
      );
      return harness;
    }

    List<String> saved(FormHarness harness) => [
      for (final s in harness.repository.edited.single.checklist) s.title,
    ];

    testWidgets('steps are added, renamed, moved and deleted', (tester) async {
      final harness = await open(tester, 3);
      await tester.enterText(field('Add a step'), 'Step-4');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(textOf(tester, 'Add a step'), '');
      expect(focused(tester, field('Add a step')), isTrue);

      await tester.enterText(step('Step-1'), 'First');
      await tester.pump();
      await stepMenu(tester, 1, 'Move down');
      await stepMenu(tester, 4, 'Move up');
      await stepMenu(tester, 1, 'Delete step');
      await save(tester);
      expect(saved(harness), ['First', 'Step-4', 'Step-3']);
    });

    testWidgets('a step is dragged by its handle', (tester) async {
      final harness = await open(tester, 3);
      final handle = find.byIcon(AppIcons.dragHandle).first;
      final gesture = await tester.startGesture(tester.getCenter(handle));
      await tester.pump();
      for (var i = 0; i < 12; i++) {
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();
      await save(tester);
      expect(saved(harness), ['Step-2', 'Step-3', 'Step-1']);
    });

    testWidgets('an emptied step is pointed out', (tester) async {
      final harness = await open(tester, 2);
      await tester.enterText(step('Step-2'), '');
      await save(tester);
      expect(harness.repository.edited, isEmpty);
      expect(find.text('Describe this step or delete it'), findsOneWidget);
    });

    testWidgets('the limit is explained in place of the field', (tester) async {
      final harness = FormHarness(tester);
      await harness.pump(
        location: _edit,
        initialTask: testTask().copyWith(checklist: steps(49)),
        size: const Size(412, 4000),
      );
      expect(find.text('49 of 50 steps'), findsOneWidget);
      await tester.enterText(field('Add a step'), 'Last');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(field('Add a step'), findsNothing);
      expect(find.text(l10nEn.tfmStepLimit(50)), findsOneWidget);
    });
  });

  for (final theme in kThemeMatrix) {
    testWidgets('lays out and is accessible in ${theme.name}', (tester) async {
      final harness = FormHarness(tester);
      await harness.pump(
        location: _edit,
        initialTask: testTask().copyWith(checklist: steps(2)),
        locale: theme.locale,
        brightness: theme.brightness,
        size: _tall,
      );
      expectNoLayoutErrors(tester);
      await expectMeetsA11yGuidelines(tester);
    });
  }

  testWidgets('desktop keeps Save in the bar', (tester) async {
    final harness = FormHarness(tester);
    await harness.pump(location: '/tasks/new', size: TestSizes.desktop);
    expectNoLayoutErrors(tester);
    expect(tester.getTopRight(find.text('Save')).dy, lessThan(56));
    unawaited(harness.router.push<void>('/tasks/new'));
    await tester.pumpAndSettle();
    await expectMeetsA11yGuidelines(tester);
  });

  testWidgets('Arabic at 200% keeps Save above the keyboard', (tester) async {
    final harness = FormHarness(tester);
    await harness.pump(
      location: _edit,
      initialTask: testTask().copyWith(checklist: steps(2)),
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
    );
    harness.showKeyboard();
    await tester.enterText(field(l10nAr.tfmTitleLabel), 'عنوان جديد');
    await harness.emit(testTask(title: 'Theirs'));
    expectNoLayoutErrors(tester);

    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -2000),
    );
    await tester.pumpAndSettle();
    expectNoLayoutErrors(tester);
    final button = find.text(l10nAr.tfmSave);
    expect(tester.getBottomLeft(button).dy, lessThan(740 - 300));
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(harness.repository.edited, hasLength(1));
  });

  for (final locale in [kEnglish, kArabic]) {
    for (final (size, scale, keyboard) in [
      (TestSizes.smallPhone, 2.0, 300.0),
      (const Size(740, 360), 1.0, 200.0),
    ]) {
      testWidgets('shows mistakes above the keyboard: $locale, $size', (
        tester,
      ) async {
        final l10n = lookupAppLocalizations(locale);
        final harness = FormHarness(tester);
        await harness.pump(
          location: _edit,
          initialTask: testTask(description: 'x' * 9000).copyWith(
            checklist: [
              ...steps(2),
              const ChecklistItem(id: 'blank', title: ''),
            ],
          ),
          locale: locale,
          textScale: scale,
          size: size,
        );
        await tester.enterText(field(l10n.tfmTitleLabel), '');
        await tester.pump();
        final save = find.text(l10n.tfmSave);
        await tester.tap(save);
        harness.showKeyboard(keyboard);
        await tester.pumpAndSettle();
        expectNoLayoutErrors(tester);
        final room = size.height - keyboard;
        expect(find.text(l10n.tfmTitleEmpty), findsOneWidget);
        final title = tester.getRect(field(l10n.tfmTitleLabel));
        expect(title.top, greaterThanOrEqualTo(0));
        expect(title.bottom, lessThanOrEqualTo(room));
        final button = tester.getRect(save);
        expect(button.top, greaterThanOrEqualTo(0));
        expect(button.bottom, lessThanOrEqualTo(room));
      });
    }
  }

  for (final width in [360.0, 600.0, 840.0, 1200.0]) {
    testWidgets('keeps a reading column at $width dp', (tester) async {
      final harness = FormHarness(tester);
      await harness.pump(location: '/tasks/new', size: Size(width, 900));
      expectNoLayoutErrors(tester);
      expect(
        tester.getSize(field('Title')).width,
        lessThanOrEqualTo(AppBreakpoints.readingMaxWidth),
      );
    });
  }

  testWidgets('Tab goes through the fields as they read', (tester) async {
    final harness = FormHarness(tester);
    await harness.pump(
      location: _edit,
      initialTask: testTask().copyWith(checklist: steps(2)),
      size: _tall,
    );
    await tester.tap(field('Title'));
    await tester.pumpAndSettle();
    final tops = <double>[];
    for (var i = 0; i < 40; i++) {
      final center = FocusManager.instance.primaryFocus!.rect.center.dy;
      // Around again.
      if (tops.isNotEmpty && center < tops.first - 24) break;
      tops.add(center);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    expect(tops.length, inInclusiveRange(8, 39));
    for (var i = 1; i < tops.length; i++) {
      expect(tops[i], greaterThan(tops[i - 1] - 24), reason: '$i of $tops');
    }
  });
}
