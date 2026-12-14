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

  group('AppNotificationModel params', () {
    test('round-trips params and omits them when absent', () {
      final withParams = AppNotificationModel.fromJson({
        'id': 'n1',
        'userId': 'dev',
        'workspaceId': 'w1',
        'type': 'task_rejected',
        'params': {'taskTitle': 'Fix login', 'reason': 'Spacing', 'odd': 3},
      });
      // Non-string values are dropped.
      expect(withParams.params, {
        'taskTitle': 'Fix login',
        'reason': 'Spacing',
      });
      expect(withParams.toJson()['params'], withParams.params);

      final without = AppNotificationModel.fromJson({
        'id': 'n2',
        'type': 'info',
      });
      expect(without.params, isNull);
      // The rules reject a null params field, so it must not be written.
      expect(without.toJson().containsKey('params'), isFalse);
    });
  });

  group('TaskModel', () {
    test('missing or invalid createdAt becomes null, not "now"', () {
      Map<String, dynamic> json(Object? createdAt) => {
        'id': 't1',
        'workspaceId': 'w1',
        'title': 'x',
        'createdAt': createdAt,
      };
      expect(TaskModel.fromJson(json(null)).createdAt, isNull);
      expect(TaskModel.fromJson(json('not a date')).createdAt, isNull);
      expect(TaskModel.fromJson(json(null)).toJson()['createdAt'], isNull);
      expect(
        TaskModel.fromJson(json('2026-03-01T10:00:00.000')).createdAt,
        DateTime(2026, 3, 1, 10),
      );
    });

    test('newestFirst sorts by createdAt and puts undated tasks last', () {
      TaskModel t(String id, DateTime? at) => TaskModel.fromJson({
        'id': id,
        'workspaceId': 'w1',
        'title': id,
        'createdAt': at?.toIso8601String(),
      });
      final sorted = [
        t('undated', null),
        t('old', DateTime(2026)),
        t('new', DateTime(2026, 6)),
      ]..sort(TaskModel.newestFirst);
      expect(sorted.map((x) => x.id), ['new', 'old', 'undated']);
    });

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

      expect(fromTimestamp.createdAt?.toUtc(), date);
      expect(fromTimestamp.priority, TaskPriority.veryUrgent);
      expect(fromTimestamp.taskStatus, TaskStatus.underReview);
      expect(fromTimestamp.meta?['rejectionReason'], 'غير مكتملة');

      final fromIso = TaskModel.fromJson({
        'id': 't2',
        'workspaceId': 'w1',
        'createdAt': date.toIso8601String(),
      });
      expect(fromIso.createdAt?.toUtc(), date);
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
      final date = DateTime.utc(2026, 7, 1, 12);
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
