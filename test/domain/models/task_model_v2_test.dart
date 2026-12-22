import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/task_model.dart';

TaskModel _task({
  String status = 'assigned',
  DateTime? dueAt,
  List<ChecklistItem> checklist = const [],
  Map<String, dynamic>? meta,
}) => TaskModel(
  id: 't1',
  workspaceId: 'w1',
  title: 'Fix login',
  description: '',
  type: 'normal',
  assigneeId: 'dev',
  workerId: 'dev',
  creatorId: 'lead',
  status: status,
  createdAt: DateTime(2026, 3),
  dueAt: dueAt,
  checklist: checklist,
  meta: meta,
);

void main() {
  group('value equality', () {
    TaskModel full() => _task(
      dueAt: DateTime(2026, 4),
      // Built at run time, so equal content but different instances.
      checklist: [
        for (final id in ['a', 'b']) ChecklistItem(id: id, title: id),
      ],
      meta: {
        'rejectionReason': 'Spacing',
        'nested': [1, 2],
      },
    );

    test('tasks with the same content are equal', () {
      expect(full(), full());
      expect(full().hashCode, full().hashCode);
    });

    test('a difference in any new field makes them unequal', () {
      expect(full(), isNot(full().copyWith(dueAt: DateTime(2026, 5))));
      expect(full(), isNot(full().copyWith(updatedAt: DateTime(2026, 5))));
      expect(full(), isNot(full().copyWith(checklist: const [])));
      expect(full(), isNot(full().copyWith(meta: const {})));
    });
  });

  test('copyWith keeps other fields and can clear a nullable one', () {
    final task = _task(dueAt: DateTime(2026, 4));
    final cleared = task.copyWith(dueAt: null, assigneeId: null);
    expect(cleared.dueAt, isNull);
    expect(cleared.assigneeId, isNull);
    expect(cleared.workerId, 'dev');
    expect(task.copyWith(title: 'New').dueAt, DateTime(2026, 4));
  });

  group('isOverdue', () {
    final due = DateTime(2026, 4, 10, 17);

    test('only once the due moment has passed', () {
      final task = _task(dueAt: due);
      expect(task.isOverdue(due.subtract(const Duration(seconds: 1))), isFalse);
      expect(task.isOverdue(due), isFalse);
      expect(task.isOverdue(due.add(const Duration(seconds: 1))), isTrue);
    });

    test('compares moments, not clock readings', () {
      final task = _task(dueAt: due);
      expect(
        task.isOverdue(due.add(const Duration(minutes: 1)).toUtc()),
        isTrue,
      );
    });

    test('never for a completed task or one without a due date', () {
      final later = due.add(const Duration(days: 3));
      expect(_task(dueAt: due, status: 'completed').isOverdue(later), isFalse);
      expect(_task(dueAt: due, status: 'rejected').isOverdue(later), isTrue);
      expect(_task().isOverdue(later), isFalse);
    });
  });

  test('checklist progress', () {
    expect(_task().checklistTotal, 0);
    expect(_task().checklistDone, 0);
    final task = _task(
      checklist: const [
        ChecklistItem(id: 'a', title: 'A', done: true),
        ChecklistItem(id: 'b', title: 'B'),
        ChecklistItem(id: 'c', title: 'C', done: true),
      ],
    );
    expect(task.checklistTotal, 3);
    expect(task.checklistDone, 2);
  });

  test('survives the local cache unchanged', () {
    final task = _task(
      dueAt: DateTime(2026, 4, 10, 17),
      checklist: const [ChecklistItem(id: 'a', title: 'A', done: true)],
      meta: {'rejectionReason': 'Spacing'},
    ).copyWith(updatedAt: DateTime(2026, 3, 5));
    final json = jsonDecode(jsonEncode(task.toJson())) as Map<String, dynamic>;
    expect(TaskModel.fromJson(json), task);
  });

  test('wrongly typed fields fall back instead of throwing', () {
    final task = TaskModel.fromJson({
      'id': 7,
      'workspaceId': 'w1',
      'title': ['x'],
      'type': 3,
      'assigneeId': {'uid': 'dev'},
      'status': false,
      'createdAt': 'yesterday',
      'dueAt': true,
      'checklist': 'none',
      'meta': [1],
    });
    expect(task.id, '');
    expect(task.workspaceId, 'w1');
    expect(task.title, '');
    expect(task.type, 'normal');
    expect(task.assigneeId, isNull);
    expect(task.status, 'assigned');
    expect(task.createdAt, isNull);
    expect(task.dueAt, isNull);
    expect(task.checklist, isEmpty);
    expect(task.meta, isNull);
  });
}
