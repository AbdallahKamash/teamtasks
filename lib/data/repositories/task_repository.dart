import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/rxdart.dart';
import 'package:teamtasks/data/repositories/notification_repository.dart';
import 'package:teamtasks/data/services/firestore_write.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/models/task_model.dart';

/// Handles task CRUD, real-time queries, and review lifecycle transitions.
class TaskRepository {
  TaskRepository(
    this._firestore,
    this._notifications, {
    this.onSnapshotMetadata,
  });

  final FirebaseFirestore _firestore;
  final NotificationRepository _notifications;
  final void Function({
    required bool isFromCache,
    required bool hasPendingWrites,
  })?
  onSnapshotMetadata;

  static const Duration _readTimeout = Duration(seconds: 12);

  Stream<List<TaskModel>> watchAssignedTasks(
    String workspaceId,
    String userId,
  ) {
    return _firestore
        .collection('tasks')
        .where('workspaceId', isEqualTo: workspaceId)
        .where('assigneeId', isEqualTo: userId)
        .snapshots(includeMetadataChanges: onSnapshotMetadata != null)
        .map((snap) {
          onSnapshotMetadata?.call(
            isFromCache: snap.metadata.isFromCache,
            hasPendingWrites: snap.metadata.hasPendingWrites,
          );
          return snap.docs
              .map((d) => TaskModel.fromJson({...d.data(), 'id': d.id}))
              .toList();
        });
  }

