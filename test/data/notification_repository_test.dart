import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/repositories/activity_repository.dart';
import 'package:teamtasks/data/repositories/notification_repository.dart';
import 'package:teamtasks/domain/models/task_enums.dart';

void main() {
  test(
    'markAllAsRead marks every unread notification, even past 500',
    () async {
      // Firestore caps a batch at 500 writes. The fake does not enforce that
      // limit, so this checks the outcome; the chunking itself is
      // FirestoreBatchHelper's job.
      final db = FakeFirebaseFirestore();
      for (var i = 0; i < 620; i++) {
        await db.collection('notifications').doc('n$i').set({
          'id': 'n$i',
          'userId': 'sam',
          'workspaceId': 'w1',
          'isRead': false,
        });
      }
      await db.collection('notifications').doc('other').set({
        'id': 'other',
        'userId': 'alex',
        'isRead': false,
      });

      await NotificationRepository(db).markAllAsRead('sam');

      final unread = await db
          .collection('notifications')
          .where('isRead', isEqualTo: false)
          .get();
      expect(unread.docs.map((d) => d.id), ['other']);
    },
  );

  test('only current members other than the actor are notified', () async {
    final db = FakeFirebaseFirestore();
    await NotificationRepository(db).notifyAboutTask(
      actor: const TaskActor(
        uid: 'lead',
        name: 'Lea',
        workspaceId: 'w1',
        memberIds: {'lead', 'dev'},
      ),
      recipients: ['dev', 'dev', 'lead', 'left', null],
      title: 'Task completed',
      body: 'Fix login',
      type: NotificationType.taskApproved,
      taskId: 't1',
    );

    final doc = (await db.collection('notifications').get()).docs.single;
    expect(doc.data(), {
      'id': doc.id,
      'userId': 'dev',
      'workspaceId': 'w1',
      'title': 'Task completed',
      'body': 'Fix login',
      'type': 'task_approved',
      'relatedId': 't1',
      'createdAt': isNotNull,
      'isRead': false,
    });
  });
}
