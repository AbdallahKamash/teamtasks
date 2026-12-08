import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/rxdart.dart';
import 'package:teamtasks/data/repositories/notification_repository.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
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
  })? onSnapshotMetadata;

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
      unique.sort((x, y) => y.createdAt.compareTo(x.createdAt));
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

  Future<String> createTask(Map<String, dynamic> data) async {
    final docRef = _firestore.collection('tasks').doc();
    final taskWithId = {
      ...data,
      'id': docRef.id,
      'workerId': data['workerId'] ?? data['assigneeId'],
      'createdAt': DateTime.now().toIso8601String(),
    };
    await docRef.set(taskWithId);

    final assigneeId = data['assigneeId'] as String?;
    final creatorId = data['creatorId'] as String?;
    if (assigneeId != null && assigneeId != creatorId) {
      await _notifications.sendTaskNotification(
        recipientId: assigneeId,
        workspaceId: data['workspaceId'] as String,
        title: 'مهمة جديدة',
        body: 'تم إسناد مهمة جديدة لك: ${data['title']}',
        type: NotificationType.taskAssigned,
        taskId: docRef.id,
      );
    }

    return docRef.id;
  }

  Future<void> updateTask(String taskId, Map<String, dynamic> updates) async {
    await _firestore.collection('tasks').doc(taskId).update(updates);
  }

  Future<void> submitTaskForReview({
    required TaskModel task,
    required String reviewerId,
    String reviewerRoleId = '',
  }) async {
    await updateTask(task.id, {
      'status': TaskStatus.submittedForReview.value,
      'assigneeId': reviewerId,
      'workerId': task.workerId ?? task.assigneeId,
      'meta': {
        ...?task.meta,
        'lastSubmittedAt': DateTime.now().toIso8601String(),
        'reviewerRoleId': reviewerRoleId,
      },
    });

    if (reviewerId != task.workerId) {
      await _notifications.sendTaskNotification(
        recipientId: reviewerId,
        workspaceId: task.workspaceId,
        title: 'مراجعة مهمة',
        body: 'قام أحدهم بتسليم مهمة للمراجعة: ${task.title}',
        type: NotificationType.taskSubmitted,
        taskId: task.id,
      );
    }
  }

  Future<void> approveTask({required TaskModel task}) async {
    await updateTask(task.id, {
      'status': TaskStatus.completed.value,
      'meta': {...?task.meta, 'completedAt': DateTime.now().toIso8601String()},
    });

    if (task.creatorId.isNotEmpty) {
      await _notifications.sendTaskNotification(
        recipientId: task.creatorId,
        workspaceId: task.workspaceId,
        title: 'اكتمال مهمة',
        body: 'تم الانتهاء من المهمة: ${task.title}',
        type: NotificationType.taskApproved,
        taskId: task.id,
      );
    }
  }

  /// Rejects a submitted task and returns it to its worker (or creator fallback).
  Future<void> rejectTask({
    required TaskModel task,
    required String reason,
    String? returnAssigneeId,
  }) async {
    final targetId = returnAssigneeId ?? task.workerId ?? task.creatorId;
    await updateTask(task.id, {
      'status': TaskStatus.rejected.value,
      'assigneeId': targetId,
      'meta': {
        ...?task.meta,
        'rejectedAt': DateTime.now().toIso8601String(),
        'rejectionReason': reason.trim(),
      },
    });

    if (targetId.isNotEmpty) {
      final reasonSuffix = reason.trim().isEmpty
          ? ''
          : '. السبب: ${reason.trim()}';
      await _notifications.sendTaskNotification(
        recipientId: targetId,
        workspaceId: task.workspaceId,
        title: 'مهمة مرفوضة',
        body: 'تم رفض تسليم المهمة: ${task.title}$reasonSuffix',
        type: NotificationType.taskRejected,
        taskId: task.id,
      );
    }
  }

  Future<void> deleteTask(String taskId) async {
    await _firestore.collection('tasks').doc(taskId).delete();
  }
}
