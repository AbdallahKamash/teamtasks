import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/data/repositories/activity_repository.dart';
import 'package:teamtasks/data/repositories/invitation_repository.dart';
import 'package:teamtasks/data/repositories/membership_repository.dart';
import 'package:teamtasks/data/repositories/notification_repository.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/data/repositories/workspace_repository.dart';

const _date = '2026-01-01T00:00:00.000';

void main() {
  group('distinctByValue', () {
    test('compares lists and nested maps by content', () async {
      final values = Stream.fromIterable([
        {
          'r1': {'tasks_add': true},
        },
        {
          'r1': {'tasks_add': true},
        },
        {
          'r1': {'tasks_add': false},
        },
      ]);
      expect(await values.distinctByValue().toList(), hasLength(2));
    });

    test('lets errors through', () async {
      final source = StreamController<List<int>>();
      final events = <Object>[];
      source.stream.distinctByValue().listen(events.add, onError: events.add);
      source
        ..add([1])
        ..addError('refused')
        ..add([1])
        ..add([2]);
      await source.close();
      expect(events, [
        [1],
        'refused',
        [2],
      ]);
    });
  });

  group('a change that no model holds is not reported', () {
    late FakeFirebaseFirestore db;
    late TaskRepository tasks;

    setUp(() {
      db = FakeFirebaseFirestore();
      tasks = TaskRepository(db, NotificationRepository(db));
    });

    /// Writes [data], then a field no model reads, then [change], while [watch]
    /// is listened to. The one in the middle may not show.
    void check(
      String name,
      String path,
      Map<String, dynamic> data,
      Map<String, dynamic> change,
      Stream<Object?> Function() watch,
    ) {
      test(name, () async {
        await db.doc(path).set(data);
        final events = <Object?>[];
        final sub = watch().listen(events.add);
        addTearDown(sub.cancel);
        await pumpEventQueue();
        expect(events, hasLength(1));

        await db.doc(path).update({'unread': 1});
        await pumpEventQueue();
        expect(events, hasLength(1));

        await db.doc(path).update(change);
        await pumpEventQueue();
        expect(events, hasLength(2));
      });
    }

    Map<String, dynamic> task(String status) => {
      'workspaceId': 'w1',
      'title': 'Report',
      'creatorId': 'u1',
      'assigneeId': 'u1',
      'workerId': 'u1',
      'status': status,
      'createdAt': _date,
      'meta': {'note': 'x'},
    };
    const renamed = {'title': 'Renamed'};

    check(
      'my open tasks',
      'tasks/t1',
      task('assigned'),
      renamed,
      () => tasks.watchMyOpenTasks('w1', 'u1'),
    );
    check(
      'created open tasks',
      'tasks/t1',
      task('assigned'),
      renamed,
      () => tasks.watchCreatedOpenTasks('w1', 'u1'),
    );
    check(
      'done tasks',
      'tasks/t1',
      task('completed'),
      renamed,
      () => tasks.watchDoneTasks('w1', 'u1'),
    );
    check(
      'one task',
      'tasks/t1',
      task('assigned'),
      renamed,
      () => tasks.watchTask('t1'),
    );
    check(
      'activity',
      'tasks/t1/activity/a1',
      {
        'taskId': 't1',
        'workspaceId': 'w1',
        'authorId': 'u1',
        'authorName': 'Ann',
        'type': 'comment',
        'body': 'Hi',
        'createdAt': _date,
      },
      {'body': 'Hello'},
      () => ActivityRepository(db).watch('t1'),
    );
    check(
      'notifications',
      'notifications/n1',
      {
        'userId': 'u1',
        'workspaceId': 'w1',
        'title': 'T',
        'body': 'B',
        'type': 'task_assigned',
        'createdAt': _date,
      },
      {'isRead': true},
      () => NotificationRepository(db).watchNotifications('u1'),
    );
    const invite = {
      'workspaceId': 'w1',
      'inviterName': 'Ann',
      'inviterId': 'u2',
      'roleId': 'r1',
      'email': 'a@b.com',
      'createdAt': _date,
    };
    check('received invitations', 'pending_assignments/p1', invite, {
      'roleId': 'r2',
    }, () => InvitationRepository(db).watchPendingAssignments('a@b.com'));
    check('sent invitations', 'pending_assignments/p1', invite, {
      'roleId': 'r2',
    }, () => InvitationRepository(db).watchSentInvitations('w1'));
    check(
      'members',
      'workspaces/w1/members/u1',
      {
        'uid': 'u1',
        'email': 'a@b.com',
        'displayName': 'Ann',
        'joinedAt': _date,
      },
      {'roleId': 'r1'},
      () => MembershipRepository(db).watchWorkspaceMembers('w1'),
    );
    const workspace = {
      'name': 'Team',
      'color': '#000000',
      'createdAt': _date,
      'roles': {'r1': 'Admin'},
      'rolePermissions': {
        'r1': {'tasks_add': true},
      },
    };
    check('workspaces', 'workspaces/w1', workspace, {
      'name': 'Renamed',
    }, () => WorkspaceRepository(db).watchWorkspacesByIds(['w1']));
    check('role permissions', 'workspaces/w1', workspace, {
      'rolePermissions': {
        'r1': {'tasks_add': false},
      },
    }, () => WorkspaceRepository(db).watchRolePermissions('w1'));
  });
}
