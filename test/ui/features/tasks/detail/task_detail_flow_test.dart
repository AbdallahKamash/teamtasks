import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/domain/models/task_activity.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_flow.dart';

import 'detail_fixtures.dart';

void main() {
  group('TaskFlow', () {
    test('assigned: the worker and their only possible reviewer', () {
      final flow = TaskFlow.of(sampleTask(), team('sami'));
      expect(flow.workerId, 'lina');
      expect(flow.reviewerId, 'omar');
      expect(flow.stops, FlowStop.values);
      expect(flow.current, FlowStop.assigned);
    });

    test('several possible reviewers: only the role is known', () {
      final flow = TaskFlow.of(
        sampleTask(),
        team('lina', members: [...kTeam, member('rana', 'Rana', 'lead')]),
      );
      expect(flow.reviewerId, isNull);
      expect(flow.reviewerRole, 'Team lead');
      expect(flow.reviewVacant, isFalse);
    });

    test('a vacant reviewing role still means a review', () {
      final flow = TaskFlow.of(
        sampleTask(),
        team('lina', members: [kTeam.first]),
      );
      expect(flow.reviewVacant, isTrue);
      expect(flow.isReviewed, isTrue);
    });

    test('nobody reviews this worker: two stops, whoever is looking', () {
      final flow = TaskFlow.of(sampleTask(workerId: 'nour'), team('lina'));
      expect(flow.stops, [FlowStop.assigned, FlowStop.done]);
    });

    test('in review the assignee is the reviewer', () {
      for (final (status, stop) in [
        (TaskStatus.submittedForReview, FlowStop.submitted),
        (TaskStatus.underReview, FlowStop.review),
      ]) {
        final flow = TaskFlow.of(sampleTask(status: status), team('lina'));
        expect(flow.workerId, 'lina');
        expect(flow.reviewerId, 'omar');
        expect(flow.current, stop);
      }
    });

    test('in review without a stored worker, the worker is unknown', () {
      final flow = TaskFlow.of(
        sampleTask(status: TaskStatus.underReview, workerId: null),
        team('omar'),
      );
      expect(flow.workerId, isNull);
      expect(flow.reviewerId, 'omar');
    });

    test('completed after a review names the approver', () {
      final flow = TaskFlow.of(
        sampleTask(
          status: TaskStatus.completed,
          meta: const {'approvedBy': 'nour'},
        ),
        team('lina'),
      );
      expect(flow.reviewerId, 'nour');
      expect(flow.currentIndex, 3);
    });

    test('completed without a review stays short when roles change', () {
      final flow = TaskFlow.of(
        sampleTask(status: TaskStatus.completed, assigneeId: 'lina'),
        team('lina'),
      );
      expect(flow.isReviewed, isFalse);
      expect(flow.reviewerId, isNull);
      expect(flow.workerId, 'lina');
      expect(flow.currentIndex, 1);
    });

    test('rejected: the latest rejection says by whom', () {
      final flow = TaskFlow.of(
        sampleTask(status: TaskStatus.rejected),
        team('lina'),
        activity: [
          entry('1', TaskActivityType.rejected, author: 'omar'),
          entry('2', TaskActivityType.submitted),
          entry('3', TaskActivityType.rejected, author: 'nour'),
        ],
      );
      expect(flow.rejectedBy, 'nour');
      expect(flow.reviewerId, 'nour');
      expect(flow.workerId, 'lina');
      expect(flow.current, FlowStop.review);
    });

    test('rejected without history does not guess who rejected it', () {
      final flow = TaskFlow.of(
        sampleTask(status: TaskStatus.rejected),
        team('lina'),
      );
      expect(flow.rejectedBy, isNull);
      expect(flow.reviewerId, 'omar');
    });
  });

  test('an approval without a submission is work finished directly', () {
    expect(
      selfCompletions([
        entry('1', TaskActivityType.created),
        entry('2', TaskActivityType.approved),
        entry('3', TaskActivityType.reassigned),
        entry('4', TaskActivityType.submitted),
        entry('5', TaskActivityType.approved),
      ]),
      {'2'},
    );
    // The start of a long history may be missing.
    expect(selfCompletions([entry('1', TaskActivityType.approved)]), isEmpty);
  });
}
