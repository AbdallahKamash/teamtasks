import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/repositories/notification_repository.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';

void main() {
  late FakeFirebaseFirestore db;
  late TaskRepository repo;

  setUp(() {
    db = FakeFirebaseFirestore();
    repo = TaskRepository(db, NotificationRepository(db));
  });

  Map<String, dynamic> newTask({String assigneeId = 'dev'}) => {
    'workspaceId': 'w1',
    'title': 'Fix login',
    'description': '',
    'type': 'normal',
    'assigneeId': assigneeId,
    'workerId': assigneeId,
    'creatorId': 'lead',
    'status': 'assigned',
  };

  group('createTask', () {
    test('stores the task and notifies the assignee', () async {
      final id = await repo.createTask(newTask());

      final task = await db.collection('tasks').doc(id).get();
      expect(task.data()?['id'], id);
      expect(task.data()?['title'], 'Fix login');

      final notes = await db.collection('notifications').get();
      expect(notes.docs, hasLength(1));
      final note = notes.docs.single;
      expect(note.data()['userId'], 'dev');
      expect(note.data()['relatedId'], id);
      expect(note.data()['id'], note.id);
    });

    test('does not notify you about a task you assigned to yourself', () async {
      await repo.createTask(newTask(assigneeId: 'lead'));
      expect((await db.collection('notifications').get()).docs, isEmpty);
    });
  });
}
