import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/repositories/activity_repository.dart';
import 'package:teamtasks/domain/models/task_activity.dart';
import 'package:teamtasks/domain/models/task_model.dart';

void main() {
  late FakeFirebaseFirestore db;
  late ActivityRepository repo;

  const actor = TaskActor(
    uid: 'dev',
    name: 'Dana',
    workspaceId: 'w1',
    memberIds: {'dev', 'lead'},
  );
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

  setUp(() {
    db = FakeFirebaseFirestore();
    repo = ActivityRepository(db);
  });

  CollectionReference<Map<String, dynamic>> entries() =>
      db.collection('tasks/t1/activity');

  test('addComment stores a trimmed comment with its author', () async {
    await repo.addComment(task, '  Looks good ', actor: actor);

    final doc = (await entries().get()).docs.single;
    expect(doc.data(), {
      'id': doc.id,
      'taskId': 't1',
      'workspaceId': 'w1',
      'authorId': 'dev',
      'authorName': 'Dana',
      'type': 'comment',
      'body': 'Looks good',
      'createdAt': isA<Timestamp>(),
    });
  });

  test('addComment refuses blank and overlong text', () async {
    Matcher fails(CommentProblem problem) => throwsA(
      isA<InvalidCommentException>().having(
        (e) => e.problem,
        'problem',
        problem,
      ),
    );
    await expectLater(
      repo.addComment(task, ' \n ', actor: actor),
      fails(CommentProblem.empty),
    );
    await expectLater(
      repo.addComment(task, 'x' * 2001, actor: actor),
      fails(CommentProblem.tooLong),
    );
    await repo.addComment(task, 'x' * 2000, actor: actor);
    expect((await entries().get()).docs, hasLength(1));
  });

  test('refuses an actor from another workspace', () async {
    const outsider = TaskActor(
      uid: 'dev',
      name: 'Dana',
      workspaceId: 'w2',
      memberIds: {'dev'},
    );
    await expectLater(
      repo.addComment(task, 'Hello', actor: outsider),
      throwsArgumentError,
    );
  });

  test('deleteComment removes the entry', () async {
    await repo.addComment(task, 'Oops', actor: actor);
    final id = (await entries().get()).docs.single.id;
    await repo.deleteComment('t1', id);
    expect((await entries().get()).docs, isEmpty);
  });

  test(
    'watch lists the latest entries, oldest first, skipping bad ones',
    () async {
      for (var i = 0; i < 4; i++) {
        await entries().doc('a$i').set({
          'id': 'a$i',
          'taskId': 't1',
          'workspaceId': 'w1',
          'authorId': 'dev',
          'authorName': 'Dana',
          'type': i == 2 ? 7 : 'comment',
          'body': '$i',
          'createdAt': Timestamp.fromDate(DateTime.utc(2026, 1, 10 - i)),
        });
      }
      final list = await repo.watch('t1', limit: 3).first;
      // The oldest, a3, falls outside the limit, and a2 is malformed.
      expect(list.map((a) => a.id), ['a1', 'a0']);
      expect(list.first.type, TaskActivityType.comment);
    },
  );

  test('shorten never exceeds the limit or splits an emoji', () {
    expect(shorten('abc', 3), 'abc');
    expect(shorten('abcd', 3), 'ab…');
    expect(shorten('a😀bcd', 3), 'a…');
  });
}
