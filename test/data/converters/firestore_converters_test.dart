import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/data/converters/notification_converter.dart';
import 'package:teamtasks/data/converters/pending_assignment_converter.dart';
import 'package:teamtasks/data/converters/task_activity_converter.dart';
import 'package:teamtasks/data/converters/task_converter.dart';
import 'package:teamtasks/data/converters/user_converter.dart';
import 'package:teamtasks/data/converters/workspace_converter.dart';
import 'package:teamtasks/data/converters/workspace_member_converter.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/json_readers.dart';
import 'package:teamtasks/domain/models/task_activity.dart';
import 'package:teamtasks/domain/models/task_draft.dart';
import 'package:teamtasks/domain/models/task_model.dart';

/// `DateTime.now().toIso8601String()` as the production build stores it:
/// local time, no offset.
const _isoLocal = '2026-03-01T09:30:00.123456';
final _isoLocalDate = DateTime(2026, 3, 1, 9, 30, 0, 123, 456);

final _moment = DateTime.utc(2026, 4, 10, 14);
final _timestamp = Timestamp.fromDate(_moment);

void main() {
  late List<String> malformed;
  void onMalformed(String collection, String id, String reason) =>
      malformed.add('$collection/$id: $reason');

  setUp(() => malformed = []);

  group('task', () {
    Map<String, dynamic> v1() => {
      'id': 'stale-id',
      'workspaceId': 'w1',
      'title': 'Fix login',
      'description': 'Spacing',
      'type': 'urgent',
      'assigneeId': 'lead',
      'workerId': 'dev',
      'creatorId': 'lead',
      'status': 'submitted_for_review',
      'createdAt': _isoLocal,
      'meta': {'reviewerRoleId': 'r_lead', 'lastSubmittedAt': _isoLocal},
    };

    test('v1: a production document without any new field', () {
      final task = taskFromFirestore('t1', v1(), onMalformed: onMalformed)!;
      expect(task.id, 't1');
      expect(task.title, 'Fix login');
      expect(task.workerId, 'dev');
      expect(task.status, 'submitted_for_review');
      expect(task.createdAt, _isoLocalDate);
      expect(task.meta, {
        'reviewerRoleId': 'r_lead',
        'lastSubmittedAt': _isoLocal,
      });
      expect(task.dueAt, isNull);
      expect(task.checklist, isEmpty);
      expect(task.updatedAt, isNull);
      expect(malformed, isEmpty);
    });

    test('v2: timestamps and a checklist, and back again', () {
      final data = {
        ...v1(),
        'id': 't1',
        'createdAt': _timestamp,
        'dueAt': _timestamp,
        'updatedAt': _timestamp,
        'checklist': [
          {'id': 'a', 'title': 'One', 'done': true},
        ],
      };
      final task = taskFromFirestore('t1', data)!;
      expect(task.dueAt, _moment.toLocal());
      expect(task.updatedAt, _moment.toLocal());
      expect(task.checklist, const [
        ChecklistItem(id: 'a', title: 'One', done: true),
      ]);
      expect(taskToFirestore(task), data);
      // The rules refuse a null updatedAt.
      expect(
        taskToFirestore(task.copyWith(updatedAt: null)),
        isNot(contains('updatedAt')),
      );
    });

    test('malformed: each required field, missing or unusable', () {
      for (final field in ['workspaceId', 'title', 'creatorId', 'status']) {
        for (final bad in [null, 42, '  ']) {
          malformed.clear();
          final task = taskFromFirestore('t1', {
            ...v1(),
            field: bad,
          }, onMalformed: onMalformed);
          expect(task, isNull, reason: '$field = $bad');
          expect(malformed, ['tasks/t1: missing or invalid "$field"']);
        }
        expect(taskFromFirestore('t1', v1()..remove(field)), isNull);
      }
    });

    test('malformed: a status this version does not know', () {
      final task = taskFromFirestore('t1', {
        ...v1(),
        'status': 'archived',
      }, onMalformed: onMalformed);
      expect(task, isNull);
      expect(malformed, ['tasks/t1: unknown "status"']);
    });

    test('unusable optional fields fall back and keep the task', () {
      final task = taskFromFirestore('t1', {
        ...v1(),
        'description': 5,
        'type': 'extreme',
        'createdAt': 'soon',
        'dueAt': 'later',
        'checklist': {'a': 1},
        'meta': 'x',
      }, onMalformed: onMalformed)!;
      expect(task.description, '');
      expect(task.priority.value, 'normal');
      expect(task.createdAt, isNull);
      expect(task.dueAt, isNull);
      expect(task.checklist, isEmpty);
      expect(task.meta, isNull);
      expect(malformed, isEmpty);
    });
  });

  test('a draft writes its due date as a timestamp', () {
    final task = TaskModel.fromJson({'id': 't1', 'title': 'Fix login'});
    TaskDraft edit(DateTime? dueAt) => TaskDraft.edit(
      original: task,
      title: task.title,
      description: task.description,
      priority: task.priority,
      dueAt: dueAt,
      checklist: task.checklist,
    );
    expect(taskDraftToFirestore(edit(_moment)), {'dueAt': _timestamp});
    expect(taskDraftToFirestore(edit(null)), isEmpty);
  });

  group('activity', () {
    final data = {
      'id': 'a1',
      'taskId': 't1',
      'workspaceId': 'w1',
      'authorId': 'dev',
      'authorName': 'Omar',
      'type': 'comment',
      'body': 'Done today',
      'createdAt': _timestamp,
    };

    test('v2: reads and writes the same document', () {
      final activity = taskActivityFromFirestore('a1', data)!;
      expect(activity.type, TaskActivityType.comment);
      expect(activity.createdAt, _moment.toLocal());
      expect(taskActivityToFirestore(activity), data);
    });

    test('a newer type is readable but cannot be stored', () {
      final activity = taskActivityFromFirestore('a1', {
        ...data,
        'type': 'archived',
      })!;
      expect(activity.type, TaskActivityType.unknown);
      expect(() => taskActivityToFirestore(activity), throwsArgumentError);
    });

    test('malformed: no author', () {
      expect(
        taskActivityFromFirestore('a1', {
          ...data,
          'authorId': null,
        }, onMalformed: onMalformed),
        isNull,
      );
      expect(malformed, ['activity/a1: missing or invalid "authorId"']);
    });
  });

  group('workspace', () {
    final v1 = {
      'id': 'w1',
      'name': 'Demo Team',
      'color': '#7C3AED',
      'description': null,
      'logoUrl': null,
      'roles': {'r_lead': 'Lead', 'r_dev': 'Developer'},
      'scheme': {'r_dev': 'r_lead'},
      'createdAt': _isoLocal,
      'rolePermissions': {
        'r_lead': {'tasks_add': true},
      },
    };

    test('v1: ISO date', () {
      final workspace = workspaceFromFirestore('w1', v1)!;
      expect(workspace.name, 'Demo Team');
      expect(workspace.createdAt, _isoLocalDate);
      expect(workspace.scheme, {'r_dev': 'r_lead'});
      expect(workspace.description, isNull);
    });

    test('v2: timestamp, and back again', () {
      final data = {...v1, 'createdAt': _timestamp}..remove('rolePermissions');
      expect(workspaceToFirestore(workspaceFromFirestore('w1', data)!), data);
    });

    test('malformed: no name is skipped, a bad map entry is not', () {
      expect(
        workspaceFromFirestore('w1', {
          ...v1,
          'name': 3,
        }, onMalformed: onMalformed),
        isNull,
      );
      expect(malformed, ['workspaces/w1: missing or invalid "name"']);
      final workspace = workspaceFromFirestore('w1', {
        ...v1,
        'roles': {'r_lead': 'Lead', 'r_bad': 9},
        'scheme': 'none',
        'createdAt': null,
      })!;
      expect(workspace.roles, {'r_lead': 'Lead'});
      expect(workspace.scheme, isNull);
      expect(workspace.createdAt, unknownDate);
    });
  });

  group('workspace member', () {
    final v1 = {
      'uid': 'sam',
      'email': 'sam@example.test',
      'displayName': 'Sam',
      'roleId': 'r_dev',
      'pfp': null,
      'joinedAt': _isoLocal,
    };

    test('v1: ISO date', () {
      final member = workspaceMemberFromFirestore('sam', v1);
      expect(member.displayName, 'Sam');
      expect(member.joinedAt, _isoLocalDate);
    });

    test('v2: timestamp, and back again', () {
      final data = {...v1, 'joinedAt': _timestamp};
      expect(
        workspaceMemberToFirestore(workspaceMemberFromFirestore('sam', data)),
        data,
      );
    });

    test('malformed: keeps the member, and with it their role', () {
      final member = workspaceMemberFromFirestore('sam', {
        'roleId': 'r_dev',
        'displayName': 1,
        'joinedAt': false,
      });
      expect(member.uid, 'sam');
      expect(member.roleId, 'r_dev');
      expect(member.displayName, '');
      expect(member.joinedAt, unknownDate);
    });
  });

  group('user', () {
    test('v1/v2: profiles have always used timestamps, and back again', () {
      final data = {
        'email': 'sam@example.test',
        'displayName': 'Sam',
        'pfp': '',
        'dob': Timestamp.fromDate(DateTime.utc(1998, 5, 12)),
        'createdAt': _timestamp,
      };
      final user = userFromFirestore('sam', data);
      expect(user.uid, 'sam');
      expect(user.dob, DateTime(1998, 5, 12));
      expect(userToFirestore(user), data);
    });

    test('a birth date is the same day in every time zone', () {
      // Older versions stored midnight where the writer was.
      for (final offset in [-11, -5, 0, 2, 5, 12]) {
        final stored = DateTime.utc(
          1998,
          5,
          12,
        ).subtract(Duration(hours: offset));
        final user = userFromFirestore('sam', {
          'dob': Timestamp.fromDate(stored),
        });
        expect(user.dob, DateTime(1998, 5, 12), reason: 'UTC$offset');
      }
    });

    test('malformed: a document holding only a merged field still loads', () {
      final user = userFromFirestore('sam', {'pfp': 'x', 'dob': 'never'});
      expect(user.uid, 'sam');
      expect(user.email, '');
      expect(user.pfp, 'x');
      expect(user.dob, isNull);
    });
  });

  group('pending assignment', () {
    final v1 = {
      'id': 'w1_sam@example.test',
      'workspaceId': 'w1',
      'inviterName': 'Lina',
      'inviterId': 'lead',
      'roleId': 'r_dev',
      'email': 'sam@example.test',
      'createdAt': _isoLocal,
      'inviteeId': null,
    };
    const id = 'w1_sam@example.test';

    test('v1: ISO date', () {
      final invite = pendingAssignmentFromFirestore(id, v1)!;
      expect(invite.id, id);
      expect(invite.roleId, 'r_dev');
      expect(invite.createdAt, _isoLocalDate);
    });

    test('v2: timestamp, and back again', () {
      final data = {...v1, 'createdAt': _timestamp};
      expect(
        pendingAssignmentToFirestore(pendingAssignmentFromFirestore(id, data)!),
        data,
      );
    });

    test('malformed: an invitation without a role cannot be accepted', () {
      expect(
        pendingAssignmentFromFirestore('i1', {
          ...v1,
          'roleId': null,
        }, onMalformed: onMalformed),
        isNull,
      );
      expect(malformed, [
        'pending_assignments/i1: missing or invalid "roleId"',
      ]);
    });
  });

  group('notification', () {
    final v1 = {
      'id': 'n1',
      'userId': 'dev',
      'workspaceId': 'w1',
      'title': 'New task',
      'body': 'Fix login',
      'type': 'task_assigned',
      'relatedId': 't1',
      'createdAt': _timestamp,
      'isRead': false,
    };

    test('v1: no params, and back again', () {
      final note = notificationFromFirestore('n1', v1)!;
      expect(note.params, isNull);
      expect(note.createdAt, _moment.toLocal());
      expect(notificationToFirestore(note), v1);
    });

    test('v2: params, and back again', () {
      final data = {
        ...v1,
        'params': {'taskTitle': 'Fix login'},
      };
      final note = notificationFromFirestore('n1', data)!;
      expect(note.params, {'taskTitle': 'Fix login'});
      expect(notificationToFirestore(note), data);
    });

    test('malformed: no recipient is skipped, other fields fall back', () {
      expect(
        notificationFromFirestore('n1', {
          ...v1,
          'userId': 1,
        }, onMalformed: onMalformed),
        isNull,
      );
      expect(malformed, ['notifications/n1: missing or invalid "userId"']);
      final note = notificationFromFirestore('n1', {
        'userId': 'dev',
        'isRead': 'no',
        'createdAt': 'x',
      })!;
      expect(note.type, 'info');
      expect(note.isRead, isFalse);
      // Fixed, not "now": parsing twice gives equal models.
      expect(note.createdAt, unknownDate);
    });

    test('toJson alone is stored as a timestamp', () async {
      final db = FakeFirebaseFirestore();
      final note = notificationFromFirestore('n1', v1)!;
      await db.doc('notifications/n1').set(note.toJson());
      final stored = (await db.doc('notifications/n1').get()).data()!;
      expect(stored['createdAt'], _timestamp);
    });
  });

  test('mapDocs drops a bad document and keeps the rest', () async {
    final db = FakeFirebaseFirestore();
    Map<String, dynamic> task(Object? title) => {
      'workspaceId': 'w1',
      'title': title,
      'creatorId': 'lead',
      'status': 'assigned',
    };
    await db.doc('tasks/a').set(task('One'));
    await db.doc('tasks/b').set(task(12));
    await db.doc('tasks/c').set(task('Three'));

    final snapshot = await db.collection('tasks').get();
    final tasks = mapDocs(
      snapshot.docs,
      taskFromFirestore,
      onMalformed: onMalformed,
    );
    expect(tasks.map((t) => t.id), ['a', 'c']);
    expect(malformed, ['tasks/b: missing or invalid "title"']);

    // Parsers that never fail fit too.
    expect(mapDocs(snapshot.docs, userFromFirestore), hasLength(3));
  });
}
