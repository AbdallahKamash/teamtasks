import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/task_draft.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';

void main() {
  test('toFirestore writes the stored task fields with wire values', () {
    const draft = TaskDraft(
      workspaceId: 'w1',
      title: '  Fix login  ',
      description: ' Spacing ',
      priority: TaskPriority.veryUrgent,
      assigneeId: 'dev',
      workerId: null,
      creatorId: 'lead',
    );
    expect(draft.toFirestore(), {
      'workspaceId': 'w1',
      'title': 'Fix login',
      'description': 'Spacing',
      'type': 'very_urgent',
      'assigneeId': 'dev',
      // The worker defaults to the assignee.
      'workerId': 'dev',
      'creatorId': 'lead',
      'status': 'assigned',
    });
  });

  test('the default constructor writes the status it is given', () {
    const draft = TaskDraft(
      workspaceId: 'w1',
      title: 'x',
      description: '',
      priority: TaskPriority.normal,
      assigneeId: null,
      workerId: null,
      creatorId: 'lead',
      status: TaskStatus.rejected,
    );
    expect(draft.toFirestore()['status'], 'rejected');
    expect(draft.toFirestore()['workerId'], isNull);
  });

  test('a new task carries its due date and checklist', () {
    final fields = TaskDraft(
      workspaceId: 'w1',
      title: 'x',
      description: '',
      priority: TaskPriority.normal,
      assigneeId: 'dev',
      workerId: null,
      creatorId: 'lead',
      dueAt: DateTime.utc(2026, 4, 10),
      checklist: const [ChecklistItem(id: 'a', title: ' One ')],
    ).toFirestore();
    expect(fields['dueAt'], DateTime.utc(2026, 4, 10));
    expect(fields['checklist'], [
      {'id': 'a', 'title': 'One', 'done': false},
    ]);
  });

  group('edit', () {
    TaskModel task({String status = 'assigned', String assigneeId = 'dev'}) =>
        TaskModel(
          id: 't1',
          workspaceId: 'w1',
          title: 'Fix login',
          description: 'Spacing',
          type: 'normal',
          assigneeId: assigneeId,
          workerId: 'dev',
          creatorId: 'lead',
          status: status,
          createdAt: DateTime(2026, 3),
          dueAt: DateTime(2026, 4, 10),
          checklist: const [ChecklistItem(id: 'a', title: 'One')],
        );

    Map<String, dynamic> edit(
      TaskModel original, {
      String? title,
      TaskPriority? priority,
      DateTime? Function()? dueAt,
      List<ChecklistItem>? checklist,
      bool assigneeChanged = false,
      String? assigneeId,
    }) => TaskDraft.edit(
      original: original,
      title: title ?? original.title,
      description: original.description,
      priority: priority ?? original.priority,
      dueAt: dueAt == null ? original.dueAt : dueAt(),
      checklist: checklist ?? original.checklist,
      assigneeChanged: assigneeChanged,
      assigneeId: assigneeId,
    ).toFirestore();

    test('saving an untouched form changes nothing', () {
      for (final status in TaskStatus.values) {
        expect(edit(task(status: status.value)), isEmpty);
      }
    });

    test('writes only the fields the user changed', () {
      expect(edit(task(), title: ' New ', priority: TaskPriority.urgent), {
        'title': 'New',
        'type': 'urgent',
      });
      expect(
        edit(
          task(),
          checklist: const [ChecklistItem(id: 'a', title: 'One', done: true)],
        ),
        {
          'checklist': [
            {'id': 'a', 'title': 'One', 'done': true},
          ],
        },
      );
    });

    test('the due date can be moved or cleared', () {
      expect(edit(task(), dueAt: () => DateTime.utc(2026, 5)), {
        'dueAt': DateTime.utc(2026, 5),
      });
      expect(edit(task(), dueAt: () => null), {'dueAt': null});
      // The same moment in UTC is not a change.
      expect(edit(task(), dueAt: () => DateTime(2026, 4, 10).toUtc()), isEmpty);
    });

    test('a new assignee of an assigned task becomes the worker', () {
      expect(edit(task(), assigneeChanged: true, assigneeId: 'sam'), {
        'assigneeId': 'sam',
        'workerId': 'sam',
      });
    });

    test('in any other status the worker stays, and status never appears', () {
      for (final status in TaskStatus.values) {
        if (status == TaskStatus.assigned) continue;
        expect(
          edit(
            task(status: status.value, assigneeId: 'lead'),
            assigneeChanged: true,
            assigneeId: 'sam',
          ),
          {'assigneeId': 'sam'},
          reason: status.value,
        );
      }
    });

    test('an assignee the user did not pick is ignored', () {
      expect(edit(task(), assigneeId: 'sam'), isEmpty);
      // The form could not show the current assignee and passed null.
      expect(edit(task()), isEmpty);
      // Picking the same person again is no change either.
      expect(edit(task(), assigneeChanged: true, assigneeId: 'dev'), isEmpty);
    });
  });
}
