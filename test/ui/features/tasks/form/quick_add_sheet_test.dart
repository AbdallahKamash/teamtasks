import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/network_status_service.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/features/tasks/views/quick_add_sheet.dart';

import '../../../../helpers/pump_app.dart';
import 'form_fixtures.dart';

void main() {
  Finder create() => find.widgetWithText(TTButton, 'Create');
  bool canCreate(WidgetTester tester) =>
      tester.widget<TTButton>(create()).onPressed != null;

  Future<void> choose(WidgetTester tester, String chip, String option) async {
    await tester.tap(find.text(chip));
    await tester.pumpAndSettle();
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  testWidgets('opens ready to type and creates with the defaults', (
    tester,
  ) async {
    final harness = FormHarness(tester);
    await harness.pump();
    await harness.openSheet();
    expect(tester.testTextInput.isVisible, isTrue);
    expect(canCreate(tester), isFalse);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(canCreate(tester), isFalse);

    await tester.enterText(find.byType(TextField), 'Book the photographer');
    await tester.pump();
    await tester.tap(create());
    await tester.pumpAndSettle();

    final draft = harness.repository.created.single;
    expect(draft.workspaceId, 'w1');
    expect(draft.title, 'Book the photographer');
    expect(draft.assigneeId, 'u_me');
    expect(draft.workerId, 'u_me');
    expect(draft.priority, TaskPriority.normal);
    expect(draft.dueAt, isNull);

    expect(find.byType(TextField), findsNothing);
    expect(find.text('Task created'), findsOneWidget);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('detail new-task'), findsOneWidget);
  });

  testWidgets('each chip changes the task', (tester) async {
    final harness = FormHarness(tester);
    await harness.pump();
    await harness.openSheet();
    await tester.enterText(find.byType(TextField), 'Call the bank');

    await choose(tester, 'Me', 'Omar Nasser');
    expect(find.text('Omar Nasser'), findsOneWidget);
    await choose(tester, 'No date', 'Today');
    expect(find.text('Today'), findsOneWidget);
    await choose(tester, 'Normal', 'Very urgent');
    expect(find.text('Very urgent'), findsOneWidget);
    // The keyboard is back for the title.
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(create());
    await tester.pumpAndSettle();
    final draft = harness.repository.created.single;
    expect(draft.assigneeId, 'u_omar');
    expect(draft.priority, TaskPriority.veryUrgent);
    // The end of the day, or it would be overdue from the start.
    expect(draft.dueAt, DateTime(2026, 5, 6, 23, 59, 59));
  });

  testWidgets('a date can be picked from the calendar and removed', (
    tester,
  ) async {
    final harness = FormHarness(tester);
    await harness.pump();
    await harness.openSheet();
    await choose(tester, 'No date', 'Pick a date…');
    await tester.tap(find.text('20'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Wed, May 20'), findsOneWidget);

    await choose(tester, 'Wed, May 20', 'No date');
    expect(find.text('No date'), findsOneWidget);
  });

  testWidgets('Done on the keyboard creates, once', (tester) async {
    final harness = FormHarness(tester);
    await harness.pump();
    await harness.openSheet();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(harness.repository.created, isEmpty);
    expect(tester.testTextInput.isVisible, isTrue);

    harness.repository.gate = Completer();
    await tester.enterText(find.byType(TextField), 'Call the bank');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(tester.widget<TTButton>(create()).loading, isTrue);
    await tester.tap(create(), warnIfMissed: false);
    harness.repository.gate!.complete();
    await tester.pumpAndSettle();
    expect(harness.repository.created, hasLength(1));
  });

  testWidgets('closing the sheet while it saves leaves the page below alone', (
    tester,
  ) async {
    final harness = FormHarness(tester);
    await harness.pump(location: '/tasks/abc');
    unawaited(
      showQuickAddSheet(
        tester.element(find.text('detail abc')),
        workspaceId: 'w1',
      ),
    );
    await tester.pumpAndSettle();
    harness.repository.gate = Completer();
    await tester.enterText(find.byType(TextField), 'Call the bank');
    await tester.pump();
    await tester.tap(create());
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    // The sheet is still sliding away.
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(TextField), findsOneWidget);
    harness.repository.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('detail abc'), findsOneWidget);
    expect(find.text('Task created'), findsOneWidget);
  });

  testWidgets('a failure keeps the text and says so in the sheet', (
    tester,
  ) async {
    final harness = FormHarness(tester);
    await harness.pump();
    await harness.openSheet();
    harness.repository.error = Exception('offline');
    await tester.enterText(find.byType(TextField), 'Call the bank');
    await tester.pump();
    await tester.tap(create());
    await tester.pumpAndSettle();
    expect(find.text('Call the bank'), findsOneWidget);
    expect(find.textContaining('Could not create task'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    harness.repository.error = null;
    await tester.tap(create());
    await tester.pumpAndSettle();
    expect(harness.repository.created, hasLength(1));
  });

  testWidgets('says that a task saved offline will sync', (tester) async {
    final harness = FormHarness(tester);
    await harness.pump(network: AppConnectionStatus.offline);
    await harness.openSheet();
    await tester.enterText(find.byType(TextField), 'Call the bank');
    await tester.pump();
    await tester.tap(create());
    await tester.pumpAndSettle();
    expect(find.text(l10nEn.tfmSavedOffline), findsOneWidget);
  });

  testWidgets('More options carries everything into the form', (tester) async {
    final harness = FormHarness(tester);
    await harness.pump();
    await harness.openSheet();
    await tester.enterText(find.byType(TextField), 'Call the bank');
    await choose(tester, 'Me', 'Omar Nasser');
    await choose(tester, 'No date', 'Tomorrow');
    await choose(tester, 'Normal', 'Urgent');
    await tester.tap(find.text('More options'));
    await tester.pumpAndSettle();

    expect(find.text('Description'), findsOneWidget);
    expect(find.text('Call the bank'), findsOneWidget);
    expect(find.text('Omar Nasser'), findsOneWidget);
    expect(find.text('Thu, May 7, 2026'), findsOneWidget);
    expect(find.text('Urgent'), findsOneWidget);

    // What was typed in the sheet is not thrown away without asking.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();

    // The next form starts empty.
    unawaited(harness.router.push<void>('/tasks/new'));
    await tester.pumpAndSettle();
    expect(find.text('Call the bank'), findsNothing);
    expect(find.text('Normal'), findsOneWidget);
  });

  testWidgets('adds to the workspace it was opened for, also from the form', (
    tester,
  ) async {
    final harness = FormHarness(tester);
    await harness.pump();
    unawaited(
      showQuickAddSheet(tester.element(find.text('home')), workspaceId: 'w2'),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Call the bank');
    await tester.tap(find.text('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(harness.repository.created.single.workspaceId, 'w2');
  });

  testWidgets('explains why there is no form', (tester) async {
    final harness = FormHarness(tester);
    await harness.pump(context: () => testContext(canAdd: false));
    await harness.openSheet();
    expect(find.text('You cannot add tasks here'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.widgetWithText(TTButton, 'Close'));
    await tester.pumpAndSettle();
    expect(find.text('You cannot add tasks here'), findsNothing);
  });

  testWidgets('without a workspace it says so', (tester) async {
    final harness = FormHarness(tester);
    await harness.pump(selection: const NoWorkspace());
    await harness.openSheet();
    expect(find.text('No workspace yet'), findsOneWidget);
  });

  testWidgets('offers to try again when the workspace does not load', (
    tester,
  ) async {
    var fails = true;
    final harness = FormHarness(tester);
    await harness.pump(
      context: () => fails ? Future.error(Exception('x')) : testContext(),
    );
    await harness.openSheet();
    expect(find.text('Could not load this form'), findsOneWidget);
    fails = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
  });

  for (final theme in kThemeMatrix) {
    testWidgets('lays out and is accessible in ${theme.name}', (tester) async {
      final harness = FormHarness(tester);
      await harness.pump(locale: theme.locale, brightness: theme.brightness);
      await harness.openSheet();
      await tester.enterText(find.byType(TextField), 'Call');
      await tester.pumpAndSettle();
      expectNoLayoutErrors(tester);
      await expectMeetsA11yGuidelines(tester);
    });
  }

  testWidgets('Arabic at 200% keeps the button above the keyboard', (
    tester,
  ) async {
    final harness = FormHarness(tester);
    await harness.pump(
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
    );
    harness.showKeyboard();
    await harness.openSheet();
    await tester.enterText(find.byType(TextField), 'حجز المصور');
    await tester.pumpAndSettle();
    expectNoLayoutErrors(tester);
    final button = find.widgetWithText(TTButton, l10nAr.tfmCreate);
    expect(tester.getBottomLeft(button).dy, lessThanOrEqualTo(740 - 300));
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(harness.repository.created, hasLength(1));
  });
}
