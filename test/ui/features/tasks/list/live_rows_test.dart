import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/repositories/activity_repository.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/services/task_sort.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/tasks/view_models/local_task_changes.dart';
import 'package:teamtasks/ui/features/tasks/view_models/tasks_list_view_model.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/live_rows.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/task_row.dart';

import '../rebuilds.dart';
import 'tasks_harness.dart';

/// Reports a write before it ends, as Firestore does.
class _Repository extends Fake implements TaskRepository {
  _Repository(this.onComplete);

  final void Function(TaskModel task) onComplete;

  @override
  Future<void> completeTask({
    required TaskModel task,
    required TaskActor actor,
    AppLocalizations? l10n,
  }) async {
    onComplete(task);
    await Future<void>.delayed(const Duration(milliseconds: 80));
  }
}

void main() {
  late TasksHarness h;
  late StreamController<List<TaskModel>> tasks;
  setUp(() {
    h = TasksHarness();
    tasks = StreamController<List<TaskModel>>();
    addTearDown(tasks.close);
  });

  final a = testTask('a', dueAt: DateTime(2026, 5, 13, 17));
  final b = testTask('b', dueAt: DateTime(2026, 5, 13, 18));
  final c = testTask('c', dueAt: DateTime(2026, 5, 13, 19));

  Finder rowOf(String id) => find.byKey(ValueKey(id));
  double height(WidgetTester tester, String id) =>
      tester.getSize(rowOf(id)).height;
  double opacity(WidgetTester tester, String id) => tester
      .widget<Opacity>(
        find.descendant(of: rowOf(id), matching: find.byType(Opacity)).first,
      )
      .opacity;

  Future<void> open(
    WidgetTester tester,
    List<TaskModel> first, {
    bool reducedMotion = false,
    TaskRepository? repository,
  }) async {
    tasks.add(first);
    await h.pump(
      tester,
      mineStream: () => tasks.stream,
      workspace: testWorkspace(hasManager: false),
      reducedMotion: reducedMotion,
      repository: repository,
    );
    await tester.pump(LiveRows.loading);
  }

  /// The stream is heard, and the first frame with it is drawn.
  Future<void> emit(WidgetTester tester, List<TaskModel> next) async {
    tasks.add(next);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('the first rows are there at once', (tester) async {
    tasks.add([a]);
    await h.pump(tester, mineStream: () => tasks.stream);
    expect(opacity(tester, 'a'), 1);
    // So is what follows from the server.
    await emit(tester, [a, b]);
    expect(opacity(tester, 'b'), 1);
    expect(height(tester, 'b'), height(tester, 'a'));
  });

  testWidgets('a row from somebody else grows in', (tester) async {
    await open(tester, [a, c]);
    final full = height(tester, 'a');
    await emit(tester, [a, b, c]);
    expect(height(tester, 'b'), lessThan(full / 2));
    await tester.pump(AppMotion.fast);
    expect(height(tester, 'b'), inExclusiveRange(0, full));
    await tester.pump(AppMotion.base);
    expect(height(tester, 'b'), full);
    expect(opacity(tester, 'b'), 1);
  });

  testWidgets('a row taken away shrinks, faster, and cannot be used', (
    tester,
  ) async {
    await open(tester, [a, b, c]);
    final full = height(tester, 'b');
    await emit(tester, [a, c]);
    await tester.pump(AppMotion.fast * 0.7);
    expect(height(tester, 'b'), inExclusiveRange(0, full));
    expect(
      find.semantics.byLabel(RegExp('Task b')),
      findsNothing,
      reason: 'it is gone for a screen reader',
    );
    await tester.pump(AppMotion.fast);
    await tester.pump();
    expect(rowOf('b'), findsNothing);
    expect(rowOf('c'), findsOneWidget);
  });

  testWidgets('the last row of a group takes its header along', (tester) async {
    final later = testTask('later', dueAt: DateTime(2026, 6, 13));
    await open(tester, [a, later]);
    expect(find.text('Later'), findsOneWidget);
    await emit(tester, [a]);
    expect(rowOf('later'), findsOneWidget);
    await h.settle(tester);
    expect(rowOf('later'), findsNothing);
    expect(find.text('Later'), findsNothing);
  });

  testWidgets('the user’s own completion does not animate', (tester) async {
    await open(tester, [
      a,
      b,
    ], repository: _Repository((task) => tasks.add([b])));
    await tester.longPress(find.text('Task a'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete task').last);
    // The sheet closes, and the write is under way.
    for (var i = 0; i < 6 && rowOf('a').evaluate().isNotEmpty; i++) {
      expect(opacity(tester, 'a'), 1);
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(rowOf('a'), findsNothing);
    await h.settle(tester);
    await tester.pump(LocalTaskChanges.settle);
  });

  testWidgets('sorting, filtering and another tab do not animate', (
    tester,
  ) async {
    await open(tester, [a, b]);
    final controls = h.container.read(tasksListControlsProvider('w1').notifier);
    controls.setSort(TasksTab.mine, TaskSort.title);
    await tester.pump();
    await tester.pump();
    expect(opacity(tester, 'a'), 1);
    controls.search('b');
    await tester.pump(TasksListController.searchDelay);
    await tester.pump();
    expect(rowOf('a'), findsNothing);
    controls.clearSearch();
    await tester.pump();
    await tester.pump();
    expect(opacity(tester, 'a'), 1);
  });

  testWidgets('what happened under another page does not animate', (
    tester,
  ) async {
    await open(tester, [a, b]);
    unawaited(h.router.push('/tasks/x'));
    await h.settle(tester);
    tasks.add([b, c]);
    await h.settle(tester);
    h.router.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 16));
    expect(rowOf('a'), findsNothing);
    expect(opacity(tester, 'c'), 1);
    await h.settle(tester);
    // From then on it does.
    await emit(tester, [b]);
    await tester.pump(AppMotion.fast * 0.7);
    expect(opacity(tester, 'c'), lessThan(1));
    await h.settle(tester);
  });

  testWidgets('reduced motion only fades', (tester) async {
    await open(tester, [a, c], reducedMotion: true);
    await emit(tester, [a, b, c]);
    expect(height(tester, 'b'), height(tester, 'a'));
    expect(opacity(tester, 'b'), lessThan(1));
    await tester.pump(AppMotion.fast);
    expect(opacity(tester, 'b'), 1);
    await h.settle(tester);
  });

  testWidgets('the scroll position is kept', (tester) async {
    final many = [
      for (var i = 10; i < 50; i++)
        testTask('$i', dueAt: DateTime(2026, 5, 13, 17, i)),
    ];
    await open(tester, many);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await h.settle(tester);
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    final before = position.pixels;
    await emit(tester, [...many.take(30), a, ...many.skip(30)]);
    await h.settle(tester);
    expect(position.pixels, before);
  });

  group('builds no row', () {
    testWidgets('while the user types a search', (tester) async {
      await open(tester, [a, b]);
      final controls = h.container.read(
        tasksListControlsProvider('w1').notifier,
      )..openSearch();
      await h.settle(tester);
      final count = await countRebuilds(tester, () async {
        controls.search('T');
        await tester.pump();
      });
      expect(count.of(TaskRow), 0);
      await tester.pump(TasksListController.searchDelay);
    });

    testWidgets('when a minute passes, but the one whose wording changes', (
      tester,
    ) async {
      var now = kNow;
      tasks.add([a, b]);
      await h.pump(tester, mineStream: () => tasks.stream, clock: () => now);
      Future<int> minutePasses() async =>
          (await countRebuilds(tester, () async {
            await tester.pump(const Duration(minutes: 1));
            await tester.pump();
          })).of(TaskRow);
      now = now.add(const Duration(minutes: 1));
      expect(await minutePasses(), 0);
      now = DateTime(2026, 5, 13, 17, 1);
      await minutePasses();
      await h.settle(tester);
      expect(find.text('Overdue'), findsNWidgets(2), reason: 'header and row');
    });

    testWidgets('for a change to another task', (tester) async {
      await open(tester, [a, b, c]);
      final count = await countRebuilds(tester, () async {
        await emit(tester, [a, b.copyWith(title: 'New'), c]);
      });
      expect(count.of(TaskRow), 1);
    });
  });
}
