import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

/// The demo workspace of `tool/seed/seed.mjs`, for tests that run the whole
/// app: four people, two workspaces, tasks in every state and an inbox.
///
/// Dates are relative to [now], as in the seed.
abstract final class DemoData {
  static const workspaceId = 'demo-workspace';
  static const arabicWorkspaceId = 'marketing-workspace';

  /// uid, name. The lead reviews everyone else's work.
  static const people = <(String, String)>[
    ('lead', 'Lina Lead'),
    ('dev', 'Omar Dev'),
    ('sara', 'Sara Nasser'),
    ('ahmad', 'أحمد سالم'),
  ];

  static const _permissions = [
    'workspace_edit', 'workspace_delete', //
    'tasks_add', 'tasks_edit', 'tasks_delete',
    'messages_add', 'messages_edit', 'messages_delete',
    'roles_add', 'roles_edit', 'roles_delete',
    'people_add', 'people_edit', 'people_delete',
  ];

  static Future<void> seed(FakeFirebaseFirestore db, DateTime now) async {
    DateTime at(int days, [int hour = 17]) =>
        DateTime(now.year, now.month, now.day + days, hour);
    String iso(DateTime d) => d.toUtc().toIso8601String();
    final all = {for (final key in _permissions) key: true};
    final names = {for (final (uid, name) in people) uid: name};

    for (final (uid, name) in people) {
      await db.doc('users/$uid').set({
        'email': '$uid@example.test',
        'displayName': name,
        'pfp': '',
        'dob': null,
      });
    }

    Future<void> workspace(
      String id,
      Map<String, Object?> data,
      Map<String, String> members,
    ) async {
      await db.doc('workspaces/$id').set({
        'id': id,
        'logoUrl': null,
        'createdAt': iso(at(-60)),
        ...data,
      });
      for (final MapEntry(key: uid, value: role) in members.entries) {
        await db.doc('workspaces/$id/members/$uid').set({
          'uid': uid,
          'email': '$uid@example.test',
          'displayName': names[uid],
          'roleId': role,
          'pfp': null,
          'joinedAt': iso(at(-50)),
        });
      }
    }

    await workspace(
      workspaceId,
      {
        'name': 'Demo Team',
        'color': '#1E5AA8',
        'description': 'Seeded workspace for local development.',
        'roles': {
          'r_lead': 'Lead',
          'r_dev': 'Developer',
          'r_design': 'Designer',
        },
        'scheme': {'r_dev': 'r_lead', 'r_design': 'r_lead'},
        'rolePermissions': {
          'r_lead': all,
          'r_dev': {'tasks_add': true},
          'r_design': {'tasks_add': true},
        },
      },
      {'lead': 'r_lead', 'dev': 'r_dev', 'sara': 'r_design', 'ahmad': 'r_dev'},
    );
    await workspace(
      arabicWorkspaceId,
      {
        'name': 'فريق التسويق',
        'color': '#1E7A46',
        'description': 'مساحة عمل تجريبية باللغة العربية.',
        'roles': {'r_admin': 'مدير', 'r_member': 'عضو'},
        'scheme': {'r_member': 'r_admin'},
        'rolePermissions': {
          'r_admin': all,
          'r_member': {'tasks_add': true},
        },
      },
      {'ahmad': 'r_admin', 'lead': 'r_member', 'sara': 'r_member'},
    );

    Map<String, Object?> step(String id, String title, {bool done = false}) => {
      'id': id,
      'title': title,
      'done': done,
    };
    Map<String, Object?> review(DateTime submitted) => {
      'reviewerRoleId': 'r_lead',
      'lastSubmittedAt': iso(submitted),
    };

    // id, title, priority, status, assignee, worker, due, created, extra,
    // activity: (type, author, body, when).
    final tasks =
        <
          (
            String,
            String,
            String,
            String,
            String,
            String,
            DateTime?,
            DateTime,
            Map<String, Object?>,
            List<(String, String, String, DateTime)>,
          )
        >[
          (
            'task-overdue',
            'Fix the crash when opening a task offline',
            'urgent', 'assigned', 'dev', 'dev', at(-3), at(-9), //
            {
              'description':
                  'Happens on Android 14 when the device has been offline for '
                  'more than a minute.',
              'checklist': [
                step('c1', 'Reproduce on a real device', done: true),
                step('c2', 'Find the failing listener'),
                step('c3', 'Add a regression test'),
              ],
            },
            const [],
          ),
          (
            'task-today',
            'Hotfix: sign-in button stays disabled',
            'very_urgent', 'assigned', 'dev', 'dev', at(0), at(-1), //
            const {},
            const [],
          ),
          (
            'task-rejected',
            'Update the icon set',
            'suggestion', 'rejected', 'dev', 'dev', at(-1), at(-7), //
            {
              'meta': {
                'rejectedAt': iso(at(-1, 11)),
                'rejectionReason':
                    'Use the outline set, and keep the chevrons mirrored in '
                    'Arabic.',
              },
            },
            [
              ('submitted', 'dev', '', at(-2, 15)),
              (
                'rejected',
                'lead',
                'Use the outline set, and keep the chevrons mirrored in '
                    'Arabic.',
                at(-1, 11),
              ),
            ],
          ),
          (
            'task-review-1',
            'Fix login screen spacing',
            'urgent', 'submitted_for_review', 'lead', 'dev', at(0), at(-5), //
            {
              'meta': review(at(-1, 16)),
              'checklist': [
                step('c1', 'Phone', done: true),
                step('c2', 'Tablet', done: true),
              ],
            },
            [
              ('submitted', 'dev', '', at(-1, 16)),
              (
                'comment',
                'dev',
                'Checked on a 360 dp phone and on a tablet.',
                at(-1, 16),
              ),
            ],
          ),
          (
            'task-review-2',
            'New empty-state illustrations',
            'normal', 'submitted_for_review', 'lead', 'sara', at(2), at(-6), //
            {'meta': review(at(0, 9))},
            [('submitted', 'sara', '', at(0, 9))],
          ),
          (
            'task-review-3',
            'تحديث صفحة الأسعار',
            'normal', 'under_review', 'lead', 'ahmad', at(3), at(-8), //
            {'meta': review(at(-2, 10))},
            [('submitted', 'ahmad', '', at(-2, 10))],
          ),
          (
            'task-lead-1',
            'Plan the next release',
            'normal', 'assigned', 'lead', 'lead', at(0), at(-3), //
            {
              'checklist': [
                step('c1', 'Collect open issues', done: true),
                step('c2', 'Agree the scope'),
                step('c3', 'Write the announcement'),
              ],
            },
            const [],
          ),
          (
            'task-lead-2',
            'Renew the developer account',
            'urgent', 'assigned', 'lead', 'lead', at(6), at(-1), //
            const {},
            const [],
          ),
          (
            'task-sara-1',
            'Design the workspace switcher',
            'normal', 'assigned', 'sara', 'sara', at(-1), at(-10), //
            const {},
            const [],
          ),
          (
            'task-ahmad-1',
            'كتابة ملاحظات الإصدار',
            'normal', 'assigned', 'ahmad', 'ahmad', at(4), at(-2), //
            const {},
            const [],
          ),
          (
            'task-done-1',
            'Ship the release notes',
            'normal', 'completed', 'lead', 'dev', at(-4), at(-14), //
            {
              'meta': {'completedAt': iso(at(-4, 14)), 'approvedBy': 'lead'},
            },
            [
              ('submitted', 'dev', '', at(-5)),
              ('approved', 'lead', '', at(-4, 14)),
            ],
          ),
        ];

    for (final (
          id,
          title,
          type,
          status,
          assignee,
          worker,
          due,
          created,
          extra,
          activity,
        )
        in tasks) {
      await db.doc('tasks/$id').set({
        'id': id,
        'title': title,
        'type': type,
        'status': status,
        'assigneeId': assignee,
        'workerId': worker,
        'description': '',
        'meta': null,
        'checklist': <Object?>[],
        ...extra,
        'dueAt': ?(due == null ? null : Timestamp.fromDate(due)),
        'workspaceId': workspaceId,
        'creatorId': 'lead',
        'createdAt': iso(created),
        'updatedAt': Timestamp.fromDate(created),
      });
      final entries = [('created', 'lead', '', created), ...activity];
      for (final (i, (kind, author, body, time)) in entries.indexed) {
        await db.doc('tasks/$id/activity/a$i').set({
          'id': 'a$i',
          'taskId': id,
          'workspaceId': workspaceId,
          'authorId': author,
          'authorName': names[author],
          'type': kind,
          'body': body,
          'createdAt': Timestamp.fromDate(time),
        });
      }
    }

    // id, user, type, title, body, task, when, read.
    final notifications = [
      (
        'n1',
        'dev',
        'task_assigned',
        'New task',
        'Hotfix: sign-in button stays disabled',
        'task-today',
        at(-1, 9),
        false,
      ),
      (
        'n2',
        'dev',
        'task_rejected',
        'Task rejected',
        'Update the icon set',
        'task-rejected',
        at(-1, 11),
        false,
      ),
      (
        'n4',
        'lead',
        'task_submitted',
        'Ready for review',
        'Fix login screen spacing',
        'task-review-1',
        at(-1, 16),
        false,
      ),
      (
        'n5',
        'lead',
        'task_submitted',
        'Ready for review',
        'New empty-state illustrations',
        'task-review-2',
        at(0, 9),
        false,
      ),
      (
        'n6',
        'lead',
        'task_submitted',
        'Ready for review',
        'تحديث صفحة الأسعار',
        'task-review-3',
        at(-2, 10),
        true,
      ),
    ];
    for (final (id, user, type, title, body, task, time, read)
        in notifications) {
      await db.doc('notifications/$id').set({
        'id': id,
        'userId': user,
        'workspaceId': workspaceId,
        'title': title,
        'body': body,
        'type': type,
        'relatedId': task,
        'createdAt': Timestamp.fromDate(time),
        'isRead': read,
        // What the app writes too, so that each reader sees their own language.
        'params': {'taskTitle': body},
      });
    }
  }
}
