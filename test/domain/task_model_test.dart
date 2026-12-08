import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/models/notification_model.dart';
import 'package:teamtasks/models/task_model.dart';

void main() {
  group('TaskEnums', () {
    test('TaskPriority maps all wire values and falls back to normal', () {
      expect(TaskPriority.fromValue('normal'), TaskPriority.normal);
      expect(TaskPriority.fromValue('suggestion'), TaskPriority.suggestion);
      expect(TaskPriority.fromValue('urgent'), TaskPriority.urgent);
      expect(TaskPriority.fromValue('very_urgent'), TaskPriority.veryUrgent);
      expect(TaskPriority.fromValue(null), TaskPriority.normal);
      expect(TaskPriority.fromValue('unknown'), TaskPriority.normal);
      expect(TaskPriority.veryUrgent.label, 'عاجلة جداً');
    });

    test('TaskStatus maps all wire values including under_review', () {
      expect(TaskStatus.fromValue('assigned'), TaskStatus.assigned);
      expect(
        TaskStatus.fromValue('submitted_for_review'),
        TaskStatus.submittedForReview,
      );
      expect(TaskStatus.fromValue('under_review'), TaskStatus.underReview);
      expect(TaskStatus.fromValue('completed'), TaskStatus.completed);
      expect(TaskStatus.fromValue('rejected'), TaskStatus.rejected);
      expect(TaskStatus.fromValue('unknown'), TaskStatus.assigned);

      expect(TaskStatus.assigned.canWorkerSubmit, isTrue);
      expect(TaskStatus.rejected.canWorkerSubmit, isTrue);
      expect(TaskStatus.submittedForReview.canWorkerSubmit, isFalse);
      expect(TaskStatus.submittedForReview.isPendingReview, isTrue);
      expect(TaskStatus.underReview.isPendingReview, isTrue);
      expect(TaskStatus.completed.isCompleted, isTrue);
    });

    test('NotificationType maps wire values and falls back to info', () {
      expect(
        NotificationType.fromValue('task_assigned'),
        NotificationType.taskAssigned,
      );
      expect(
        NotificationType.fromValue('task_submitted'),
        NotificationType.taskSubmitted,
      );
      expect(
        NotificationType.fromValue('task_approved'),
        NotificationType.taskApproved,
      );
      expect(
        NotificationType.fromValue('task_rejected'),
        NotificationType.taskRejected,
      );
      expect(NotificationType.fromValue('weird'), NotificationType.info);
    });
  });

  group('TaskModel', () {
    test('fromJson parses Firestore Timestamp, DateTime, and ISO String', () {
      final date = DateTime.utc(2026, 6, 15, 10, 30);

      final fromTimestamp = TaskModel.fromJson({
        'id': 't1',
        'workspaceId': 'w1',
        'title': 'مهمة',
        'description': 'وصف',
        'type': 'very_urgent',
        'status': 'under_review',
        'createdAt': Timestamp.fromDate(date),
        'meta': {'rejectionReason': 'غير مكتملة'},
      });

      expect(fromTimestamp.createdAt.toUtc(), date);
      expect(fromTimestamp.priority, TaskPriority.veryUrgent);
      expect(fromTimestamp.taskStatus, TaskStatus.underReview);
      expect(fromTimestamp.meta?['rejectionReason'], 'غير مكتملة');

      final fromIso = TaskModel.fromJson({
        'id': 't2',
        'workspaceId': 'w1',
        'createdAt': date.toIso8601String(),
      });
      expect(fromIso.createdAt.toUtc(), date);
      expect(fromIso.priority, TaskPriority.normal);
      expect(fromIso.taskStatus, TaskStatus.assigned);

      final fromMissing = TaskModel.fromJson({});
      expect(fromMissing.id, '');
      expect(fromMissing.workspaceId, '');
      expect(fromMissing.creatorId, '');
    });

    test('toJson and copyWith preserve fields cleanly', () {
      final date = DateTime.utc(2026, 6, 15, 10, 30);
      final task = TaskModel(
        id: 't1',
        workspaceId: 'w1',
        title: 'Title',
        description: 'Desc',
        type: 'urgent',
        assigneeId: 'u2',
        workerId: 'u2',
        creatorId: 'u1',
        status: 'assigned',
        createdAt: date,
      );

      final updated = task.copyWith(status: 'completed');
      expect(updated.taskStatus, TaskStatus.completed);
      expect(updated.toJson()['status'], 'completed');
      expect(updated.toJson()['createdAt'], date.toIso8601String());
    });
  });

  group('AppNotificationModel', () {
    test('fromJson and copyWith handle isRead and Timestamp', () {
      final date = DateTime.utc(2026, 7, 1, 12, 0);
      final notif = AppNotificationModel.fromJson({
        'id': 'n1',
        'userId': 'u1',
        'workspaceId': 'w1',
        'title': 'مهمة جديدة',
        'body': 'تفاصيل',
        'type': 'task_assigned',
        'relatedId': 't1',
        'createdAt': Timestamp.fromDate(date),
      });

      expect(notif.notificationType, NotificationType.taskAssigned);
      expect(notif.isRead, isFalse);
      expect(notif.createdAt.toUtc(), date);

      final read = notif.copyWith(isRead: true);
      expect(read.isRead, isTrue);
      expect(read.toJson()['isRead'], isTrue);
    });
  });
}
