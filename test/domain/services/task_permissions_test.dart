import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/domain/models/permissions_model.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/domain/services/task_permissions.dart';

import 'fixtures.dart';

WorkspaceMemberModel member(String uid, String? roleId) => WorkspaceMemberModel(
  uid: uid,
  email: '$uid@example.com',
  displayName: uid,
  roleId: roleId,
  joinedAt: DateTime(2026),
);

WorkspaceModel workspace({
  Map<String, String>? roles = const {
    'boss': 'Boss',
    'lead': 'Lead',
    'dev': 'Developer',
    'design': 'Designer',
  },
  Map<String, String>? scheme = const {
    'lead': 'boss',
    'dev': 'lead',
    'design': 'boss',
  },
}) => WorkspaceModel(
  id: 'w1',
  name: 'W',
  color: '#000000',
  createdAt: DateTime(2026),
  roles: roles,
  scheme: scheme,
);

final members = [
  member('admin', 'boss'),
  member('reviewer', 'lead'),
  member('reviewer2', 'lead'),
  member('worker', 'dev'),
  member('creator', 'design'),
  member('bystander', 'design'),
  member('roleless', null),
];

final noPermissions = Permissions.fromMap(const {});
final allPermissions = Permissions.fromMap(
  defaultPermissionMap(allEnabled: true),
);

/// The task as it stands in [status]: with the reviewer during review.
TaskModel taskIn(TaskStatus status) => task(
  't',
  status: status,
  workerId: 'worker',
  assigneeId: status.isPendingReview || status.isCompleted
      ? 'reviewer'
      : 'worker',
);

TaskPermissions permissionsOf(
  String uid,
  TaskModel task, [
  Permissions? permissions,
]) => TaskPermissions.forTask(
  task: task,
  uid: uid,
  members: members,
  permissions: permissions ?? noPermissions,
);

List<String> uids(List<WorkspaceMemberModel> members) => [
  for (final m in members) m.uid,
];

