import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/task_activity.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/ui/core/design_system/components/review_chain.dart';
import 'package:teamtasks/ui/core/design_system/components/status_glyph.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/tasks/view_models/local_task_changes.dart';
import 'package:teamtasks/ui/features/tasks/views/task_detail_screen.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/checklist_step.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_activity.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_checklist.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_header.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/detail_properties.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/live_rows.dart';

import '../../../../helpers/haptics.dart';
import '../rebuilds.dart';
import 'detail_fixtures.dart';
import 'detail_pump.dart';

void main() {
  late StreamController<TaskModel?> tasks;
  setUp(() {
    tasks = StreamController<TaskModel?>();
    // Not awaited: without a listener it would never finish.
    addTearDown(() => unawaited(tasks.close()));
  });

  LocalTaskChanges localChanges(WidgetTester tester) =>
      ProviderScope.containerOf(
        tester.element(find.byType(TaskDetailScreen)),
      ).read(localTaskChangesProvider);

  group('ticking', () {
    TextStyle styleOf(WidgetTester tester, String title) =>
        DefaultTextStyle.of(tester.element(find.text(title))).style;

    testWidgets('strikes the step through and fades it', (tester) async {
      await tester.pumpDetail();
      final colors = tester.element(find.byType(DetailHeader)).colors;
      const title = 'Call the second supplier';
      expect(styleOf(tester, title).color, colors.textPrimary);
      expect(styleOf(tester, title).decorationColor!.a, 0);
      await tester.tap(find.text(title));
      await tester.pump();
      await tester.pump(AppMotion.fast * 0.5);
      expect(styleOf(tester, title).decorationColor!.a, inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(styleOf(tester, title).color, colors.textTertiary);
      expect(styleOf(tester, title).decorationColor, colors.textTertiary);
    });

    testWidgets('gives one haptic, and another one for the last step', (
      tester,
    ) async {
      final haptics = recordHaptics(tester);
      await tester.pumpDetail();
      await tester.tapText('Call the second supplier');
      expect(haptics, ['selectionClick']);
      await tester.tapText('Send the comparison');
      expect(haptics, ['selectionClick', 'lightImpact']);
      await tester.tapText('Send the comparison');
      expect(haptics.last, 'selectionClick');
      expect(haptics, hasLength(3));
    });

    testWidgets('reads as a place in the list', (tester) async {
      await tester.pumpDetail();
      expect(
        find.semantics.byLabel('Call the first supplier, item 1 of 3, done'),
        findsOne,
      );
      expect(
        find.semantics.byLabel('Call the second supplier, item 2 of 3'),
        findsOne,
      );
    });
  });

  group('a new status', () {
    Finder glyphs() => find.descendant(
      of: find.byType(ReviewChain),
      matching: find.byType(StatusGlyph),
    );

    testWidgets('changes the header in place', (tester) async {
      tasks.add(sampleTask(status: TaskStatus.underReview));
      await tester.pumpDetail(tasks: tasks.stream, context: team('omar'));
      final chain = tester.element(find.byType(ReviewChain));
      final label = tester.element(find.byType(StatusLabel));
      final before = tester.elementList(glyphs()).toSet();
      for (final status in [
        TaskStatus.rejected,
        TaskStatus.underReview,
        TaskStatus.completed,
        TaskStatus.underReview,
      ]) {
        tasks.add(sampleTask(status: status));
        await tester.pumpAndSettle();
        expect(tester.element(find.byType(ReviewChain)), same(chain));
        expect(tester.element(find.byType(StatusLabel)), same(label));
        expect(
          tester.elementList(glyphs()).toSet().intersection(before),
          isNotEmpty,
          reason: status.name,
        );
      }
    });

    Finder news(String status) => find.byWidgetPredicate(
      (w) => w is Semantics && (w.properties.liveRegion ?? false),
      description: 'live region',
    );

    testWidgets('from somebody else is announced', (tester) async {
      tasks.add(sampleTask(status: TaskStatus.underReview));
      await tester.pumpDetail(tasks: tasks.stream);
      expect(news('Under review'), findsNothing);
      tasks.add(sampleTask(status: TaskStatus.completed));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: news('Completed'),
          matching: find.byType(StatusLabel),
        ),
        findsOneWidget,
      );
    });

    testWidgets('of the user’s own is not: a message says it', (tester) async {
      tasks.add(sampleTask());
      await tester.pumpDetail(tasks: tasks.stream);
      await localChanges(tester).during(() async {
        tasks.add(sampleTask(status: TaskStatus.underReview));
      });
      await tester.pumpAndSettle();
      expect(news(''), findsNothing);
      await tester.pump(LocalTaskChanges.settle);
    });
  });

  group('the primary action', () {
    testWidgets('is felt when it succeeds', (tester) async {
      final haptics = recordHaptics(tester);
      await tester.pumpDetail();
      await tester.tapText('Submit for review');
      expect(haptics, ['selectionClick', 'mediumImpact']);
    });

    testWidgets('and only as a tap when it fails', (tester) async {
      final haptics = recordHaptics(tester);
      await tester.pumpDetail(log: ActionLog()..result = false);
      await tester.tapText('Submit for review');
      expect(haptics, ['selectionClick']);
    });

    testWidgets('keeps its size while it runs', (tester) async {
      final log = ActionLog()..gate = Completer<void>();
      await tester.pumpDetail(size: const Size(840, 2600), log: log);
      final button = find.widgetWithText(TTButton, 'Submit for review');
      final before = tester.getRect(button);
      await tester.tap(button);
      await tester.pump();
      expect(tester.widget<TTButton>(button).loading, isTrue);
      expect(tester.getRect(button), before);
      log.gate!.complete();
      await tester.pumpAndSettle();
    });
  });

  group('the timeline', () {
    final created = entry('e1', TaskActivityType.created);
    final said = entry('e2', TaskActivityType.comment, body: 'Hello');

    late StreamController<List<TaskActivity>> activity;
    setUp(() {
      activity = StreamController<List<TaskActivity>>();
      addTearDown(() => unawaited(activity.close()));
    });

    Future<void> open(WidgetTester tester) async {
      activity.add([created]);
      await tester.pumpDetail(activityStream: activity.stream);
      await tester.pump(LiveRows.loading);
    }

    double height(WidgetTester tester) =>
        tester.getSize(find.byKey(const ValueKey('e2'))).height;

    testWidgets('takes in what others write', (tester) async {
      await open(tester);
      activity.add([created, said]);
      await tester.pump();
      await tester.pump();
      final small = height(tester);
      await tester.pumpAndSettle();
      expect(small, lessThan(height(tester)));
    });

    testWidgets('shows the user’s own at once', (tester) async {
      await open(tester);
      await localChanges(
        tester,
      ).during(() async => activity.add([created, said]));
      await tester.pump();
      await tester.pump();
      final full = height(tester);
      await tester.pumpAndSettle();
      expect(height(tester), full);
      await tester.pump(LocalTaskChanges.settle);
    });
  });

  group('builds only what changes', () {
    testWidgets('a tick that comes back leaves the rest alone', (tester) async {
      final task = sampleTask();
      tasks.add(task);
      await tester.pumpDetail(
        tasks: tasks.stream,
        activity: [entry('e1', TaskActivityType.created)],
      );
      final count = await countRebuilds(tester, () async {
        tasks.add(
          task.copyWith(
            updatedAt: kNow,
            checklist: [
              for (final item in task.checklist) item.copyWith(done: true),
            ],
          ),
        );
        await tester.pump();
        await tester.pump();
      });
      expect(count.of(DetailChecklist), greaterThan(0));
      expect(count.of(ChecklistStep), greaterThan(0));
      expect(count.of(DetailHeader), 0);
      expect(count.of(DetailProperties), 0);
      expect(count.of(DetailActivity), 0);
    });

    testWidgets('a letter in a comment builds the send button', (tester) async {
      await tester.pumpDetail();
      await tester.tap(field('Write a comment'));
      await tester.pumpAndSettle();
      final count = await countRebuilds(tester, () async {
        await tester.enterText(field('Write a comment'), 'H');
        await tester.pump();
      });
      expect(count.of(TTIconButton), 1);
      expect(count.of(DetailChecklist), 0);
      expect(count.of(DetailActivity), 0);
      expect(count.of(DetailHeader), 0);
    });

    testWidgets('a letter in a new step builds no step', (tester) async {
      await tester.pumpDetail(
        context: team('nour', permissions: kEditor),
        task: sampleTask(
          checklist: const [ChecklistItem(id: 'a', title: 'One')],
        ),
      );
      final add = find.descendant(
        of: find.widgetWithText(TTTextField, 'Add a step'),
        matching: find.byType(TextField),
      );
      final count = await countRebuilds(tester, () async {
        await tester.enterText(add, 'T');
        await tester.pump();
      });
      expect(count.of(ChecklistStep), 0);
    });
  });
}
