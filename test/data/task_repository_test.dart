import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/repositories/activity_repository.dart';
import 'package:teamtasks/data/repositories/notification_repository.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/task_draft.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';

void main() {
  late FakeFirebaseFirestore db;
  late TaskRepository repo;

  setUp(() {
    db = FakeFirebaseFirestore();
    repo = TaskRepository(db, NotificationRepository(db));
  });

  TaskActor actor(
    String uid, {
    Set<String> members = const {'dev', 'lead', 'boss'},
  }) => TaskActor(uid: uid, name: uid, workspaceId: 'w1', memberIds: members);

  TaskModel taskWith({
    String status = 'assigned',
    String? assigneeId = 'dev',
    String? workerId = 'dev',
    String creatorId = 'boss',
    Map<String, dynamic>? meta,
  }) => TaskModel(
    id: 't1',
    workspaceId: 'w1',
    title: 'Fix login',
    description: '',
    type: 'normal',
    assigneeId: assigneeId,
    workerId: workerId,
    creatorId: creatorId,
    status: status,
    createdAt: DateTime(2026),
    meta: meta,
  );

  Future<TaskModel> store(TaskModel task) async {
    await db
        .collection('tasks')
        .doc(task.id)
        .set(
          {
            ...task.toJson(),
            // As documents of the current production build: no v2 fields.
          }..removeWhere((key, _) => key == 'updatedAt' || key == 'dueAt'),
        );
    return task;
  }

  Future<Map<String, dynamic>> stored([String id = 't1']) async =>
      (await db.collection('tasks').doc(id).get()).data()!;

  Future<List<Map<String, dynamic>>> activity([String id = 't1']) async => [
    for (final doc in (await db.collection('tasks/$id/activity').get()).docs)
      doc.data(),
  ];

  /// Notifications are sent after the action has returned.
  Future<List<Map<String, dynamic>>> notifications() async {
    await pumpEventQueue();
    return [
      for (final doc in (await db.collection('notifications').get()).docs)
        doc.data(),
    ];
  }

  group('createTask', () {
    TaskDraft newTask({String assigneeId = 'dev', DateTime? dueAt}) =>
        TaskDraft(
          workspaceId: 'w1',
          title: 'Fix login',
          description: '',
          priority: TaskPriority.normal,
          assigneeId: assigneeId,
          workerId: assigneeId,
          creatorId: 'lead',
          dueAt: dueAt,
        );

    test('stores the task, its history and tells the assignee', () async {
      final id = await repo.createTask(
        newTask(dueAt: DateTime.utc(2026, 5)),
        actor: actor('lead'),
      );

      final task = await stored(id);
      expect(task['id'], id);
      expect(task['title'], 'Fix login');
      // Installed app versions parse createdAt as a string.
      expect(task['createdAt'], allOf(isA<String>(), endsWith('Z')));
      expect(task['updatedAt'], isA<Timestamp>());
      expect(task['dueAt'], Timestamp.fromDate(DateTime.utc(2026, 5)));

      final entry = (await activity(id)).single;
      expect(entry['type'], 'created');
      expect(entry['authorId'], 'lead');
      expect(entry['body'], '');

      final note = (await notifications()).single;
      expect(note['userId'], 'dev');
      expect(note['relatedId'], id);
      expect(note['type'], 'task_assigned');
      expect(note['params'], {'taskTitle': 'Fix login'});
    });

    test('does not notify you about a task you gave yourself', () async {
      await repo.createTask(newTask(assigneeId: 'lead'), actor: actor('lead'));
      expect(await notifications(), isEmpty);
    });

    test('refuses an actor from another workspace', () async {
      const outsider = TaskActor(
        uid: 'lead',
        name: 'lead',
        workspaceId: 'w2',
        memberIds: {'lead'},
      );
      await expectLater(
        repo.createTask(newTask(), actor: outsider),
        throwsArgumentError,
      );
    });
  });

  // Note: FakeFirebaseFirestore enforces no rules and merges nested maps on
  // update(), while real Firestore replaces the whole field. These tests
  // therefore check the payloads against the field lists in firestore.rules.
  group('transitions write only the fields the rules accept', () {
    final now = DateTime.utc(2026, 3, 1, 9);
    const metaKeys = {
      'meta.lastSubmittedAt',
      'meta.reviewerRoleId',
      'meta.completedAt',
      'meta.rejectedAt',
      'meta.rejectionReason',
      'meta.reassignedAt',
      'meta.approvedBy',
    };

    void expectFields(Map<String, dynamic> update, Set<String> topLevel) {
      final isMeta = update.keys.where((k) => k.startsWith('meta.')).toSet();
      expect(update.keys.toSet().difference(isMeta), topLevel);
      expect(metaKeys, containsAll(isMeta));
    }

    test('submit', () {
      final u = TaskRepository.submitUpdate(
        workerId: 'dev',
        reviewerId: 'lead',
        reviewerRoleId: 'r_lead',
        now: now,
      );
      expectFields(u, {'status', 'assigneeId', 'workerId'});
      expect(u['status'], 'submitted_for_review');
      expect(u['assigneeId'], 'lead');
      expect(u['workerId'], 'dev');
      expect(u['meta.lastSubmittedAt'], '2026-03-01T09:00:00.000Z');
    });

    test('complete does not claim an approver', () {
      final u = TaskRepository.completeUpdate(now: now);
      expectFields(u, {'status'});
      expect(u, isNot(contains('meta.approvedBy')));
    });

    test('approve leaves assignee and worker alone', () {
      final u = TaskRepository.approveUpdate(approverId: 'lead', now: now);
      expectFields(u, {'status'});
      expect(u['status'], 'completed');
      expect(u['meta.approvedBy'], 'lead');
      expect(u['meta.completedAt'], '2026-03-01T09:00:00.000Z');
    });

    test('undo touches only what the approval added', () {
      final u = TaskRepository.undoApprovalUpdate();
      expect(u.keys, {'status', 'meta.approvedBy', 'meta.completedAt'});
      expect(u['status'], 'submitted_for_review');
    });

    test('reject leaves the worker alone', () {
      final u = TaskRepository.rejectUpdate(
        returnTo: 'dev',
        reason: '  Spacing  ',
        now: now,
      );
      expectFields(u, {'status', 'assigneeId'});
      expect(u['meta.rejectionReason'], 'Spacing');
    });
  });

  group('submit', () {
    test(
      'keeps the worker, clears the old reason, tells the reviewer',
      () async {
        final task = await store(
          taskWith(
            status: 'rejected',
            meta: {'rejectionReason': 'Spacing', 'rejectedAt': 'x'},
          ),
        );
        await repo.submitTaskForReview(
          task: task,
          reviewerId: 'lead',
          reviewerRoleId: 'r_lead',
          actor: actor('dev'),
        );

        final data = await stored();
        expect(data['status'], 'submitted_for_review');
        expect(data['assigneeId'], 'lead');
        expect(data['workerId'], 'dev');
        expect(data['updatedAt'], isA<Timestamp>());
        expect(data['meta'], isNot(contains('rejectionReason')));
        expect((data['meta'] as Map)['rejectedAt'], 'x');
        expect((await activity()).single['type'], 'submitted');
        final note = (await notifications()).single;
        expect(note['userId'], 'lead');
        expect(note['type'], 'task_submitted');
      },
    );

    test('makes whoever hands it in the worker', () async {
      // A rejected task given to somebody else by an older app version still
      // names the first worker. The rules require the caller.
      final task = await store(
        taskWith(status: 'rejected', assigneeId: 'lead'),
      );
      await repo.submitTaskForReview(
        task: task,
        reviewerId: 'boss',
        actor: actor('lead'),
      );
      expect((await stored())['workerId'], 'lead');
    });
  });

  group('approve', () {
    TaskModel inReview() => taskWith(
      status: 'under_review',
      assigneeId: 'lead',
      meta: {'rejectionReason': 'Old'},
    );

    test('completes the task and tells the worker and the creator', () async {
      final task = await store(inReview());
      await repo.approveTask(task: task, actor: actor('lead'));

      final data = await stored();
      expect(data['status'], 'completed');
      expect(data['workerId'], 'dev');
      expect(data['assigneeId'], 'lead');
      expect((data['meta'] as Map)['approvedBy'], 'lead');
      expect(data['meta'], isNot(contains('rejectionReason')));
      expect((await activity()).single['type'], 'approved');
      expect((await notifications()).map((n) => n['userId']).toSet(), {
        'dev',
        'boss',
      });
    });

    test(
      'succeeds when the creator has left, without notifying them',
      () async {
        final task = await store(inReview());
        await repo.approveTask(
          task: task,
          actor: actor('lead', members: {'dev', 'lead'}),
        );
        expect((await stored())['status'], 'completed');
        expect((await notifications()).map((n) => n['userId']), ['dev']);
      },
    );

    test('succeeds even when notifications cannot be written', () async {
      // Notifications go to a database that refuses every write.
      final refusing = FakeFirebaseFirestore(
        securityRules: 'service cloud.firestore { }',
      );
      final failing = TaskRepository(db, NotificationRepository(refusing));
      final task = await store(inReview());
      await failing.approveTask(task: task, actor: actor('lead'));
      await pumpEventQueue();
      expect((await stored())['status'], 'completed');
    });

    test('undo returns the task to the approver', () async {
      final task = await store(inReview());
      final approval = await repo.approveTask(task: task, actor: actor('lead'));

      expect(await repo.undoApproval(approval), isTrue);

      final data = await stored();
      expect(data['status'], 'submitted_for_review');
      expect(data['assigneeId'], 'lead');
      expect(data['workerId'], 'dev');
      expect(data['meta'], isNot(contains('approvedBy')));
      expect(data['meta'], isNot(contains('completedAt')));
      // Twice does nothing.
      expect(await repo.undoApproval(approval), isFalse);
    });

    test('undo leaves a task alone that has moved on', () async {
      final task = await store(inReview());
      final approval = await repo.approveTask(task: task, actor: actor('lead'));
      await repo.reassignTask(
        task: task.copyWith(status: 'completed'),
        newAssigneeId: 'dev',
        actor: actor('boss'),
      );
      expect(await repo.undoApproval(approval), isFalse);
      expect((await stored())['status'], 'assigned');
    });
  });

  test('completeTask records the worker and tells the creator', () async {
    final task = await store(taskWith());
    await repo.completeTask(task: task, actor: actor('dev'));
    final data = await stored();
    expect(data['status'], 'completed');
    expect(data['meta'], isNot(contains('approvedBy')));
    expect((await activity()).single['authorId'], 'dev');
    expect((await notifications()).single['userId'], 'boss');
  });

  group('reject', () {
    TaskModel inReview() =>
        taskWith(status: 'submitted_for_review', assigneeId: 'lead');

    test('returns the task to its worker with the reason', () async {
      final task = await store(inReview());
      await repo.rejectTask(
        task: task,
        reason: 'Spacing',
        actor: actor('lead'),
      );
      final data = await stored();
      expect(data['status'], 'rejected');
      expect(data['assigneeId'], 'dev');
      expect(data['workerId'], 'dev');
      final entry = (await activity()).single;
      expect(entry['type'], 'rejected');
      expect(entry['body'], 'Spacing');
      final note = (await notifications()).single;
      expect(note['userId'], 'dev');
      expect(note['params'], {'taskTitle': 'Fix login', 'reason': 'Spacing'});
    });

    test('returns it to nobody when the worker has left', () async {
      final task = await store(inReview());
      await repo.rejectTask(
        task: task,
        reason: 'Spacing',
        actor: actor('lead', members: {'lead', 'boss'}),
      );
      final data = await stored();
      expect(data['status'], 'rejected');
      expect(data['assigneeId'], isNull);
      expect(data['workerId'], 'dev');
      expect((await notifications()).single['userId'], 'boss');
    });

    test('shortens a very long reason except on the task itself', () async {
      final task = await store(inReview());
      final reason = 'x' * 3000;
      await repo.rejectTask(task: task, reason: reason, actor: actor('lead'));

      expect(((await stored())['meta'] as Map)['rejectionReason'], reason);
      expect((await activity()).single['body'], hasLength(2000));
      final note = (await notifications()).single;
      expect((note['params'] as Map)['reason'], hasLength(500));
      expect((note['body'] as String).length, lessThan(1000));
    });
  });

  test('reassign starts over with the new person', () async {
    final task = await store(
      taskWith(status: 'completed', meta: {'approvedBy': 'lead'}),
    );
    await repo.reassignTask(
      task: task,
      newAssigneeId: 'lead',
      actor: actor('boss'),
    );
    final data = await stored();
    expect(data['status'], 'assigned');
    expect(data['assigneeId'], 'lead');
    expect(data['workerId'], 'lead');
    expect(data['meta'], isNot(contains('approvedBy')));
    expect((await activity()).single['type'], 'reassigned');
  });

  group('editTask', () {
    TaskDraft edit(
      TaskModel original, {
      String title = 'New title',
      String? assigneeId,
    }) => TaskDraft.edit(
      original: original,
      title: title,
      description: original.description,
      priority: original.priority,
      dueAt: original.dueAt,
      checklist: original.checklist,
      assigneeChanged: assigneeId != null,
      assigneeId: assigneeId,
    );

    test('does not touch status, assignee or worker', () async {
      final asOpened = await store(taskWith());
      // Meanwhile the worker hands it in.
      await repo.submitTaskForReview(
        task: asOpened,
        reviewerId: 'lead',
        actor: actor('dev'),
      );

      await repo.editTask('t1', edit(asOpened), actor: actor('boss'));

      final data = await stored();
      expect(data['title'], 'New title');
      expect(data['status'], 'submitted_for_review');
      expect(data['assigneeId'], 'lead');
      expect(data['workerId'], 'dev');
      expect((await activity()).map((a) => a['type']), contains('edited'));
    });

    test('writes nothing when nothing changed', () async {
      final task = await store(taskWith());
      await repo.editTask(
        't1',
        edit(task, title: task.title),
        actor: actor('boss'),
      );
      expect(await stored(), isNot(contains('updatedAt')));
      expect(await activity(), isEmpty);
    });

    test('a rejected task given to somebody else becomes their work', () async {
      final task = await store(taskWith(status: 'rejected'));
      await repo.editTask(
        't1',
        edit(task, title: task.title, assigneeId: 'lead'),
        actor: actor('boss'),
      );
      final data = await stored();
      expect(data['status'], 'rejected');
      expect(data['assigneeId'], 'lead');
      expect(data['workerId'], 'lead');
      expect((await activity()).map((a) => a['type']), ['reassigned']);
    });

    test('a new reviewer does not become the worker', () async {
      final task = await store(
        taskWith(status: 'submitted_for_review', assigneeId: 'lead'),
      );
      await repo.editTask(
        't1',
        edit(task, assigneeId: 'boss'),
        actor: actor('boss'),
      );
      final data = await stored();
      expect(data['assigneeId'], 'boss');
      expect(data['workerId'], 'dev');
    });
  });

  group('due date and checklist', () {
    const items = [
      ChecklistItem(id: 'a', title: 'One'),
      ChecklistItem(id: 'b', title: 'Two', done: true),
    ];

    test('setDueDate sets and removes the date', () async {
      await store(taskWith());
      await repo.setDueDate('t1', DateTime.utc(2026, 5), actor: actor('boss'));
      expect(
        (await stored())['dueAt'],
        Timestamp.fromDate(DateTime.utc(2026, 5)),
      );
      expect((await activity()).single['type'], 'edited');

      await repo.setDueDate('t1', null);
      expect((await stored())['dueAt'], isNull);
      expect((await stored())['updatedAt'], isA<Timestamp>());
    });

    test('setChecklist stores valid items and refuses the rest', () async {
      await store(taskWith());
      await repo.setChecklist('t1', items);
      expect((await repo.watchTask('t1').first)!.checklist, items);

      await expectLater(
        repo.setChecklist('t1', [
          for (var i = 0; i < 51; i++) ChecklistItem(id: '$i', title: 'x'),
        ]),
        throwsA(
          isA<InvalidChecklistException>().having(
            (e) => e.problem,
            'problem',
            ChecklistProblem.tooManyItems,
          ),
        ),
      );
      expect((await repo.watchTask('t1').first)!.checklist, items);
    });

    test('toggling uses the stored list, not the one on screen', () async {
      await store(taskWith());
      await repo.setChecklist('t1', items);

      await repo.toggleChecklistItem('t1', 'a', true);
      await repo.toggleChecklistItem('t1', 'b', false);
      await repo.toggleChecklistItem('t1', 'gone', true);

      final task = (await repo.watchTask('t1').first)!;
      expect(task.checklist.map((i) => i.done), [true, false]);
    });
  });

  group('lists', () {
    Future<void> add(
      String id, {
      String status = 'assigned',
      String? assignee,
      String? worker,
      String creator = 'boss',
      String workspace = 'w1',
      int day = 1,
    }) => db.collection('tasks').doc(id).set({
      'id': id,
      'workspaceId': workspace,
      'title': id,
      'description': '',
      'type': 'normal',
      'assigneeId': assignee,
      'workerId': worker,
      'creatorId': creator,
      'status': status,
      'createdAt': DateTime.utc(2026, 1, day).toIso8601String(),
    });

    test('my open tasks: to do, to review, and my work in review', () async {
      await add('todo', assignee: 'dev', worker: 'dev');
      await add(
        'mine_in_review',
        status: 'submitted_for_review',
        assignee: 'lead',
        worker: 'dev',
      );
      await add(
        'to_review',
        status: 'under_review',
        assignee: 'dev',
        worker: 'x',
      );
      await add('done', status: 'completed', assignee: 'dev', worker: 'dev');
      await add('elsewhere', assignee: 'dev', workspace: 'w2');
      await add('created', assignee: 'x', worker: 'x', creator: 'dev');

      final mine = await repo.watchMyOpenTasks('w1', 'dev').first;
      expect(mine.map((t) => t.id).toSet(), {
        'todo',
        'mine_in_review',
        'to_review',
      });
      final created = await repo.watchCreatedOpenTasks('w1', 'dev').first;
      expect(created.map((t) => t.id), ['created']);
    });

    test('a malformed task is skipped', () async {
      await add('good', assignee: 'dev');
      await db.collection('tasks').doc('bad').set({
        'workspaceId': 'w1',
        'assigneeId': 'dev',
        'status': 'assigned',
      });
      final mine = await repo.watchMyOpenTasks('w1', 'dev').first;
      expect(mine.map((t) => t.id), ['good']);
    });

    test('done tasks: the worker sees approved work, once', () async {
      await add('mine', status: 'completed', assignee: 'lead', worker: 'dev');
      await add(
        'all_roles',
        status: 'completed',
        assignee: 'dev',
        worker: 'dev',
        creator: 'dev',
        day: 2,
      );
      await add('other', status: 'completed', assignee: 'lead', worker: 'x');
      final page = await repo.watchDoneTasks('w1', 'dev').first;
      expect(page.tasks.map((t) => t.id), ['all_roles', 'mine']);
      expect(page.hasMore, isFalse);
    });

    test('done tasks come in pages without gaps or repeats', () async {
      for (var day = 1; day <= 25; day++) {
        await add(
          'd$day',
          status: 'completed',
          assignee: day.isEven ? 'dev' : 'lead',
          worker: day.isOdd ? 'dev' : 'x',
          day: day,
        );
      }
      final first = await repo.watchDoneTasks('w1', 'dev', limit: 10).first;
      final second = await repo.fetchDoneTasksAfter(
        first,
        'w1',
        'dev',
        limit: 10,
      );
      final third = await repo.fetchDoneTasksAfter(
        second,
        'w1',
        'dev',
        limit: 10,
      );
      expect([first, second, third].expand((p) => p.tasks).map((t) => t.id), [
        for (var day = 25; day >= 1; day--) 'd$day',
      ]);
      expect([first, second, third].map((p) => p.hasMore), [true, true, false]);
    });
  });
}