void main() {
  group('TaskPermissions matrix', () {
    const submit = TaskPermissions(
      canSubmit: true,
      canComment: true,
      canEditChecklist: true,
    );
    const review = TaskPermissions(
      canReview: true,
      canComment: true,
      canEditChecklist: true,
    );
    const checklist = TaskPermissions(canComment: true, canEditChecklist: true);
    const comment = TaskPermissions(canComment: true);
    const add = TaskPermissions(canComment: true, canReassign: true);
    const admin = TaskPermissions(
      canEdit: true,
      canDelete: true,
      canComment: true,
      canEditChecklist: true,
    );
    const adminCompleted = TaskPermissions(
      canEdit: true,
      canDelete: true,
      canReassign: true,
      canComment: true,
      canEditChecklist: true,
    );

    // Expected per status, in the order of TaskStatus.values:
    // assigned, submittedForReview, underReview, completed, rejected.
    final matrix = <String, (Permissions, List<TaskPermissions>)>{
      'worker': (
        noPermissions,
        [submit, checklist, checklist, comment, submit],
      ),
      'reviewer': (noPermissions, [comment, review, review, comment, comment]),
      'creator': (
        Permissions.fromMap(const {'tasks_add': true}),
        [comment, comment, comment, add, comment],
      ),
      'admin': (allPermissions, [admin, admin, admin, adminCompleted, admin]),
      'bystander': (
        noPermissions,
        [comment, comment, comment, comment, comment],
      ),
    };
    for (final MapEntry(key: uid, value: (permissions, expected))
        in matrix.entries) {
      for (final (index, status) in TaskStatus.values.indexed) {
        test('$uid, ${status.name}', () {
          expect(
            permissionsOf(uid, taskIn(status), permissions),
            expected[index],
          );
        });
      }
    }
  });

  group('TaskPermissions rules', () {
    test('nobody reviews their own work, whatever they hold', () {
      for (final status in [
        TaskStatus.submittedForReview,
        TaskStatus.underReview,
      ]) {
        final own = task(
          't',
          status: status,
          assigneeId: 'admin',
          workerId: 'admin',
        );
        expect(permissionsOf('admin', own, allPermissions).canReview, isFalse);
      }
    });

    test('a task without a recorded worker can still be reviewed', () {
      final legacy = task(
        't',
        status: TaskStatus.submittedForReview,
        assigneeId: 'reviewer',
        workerId: null,
      );
      expect(permissionsOf('reviewer', legacy).canReview, isTrue);
    });

    test('only the current assignee submits, not a former worker', () {
      final passedOn = task(
        't',
        status: TaskStatus.rejected,
        assigneeId: 'creator',
        workerId: 'worker',
      );
      expect(permissionsOf('creator', passedOn).canSubmit, isTrue);
      expect(permissionsOf('worker', passedOn).canSubmit, isFalse);
    });

    test('each flag grants only its own action', () {
      TaskPermissions holding(String key) => permissionsOf(
        'bystander',
        taskIn(TaskStatus.completed),
        Permissions.fromMap({key: true}),
      );
      expect(
        holding('tasks_edit'),
        const TaskPermissions(
          canEdit: true,
          canComment: true,
          canEditChecklist: true,
        ),
      );
      expect(
        holding('tasks_delete'),
        const TaskPermissions(canDelete: true, canComment: true),
      );
      expect(
        holding('tasks_add'),
        const TaskPermissions(canReassign: true, canComment: true),
      );
      expect(
        holding('workspace_edit'),
        const TaskPermissions(canComment: true),
      );
    });

    test('someone outside the workspace may do nothing', () {
      final theirs = task('t', assigneeId: 'gone', workerId: 'gone');
      expect(
        permissionsOf('gone', theirs, allPermissions),
        TaskPermissions.none,
      );
    });
  });

  group('reviewers', () {
    String? role(String uid, [WorkspaceModel? w]) => reviewerRoleFor(
      workspace: w ?? workspace(),
      members: members,
      workerId: uid,
    );
    List<String> reviewers(String uid, {List<WorkspaceMemberModel>? among}) =>
        uids(
          eligibleReviewers(
            workspace: workspace(),
            members: among ?? members,
            workerId: uid,
          ),
        );
    bool direct(
      String uid, {
      WorkspaceModel? w,
      List<WorkspaceMemberModel>? among,
    }) => submitCompletesDirectly(
      workspace: w ?? workspace(),
      members: among ?? members,
      workerId: uid,
    );

    test('are the holders of the direct manager role, in member order', () {
      expect(role('worker'), 'lead');
      expect(reviewers('worker'), ['reviewer', 'reviewer2']);
      expect(reviewers('reviewer'), ['admin']);
      expect(direct('worker'), isFalse);
    });

    test('nobody reviews the top role or a member without a role', () {
      for (final uid in ['admin', 'roleless']) {
        expect(role(uid), isNull);
        expect(reviewers(uid), isEmpty);
        expect(direct(uid), isTrue);
      }
    });

    test('a vacant manager role does not skip the review', () {
      final withoutLeads = [
        for (final m in members)
          if (m.roleId != 'lead') m,
      ];
      expect(reviewers('worker', among: withoutLeads), isEmpty);
      expect(direct('worker', among: withoutLeads), isFalse);
    });

    test('a role managing itself, or no scheme, means no manager', () {
      expect(direct('worker', w: workspace(scheme: {'dev': 'dev'})), isTrue);
      expect(direct('worker', w: workspace(scheme: null)), isTrue);
    });

    test('a non-member has no reviewers and completes nothing', () {
      expect(role('gone'), isNull);
      expect(reviewers('gone'), isEmpty);
      expect(direct('gone'), isFalse);
      expect(direct('worker', among: const []), isFalse);
    });
  });

  group('eligibleAssignees', () {
    List<String> assignees(String uid, [WorkspaceModel? w]) => uids(
      eligibleAssignees(
        workspace: w ?? workspace(),
        members: members,
        uid: uid,
      ),
    );

    test('are the user and everyone below them, at any depth', () {
      expect(assignees('admin'), [
        'admin',
        'reviewer',
        'reviewer2',
        'worker',
        'creator',
        'bystander',
      ]);
      expect(assignees('reviewer'), ['reviewer', 'worker']);
      expect(assignees('worker'), ['worker']);
      expect(assignees('roleless'), ['roleless']);
    });

    test('are nobody for a non-member', () {
      expect(assignees('gone'), isEmpty);
    });

    test('survive missing roles and a cyclic scheme', () {
      expect(assignees('admin', workspace(roles: null, scheme: null)), [
        'admin',
      ]);
      final cyclic = workspace(scheme: {'lead': 'dev', 'dev': 'lead'});
      expect(assignees('worker', cyclic), ['reviewer', 'reviewer2', 'worker']);
    });
  });
}
