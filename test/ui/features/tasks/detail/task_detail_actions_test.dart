import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_view_model.dart';

import 'detail_fixtures.dart';
import 'detail_pump.dart';

const _all = ['Submit for review', 'Mark as done', 'Approve', 'Reject'];

Finder _button(String label) => find.widgetWithText(TTButton, label);

void _expectActions(List<String> expected) {
  for (final label in _all) {
    expect(
      _button(label),
      expected.contains(label) ? findsOneWidget : findsNothing,
      reason: label,
    );
  }
}

void main() {
  group('who may do what', () {
    // Everyone but Lina holds every permission: none of them lets anybody
    // submit or review in place of somebody else.
    const people = {
      'lina': <String, bool>{},
      'omar': kEditor,
      'nour': kEditor,
      'sami': <String, bool>{},
    };
    const decide = ['Approve', 'Reject'];
    const expected = {
      TaskStatus.assigned: {
        'lina': ['Submit for review'],
      },
      TaskStatus.submittedForReview: {'omar': decide},
      TaskStatus.underReview: {'omar': decide},
      TaskStatus.completed: <String, List<String>>{},
      TaskStatus.rejected: {
        'lina': ['Submit for review'],
      },
    };
    for (final MapEntry(key: status, value: allowed) in expected.entries) {
      for (final MapEntry(key: uid, value: permissions) in people.entries) {
        testWidgets('${status.name}: $uid', (tester) async {
          await tester.pumpDetail(
            task: sampleTask(status: status),
            context: team(uid, permissions: permissions),
          );
          _expectActions(allowed[uid] ?? const []);
        });
      }
    }

    testWidgets('the creator of a task they do not work on: nothing', (
      tester,
    ) async {
      await tester.pumpDetail(
        task: sampleTask(creatorId: 'sami'),
        context: team('sami'),
      );
      _expectActions(const []);
    });

    testWidgets('nobody approves their own work, not even an admin', (
      tester,
    ) async {
      await tester.pumpDetail(
        task: sampleTask(
          status: TaskStatus.submittedForReview,
          workerId: 'nour',
          assigneeId: 'nour',
        ),
        context: team('nour', permissions: kEditor),
      );
      _expectActions(const []);
    });
  });

  group('submit', () {
    testWidgets('one reviewer: hands in at once', (tester) async {
      final log = ActionLog();
      await tester.pumpDetail(log: log);
      await tester.tapText('Submit for review');
      expect(log.calls, ['submit:null']);
    });

    testWidgets('no reviewing role: marks as done', (tester) async {
      final log = ActionLog();
      await tester.pumpDetail(
        task: sampleTask(workerId: 'nour'),
        context: team('nour'),
        log: log,
      );
      _expectActions(['Mark as done']);
      await tester.tapText('Mark as done');
      expect(log.calls, ['submit:null']);
    });

    testWidgets('several reviewers: asks which', (tester) async {
      final log = ActionLog();
      await tester.pumpDetail(
        context: team(
          'lina',
          members: [...kTeam, member('rana', 'Rana Issa', 'lead')],
        ),
        log: log,
      );
      await tester.tapText('Submit for review');
      expect(find.text('Who should review this?'), findsOneWidget);
      expect(log.calls, isEmpty);
      await tester.tapText('Rana Issa');
      expect(log.calls, ['submit:rana']);
    });

    testWidgets('a vacant reviewing role is explained', (tester) async {
      await tester.pumpDetail(
        context: team('lina', members: [kTeam.first]),
        log: ActionLog()..error = const MissingReviewerException(),
      );
      await tester.tapText('Submit for review');
      expect(find.text('No one can review this yet'), findsOneWidget);
      expect(find.textContaining('Ask an admin'), findsOneWidget);
    });

    testWidgets('a second tap while running does nothing', (tester) async {
      final log = ActionLog()..gate = Completer<void>();
      await tester.pumpDetail(log: log);
      await tester.tap(_button('Submit for review'));
      await tester.pump();
      expect(tester.widget<TTButton>(find.byType(TTButton)).loading, isTrue);
      await tester.tap(find.byType(TTButton), warnIfMissed: false);
      log.gate!.complete();
      await tester.pumpAndSettle();
      expect(log.calls, ['submit:null']);
    });
  });

  group('review', () {
    final task = sampleTask(status: TaskStatus.submittedForReview);

    testWidgets('approve offers Undo, which takes it back', (tester) async {
      final log = ActionLog();
      await tester.pumpDetail(task: task, context: team('omar'), log: log);
      await tester.tapText('Approve');
      expect(log.calls, ['approve']);
      expect(find.text('Task approved'), findsOneWidget);
      await tester.tapText('Undo');
      expect(log.calls, ['approve', 'undo:t1']);
    });

    testWidgets('Undo still works after the task has moved on', (tester) async {
      final log = ActionLog()..gate = Completer<void>();
      final tasks = StreamController<TaskModel?>();
      addTearDown(tasks.close);
      tasks.add(task);
      await tester.pumpDetail(
        tasks: tasks.stream,
        context: team('omar'),
        log: log,
      );
      await tester.tap(_button('Approve'));
      await tester.pump();
      tasks.add(sampleTask(status: TaskStatus.completed));
      await tester.pump();
      log.gate!.complete();
      await tester.pumpAndSettle();
      _expectActions(const []);
      await tester.tapText('Undo');
      expect(log.calls, ['approve', 'undo:t1']);
    });

    testWidgets('a failed approval offers no Undo', (tester) async {
      await tester.pumpDetail(
        task: task,
        context: team('omar'),
        log: ActionLog()..result = false,
      );
      await tester.tapText('Approve');
      expect(find.text('Undo'), findsNothing);
    });

    testWidgets('reject needs a reason', (tester) async {
      final log = ActionLog();
      await tester.pumpDetail(task: task, context: team('omar'), log: log);
      await tester.tapText('Reject');
      expect(find.text('Reject this task'), findsOneWidget);
      await tester.tapText('Reject');
      expect(log.calls, isEmpty);
      expect(find.textContaining('Add a reason'), findsOneWidget);

      await tester.enterText(find.byType(TextField).last, '  No prices.  ');
      await tester.tapText('Reject');
      expect(log.calls, ['reject:No prices.']);
      expect(find.text('Reject this task'), findsNothing);
    });

    testWidgets('a failed rejection keeps the reason', (tester) async {
      await tester.pumpDetail(
        task: task,
        context: team('omar'),
        log: ActionLog()..result = false,
      );
      await tester.tapText('Reject');
      await tester.enterText(find.byType(TextField).last, 'No prices.');
      await tester.tapText('Reject');
      expect(find.text('No prices.'), findsOneWidget);
      expect(find.textContaining('was not rejected'), findsOneWidget);
    });
  });

  group('menu', () {
    testWidgets('offers only what is allowed', (tester) async {
      await tester.pumpDetail();
      expect(labelled('Task options'), findsNothing);
    });

    testWidgets('edit opens the form', (tester) async {
      final routes = RouteLog();
      await tester.pumpDetail(
        context: team('omar', permissions: const {'tasks_edit': true}),
        routes: routes,
      );
      await tester.tap(labelled('Task options'));
      await tester.pumpAndSettle();
      expect(find.text('Delete task'), findsNothing);
      await tester.tapText('Edit task');
      expect(
        routes.router.routeInformationProvider.value.uri.path,
        '/tasks/t1/edit',
      );
    });

    testWidgets('delete asks first', (tester) async {
      final log = ActionLog();
      final routes = RouteLog();
      await tester.pumpDetail(
        context: team('omar', permissions: kEditor),
        log: log,
        routes: routes,
      );
      await tester.pick('Task options', 'Delete task');
      expect(find.textContaining('Are you sure'), findsOneWidget);
      expect(log.calls, isEmpty);
      await tester.tapText('Delete');
      expect(log.calls, ['delete']);
      expect(routes.router.routeInformationProvider.value.uri.path, '/tasks');
    });

    testWidgets('one’s own delete never shows the deleted page', (
      tester,
    ) async {
      final log = ActionLog()..gate = Completer<void>();
      final tasks = StreamController<TaskModel?>();
      addTearDown(tasks.close);
      tasks.add(sampleTask());
      var closed = 0;
      await tester.pumpDetail(
        tasks: tasks.stream,
        context: team('omar', permissions: kEditor),
        log: log,
        embedded: true,
        onClose: () => closed++,
      );
      await tester.pick('Task options', 'Delete task');
      await tester.tap(find.text('Delete'));
      await tester.pump();
      tasks.add(null);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('This task was deleted'), findsNothing);
      log.gate!.complete();
      await tester.pumpAndSettle();
      expect(closed, 1);
    });
  });
}
