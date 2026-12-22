import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/data/converters/notification_converter.dart';
import 'package:teamtasks/data/repositories/activity_repository.dart';
import 'package:teamtasks/data/services/firestore_timeouts.dart';
import 'package:teamtasks/data/services/firestore_write.dart';
import 'package:teamtasks/domain/models/notification_model.dart';
import 'package:teamtasks/domain/models/task_enums.dart';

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
        .map(
          (snap) =>
              mapDocs(snap.docs, notificationFromFirestore)
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
        )
        .distinctByValue();
  }

  Future<void> markAsRead(String notificationId) async {
    if (notificationId.isEmpty) return;
    await awaitLocalCommit(
      _firestore.collection('notifications').doc(notificationId).update({
        'isRead': true,
      }),
      operation: 'notification.markRead',
    );
  }

  Future<void> markAllAsRead(String userId) async {
    final unreadSnap = await _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get()
        .withReadTimeout();
    // Firestore caps a batch at 500 writes, so commit in chunks.
    await commitInChunks(_firestore, [
      for (final doc in unreadSnap.docs)
        (batch) => batch.update(doc.reference, {'isRead': true}),
    ], operation: 'notification.markAllRead');
  }

  /// Tells [recipients] about something [actor] did to a task.
  ///
  /// Best effort: it never throws, because by now the task change itself has
  /// succeeded. A failure is only logged. The actor and anyone who is not
  /// currently a member are skipped. Each notification is its own write, so
  /// one refused recipient does not cost the others theirs.
  Future<void> notifyAboutTask({
    required TaskActor actor,
    required Iterable<String?> recipients,
    required String title,
    required String body,
    required NotificationType type,
    required String taskId,
    Map<String, String>? params,
  }) async {
    final uids = {
      for (final uid in recipients)
        if (uid != null && uid != actor.uid && actor.memberIds.contains(uid))
          uid,
    };
    await Future.wait([
      for (final uid in uids)
        _send(
          AppNotificationModel(
            id: _firestore.collection('notifications').doc().id,
            userId: uid,
            workspaceId: actor.workspaceId,
            title: title,
            body: body,
            type: type.value,
            relatedId: taskId,
            createdAt: DateTime.now(),
            params: params,
          ),
        ),
    ]);
  }

  Future<void> _send(AppNotificationModel notification) async {
    void log(Object error, StackTrace _) =>
        debugPrint('Notification ${notification.type} not sent: $error');
    try {
      await awaitLocalCommit(
        _firestore
            .collection('notifications')
            .doc(notification.id)
            .set(notificationToFirestore(notification)),
        // Not the default handler, which may report the failure to the user.
        onLateError: log,
      );
    } on Object catch (error, stackTrace) {
      log(error, stackTrace);
    }
  }
}
