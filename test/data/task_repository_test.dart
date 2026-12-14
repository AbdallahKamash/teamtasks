import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/repositories/notification_repository.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/domain/models/task_draft.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/models/task_model.dart';

void main() {
  late FakeFirebaseFirestore db;
  late TaskRepository repo;

  setUp(() {
    db = FakeFirebaseFirestore();
    repo = TaskRepository(db, NotificationRepository(db));
  });

  TaskDraft newTask({String assigneeId = 'dev'}) => TaskDraft(
    workspaceId: 'w1',
    title: 'Fix login',
    description: '',
    priority: TaskPriority.normal,
    assigneeId: assigneeId,
    workerId: assigneeId,
    creatorId: 'lead',
  );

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
      expect(note.data()['type'], 'task_assigned');
      expect(note.data()['params'], {'taskTitle': 'Fix login'});
    });

    test('does not notify you about a task you assigned to yourself', () async {
      await repo.createTask(newTask(assigneeId: 'lead'));
      expect((await db.collection('notifications').get()).docs, isEmpty);
    });
  });

  // Note: FakeFirebaseFirestore merges nested maps on update(), while real
  // Firestore replaces the whole field. Tests about preserving meta fields
  // therefore check the update payloads, not the stored result.
  group('transition updates touch meta fields, never the whole map', () {
    final now = DateTime(2026, 3, 1, 9);

    void expectFieldLevelMeta(Map<String, dynamic> update) {
      expect(update.containsKey('meta'), isFalse, reason: 'would replace meta');
      expect(update.keys.where((k) => k.startsWith('meta.')), isNotEmpty);
    }

    test('submit', () {
      final u = TaskRepository.submitUpdate(
        workerId: 'dev',
        reviewerId: 'lead',
        reviewerRoleId: 'r_lead',
        now: now,
      );
      expectFieldLevelMeta(u);
      expect(u['status'], 'submitted_for_review');
      expect(u['assigneeId'], 'lead');
      expect(u['meta.reviewerRoleId'], 'r_lead');
      expect(u['meta.lastSubmittedAt'], now.toIso8601String());
    });

    test('approve', () {
      final u = TaskRepository.approveUpdate(now: now);
      expectFieldLevelMeta(u);
      expect(u['status'], 'completed');
      expect(u['meta.completedAt'], now.toIso8601String());
    });

    test('reject', () {
      final u = TaskRepository.rejectUpdate(
        returnTo: 'dev',
        reason: '  Spacing  ',
        now: now,
      );
      expectFieldLevelMeta(u);
      expect(u['status'], 'rejected');
      expect(u['assigneeId'], 'dev');
      expect(u['meta.rejectionReason'], 'Spacing');
    });
  });

  group('review transitions write the task and notification together', () {
    final task = TaskModel(
      id: 't1',
      workspaceId: 'w1',
      title: 'Fix login',
      description: '',
      type: 'normal',
      assigneeId: 'dev',
      workerId: 'dev',
      creatorId: 'lead',
      status: 'assigned',
      createdAt: DateTime(2026),
    );

    setUp(() => db.collection('tasks').doc('t1').set(task.toJson()));

    Future<Map<String, dynamic>> stored() async =>
        (await db.collection('tasks').doc('t1').get()).data()!;

    test('submit', () async {
      await repo.submitTaskForReview(
        task: task,
        reviewerId: 'lead',
        reviewerRoleId: 'r_lead',
      );
      expect((await stored())['status'], 'submitted_for_review');
      final notes = await db.collection('notifications').get();
      expect(notes.docs.single.data()['userId'], 'lead');
    });

    test('approve', () async {
      await repo.approveTask(
        task: task.copyWith(status: 'submitted_for_review'),
      );
      expect((await stored())['status'], 'completed');
      final notes = await db.collection('notifications').get();
      expect(notes.docs.single.data()['userId'], 'lead');
    });

    test('reject', () async {
      await repo.rejectTask(
        task: task.copyWith(status: 'submitted_for_review', assigneeId: 'lead'),
        reason: 'Spacing',
      );
      final data = await stored();
      expect(data['status'], 'rejected');
      expect(data['assigneeId'], 'dev');
      final notes = await db.collection('notifications').get();
      expect(notes.docs.single.data()['userId'], 'dev');
      expect(notes.docs.single.data()['params'], {
        'taskTitle': 'Fix login',
        'reason': 'Spacing',
      });
    });
  });

  test(
    'a very long rejection reason is shortened in the notification only',
    () async {
      final task = TaskModel(
        id: 't2',
        workspaceId: 'w1',
        title: 'Fix login',
        description: '',
        type: 'normal',
        assigneeId: 'lead',
        workerId: 'dev',
        creatorId: 'lead',
        status: 'submitted_for_review',
        createdAt: DateTime(2026),
      );
      await db.collection('tasks').doc('t2').set(task.toJson());
      final reason = 'x' * 2000;

      await repo.rejectTask(task: task, reason: reason);

      final stored = (await db.collection('tasks').doc('t2').get()).data()!;
      expect((stored['meta'] as Map)['rejectionReason'], reason);
      final note = (await db.collection('notifications').get()).docs.single;
      final noteReason = (note.data()['params'] as Map)['reason'] as String;
      expect(noteReason.length, lessThanOrEqualTo(501));
      expect((note.data()['body'] as String).length, lessThan(1000));
    },
  );
}