  Stream<List<TaskModel>> watchCreatedTasks(
    String workspaceId,
    String creatorId,
  ) {
    return _firestore
        .collection('tasks')
        .where('workspaceId', isEqualTo: workspaceId)
        .where('creatorId', isEqualTo: creatorId)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((d) => TaskModel.fromJson({...d.data(), 'id': d.id}))
              .toList(),
        );
  }

  Stream<List<TaskModel>> watchTaskHistory(String workspaceId, String userId) {
    final assigned = _firestore
        .collection('tasks')
        .where('workspaceId', isEqualTo: workspaceId)
        .where('assigneeId', isEqualTo: userId)
        .where('status', isEqualTo: TaskStatus.completed.value)
        .snapshots();

    final created = _firestore
        .collection('tasks')
        .where('workspaceId', isEqualTo: workspaceId)
        .where('creatorId', isEqualTo: userId)
        .where('status', isEqualTo: TaskStatus.completed.value)
        .snapshots();

    return Rx.combineLatest2(assigned, created, (
      QuerySnapshot<Map<String, dynamic>> a,
      QuerySnapshot<Map<String, dynamic>> b,
    ) {
      final seen = <String>{};
      final unique = <TaskModel>[];
      for (final d in [...a.docs, ...b.docs]) {
        if (seen.add(d.id)) {
          unique.add(TaskModel.fromJson({...d.data(), 'id': d.id}));
        }
      }
      unique.sort(TaskModel.newestFirst);
      return unique;
    });
  }

  Stream<TaskModel?> watchTask(String taskId) {
    return _firestore.collection('tasks').doc(taskId).snapshots().map((doc) {
      final data = doc.data();
      if (!doc.exists || data == null) return null;
      return TaskModel.fromJson({...data, 'id': doc.id});
    });
  }

  Future<TaskModel?> getTaskById(String taskId) async {
    final doc = await _firestore
        .collection('tasks')
        .doc(taskId)
        .get()
        .timeout(_readTimeout);
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return TaskModel.fromJson({...data, 'id': doc.id});
  }

  AppLocalizations _l10n(AppLocalizations? l10n) =>
      l10n ?? lookupAppLocalizations(const Locale('ar'));

  Future<String> createTask(
    Map<String, dynamic> data, {
    AppLocalizations? l10n,
  }) async {
    final t = _l10n(l10n);
    final docRef = _firestore.collection('tasks').doc();
    final taskWithId = {
      ...data,
      'id': docRef.id,
      'workerId': data['workerId'] ?? data['assigneeId'],
      'createdAt': DateTime.now().toIso8601String(),
    };
    final assigneeId = data['assigneeId'] as String?;
    final creatorId = data['creatorId'] as String?;
    final taskTitle = (data['title'] as String?) ?? '';
    // One batch: the task and its notification are written atomically.
    final batch = _firestore.batch()..set(docRef, taskWithId);
    if (assigneeId != null && assigneeId != creatorId) {
      _notifications.addTaskNotification(
        batch,
        recipientId: assigneeId,
        workspaceId: data['workspaceId'] as String,
        title: t.notifTaskAssignedTitle,
        body: t.notifTaskAssignedBody(taskTitle),
        type: NotificationType.taskAssigned,
        taskId: docRef.id,
      );
    }
    await awaitLocalCommit(batch.commit());

    return docRef.id;
  }

  Future<void> updateTask(String taskId, Map<String, dynamic> updates) async {
    await awaitLocalCommit(_updateTaskWrite(taskId, updates));
  }

  Future<void> _updateTaskWrite(String taskId, Map<String, dynamic> updates) =>
      _firestore.collection('tasks').doc(taskId).update(updates);

  // Status updates write individual `meta.<field>` paths, never the whole
  // `meta` map: replacing the map from a possibly stale TaskModel would wipe
  // fields someone else wrote meanwhile.

  /// Fields changed when a worker submits a task to [reviewerId].
  static Map<String, dynamic> submitUpdate({
    required String? workerId,
    required String reviewerId,
    required String reviewerRoleId,
    required DateTime now,
  }) => {
    'status': TaskStatus.submittedForReview.value,
    'assigneeId': reviewerId,
    'workerId': workerId,
    'meta.lastSubmittedAt': now.toIso8601String(),
    'meta.reviewerRoleId': reviewerRoleId,
  };

  /// Fields changed when a task is approved (or completed directly).
  static Map<String, dynamic> approveUpdate({required DateTime now}) => {
    'status': TaskStatus.completed.value,
    'meta.completedAt': now.toIso8601String(),
  };

  /// Fields changed when a task is rejected and returned to [returnTo].
  static Map<String, dynamic> rejectUpdate({
    required String returnTo,
    required String reason,
    required DateTime now,
  }) => {
    'status': TaskStatus.rejected.value,
    'assigneeId': returnTo,
    'meta.rejectedAt': now.toIso8601String(),
    'meta.rejectionReason': reason.trim(),
  };

  /// Applies [update] to [taskId] and, when [notify] is set, adds the
  /// notification to the same batch so both land together.
  Future<void> _commitTransition(
    String taskId,
    Map<String, dynamic> update, {
    void Function(WriteBatch batch)? notify,
  }) {
    final batch = _firestore.batch()
      ..update(_firestore.collection('tasks').doc(taskId), update);
    notify?.call(batch);
    return awaitLocalCommit(batch.commit());
  }

  Future<void> submitTaskForReview({
    required TaskModel task,
    required String reviewerId,
    String reviewerRoleId = '',
    AppLocalizations? l10n,
  }) async {
    final t = _l10n(l10n);
    final workerId = task.workerId ?? task.assigneeId;
    await _commitTransition(
      task.id,
      submitUpdate(
        workerId: workerId,
        reviewerId: reviewerId,
        reviewerRoleId: reviewerRoleId,
        now: DateTime.now(),
      ),
      notify: reviewerId == task.workerId
          ? null
          : (batch) => _notifications.addTaskNotification(
              batch,
              recipientId: reviewerId,
              workspaceId: task.workspaceId,
              title: t.notifTaskSubmittedTitle,
              body: t.notifTaskSubmittedBody(task.title),
              type: NotificationType.taskSubmitted,
              taskId: task.id,
            ),
    );
  }

  Future<void> approveTask({
    required TaskModel task,
    AppLocalizations? l10n,
  }) async {
    final t = _l10n(l10n);
    await _commitTransition(
      task.id,
      approveUpdate(now: DateTime.now()),
      notify: task.creatorId.isEmpty
          ? null
          : (batch) => _notifications.addTaskNotification(
              batch,
              recipientId: task.creatorId,
              workspaceId: task.workspaceId,
              title: t.notifTaskApprovedTitle,
              body: t.notifTaskApprovedBody(task.title),
              type: NotificationType.taskApproved,
              taskId: task.id,
            ),
    );
  }

  /// Rejects a submitted task and returns it to its worker (or creator fallback).
  Future<void> rejectTask({
    required TaskModel task,
    required String reason,
    String? returnAssigneeId,
    AppLocalizations? l10n,
  }) async {
    final t = _l10n(l10n);
    final targetId = returnAssigneeId ?? task.workerId ?? task.creatorId;
    final trimmedReason = reason.trim();
    await _commitTransition(
      task.id,
      rejectUpdate(
        returnTo: targetId,
        reason: trimmedReason,
        now: DateTime.now(),
      ),
      notify: targetId.isEmpty
          ? null
          : (batch) => _notifications.addTaskNotification(
              batch,
              recipientId: targetId,
              workspaceId: task.workspaceId,
              title: t.notifTaskRejectedTitle,
              body: trimmedReason.isEmpty
                  ? t.notifTaskRejectedBody(task.title)
                  : t.notifTaskRejectedBodyWithReason(
                      task.title,
                      trimmedReason,
                    ),
              type: NotificationType.taskRejected,
              taskId: task.id,
            ),
    );
  }

  Future<void> deleteTask(String taskId) async {
    await awaitLocalCommit(_firestore.collection('tasks').doc(taskId).delete());
  }
}
