import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:teamtasks/data/converters/firestore_mappers.dart';
import 'package:teamtasks/data/services/firestore_batch_helper.dart';
import 'package:teamtasks/data/services/firestore_timeouts.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/models/notification_model.dart';

/// Handles Firestore persistence and read-state tracking for in-app notifications.
class NotificationRepository {
  NotificationRepository(this._firestore);

  final FirebaseFirestore _firestore;

  static const int defaultLimit = 100;

  Stream<List<AppNotificationModel>> watchNotifications(
    String userId, {
    int limit = defaultLimit,
  }) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        // Order on the server so the limit keeps the newest notifications
        // (needs the userId+createdAt index in firestore.indexes.json).
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) {
          final list = snap.docs.map((d) => d.toNotification()).toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return list;
        });
  }

  Future<void> markAsRead(String notificationId) async {
    if (notificationId.isEmpty) return;
    await _firestore.collection('notifications').doc(notificationId).update({
      'isRead': true,
    });
  }

  Future<void> markAllAsRead(String userId) async {
    final unreadSnap = await _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get()
        .withReadTimeout();
    // Firestore caps a batch at 500 writes, so commit in chunks.
    await FirestoreBatchHelper.runChunked(
      _firestore,
      unreadSnap.docs,
      (batch, doc) => batch.update(doc.reference, {'isRead': true}),
    );
  }

  /// Adds a task notification to [batch], so it is written together with the
  /// task change it describes: both land or neither does.
  void addTaskNotification(
    WriteBatch batch, {
    required String recipientId,
    required String workspaceId,
    required String title,
    required String body,
    required NotificationType type,
    required String taskId,
    Map<String, String>? params,
  }) {
    final docRef = _firestore.collection('notifications').doc();
    final notification = AppNotificationModel(
      id: docRef.id,
      userId: recipientId,
      workspaceId: workspaceId,
      title: title,
      body: body,
      type: type.value,
      relatedId: taskId,
      createdAt: DateTime.now(),
      params: params,
    );
    batch.set(docRef, notification.toJson());
  }
}
