import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/converters/firestore_mappers.dart';

void main() {
  late FakeFirebaseFirestore db;
  setUp(() => db = FakeFirebaseFirestore());

  test('the document id wins over a stale stored id', () async {
    await db.doc('tasks/real-id').set({
      'id': 'stale-id',
      'workspaceId': 'w1',
      'title': 'Fix login',
    });
    final task = (await db.doc('tasks/real-id').get()).toTask();
    expect(task.id, 'real-id');
    expect(task.title, 'Fix login');
  });

  test('people use the document id as uid', () async {
    await db.doc('workspaces/w1/members/sam').set({
      'email': 'sam@example.test',
      'displayName': 'Sam',
      'joinedAt': '2026-01-01T00:00:00.000',
    });
    await db.doc('users/sam').set({
      'email': 'sam@example.test',
      'displayName': 'Sam',
    });
    expect(
      (await db.doc('workspaces/w1/members/sam').get()).toMember().uid,
      'sam',
    );
    expect((await db.doc('users/sam').get()).toUser().uid, 'sam');
  });

  test(
    'dates may be timestamps or ISO strings, and bad fields do not throw',
    () async {
      final date = DateTime(2026, 3);
      await db.doc('workspaces/new').set({
        'name': 'New',
        'createdAt': Timestamp.fromDate(date),
      });
      await db.doc('workspaces/old').set({
        'name': 'Old',
        'createdAt': date.toIso8601String(),
      });
      await db.doc('workspaces/bad').set({'name': 1, 'roles': 'x'});
      expect(
        (await db.doc('workspaces/new').get()).toWorkspace().createdAt,
        date,
      );
      expect(
        (await db.doc('workspaces/old').get()).toWorkspace().createdAt,
        date,
      );
      expect((await db.doc('workspaces/bad').get()).toWorkspace().id, 'bad');
    },
  );
}
