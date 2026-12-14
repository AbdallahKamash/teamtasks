import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/domain/models/task_draft.dart';
import 'package:teamtasks/domain/models/task_enums.dart';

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

  test('keeps an existing status when editing', () {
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
}
