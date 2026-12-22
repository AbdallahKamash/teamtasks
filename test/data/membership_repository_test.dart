import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/repositories/invitation_repository.dart';
import 'package:teamtasks/data/repositories/membership_repository.dart';
import 'package:teamtasks/data/repositories/workspace_repository.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/data/services/role_rules.dart';
import 'package:teamtasks/domain/models/permissions_model.dart';

void main() {
  late FakeFirebaseFirestore db;
  setUp(() => db = FakeFirebaseFirestore());

  Future<bool> exists(String path) async => (await db.doc(path).get()).exists;

  Future<void> seed(Map<String, String> memberRoles) async {
    await db.doc('workspaces/w1').set({
      'name': 'Team',
      'roles': {'admin': 'Admin', 'dev': 'Developer'},
      'rolePermissions': {
        'admin': {'workspace_delete': true},
        'dev': {'tasks_add': true, 'workspace_delete': false},
      },
    });
    for (final MapEntry(key: uid, value: role) in memberRoles.entries) {
      await db.doc('workspaces/w1/members/$uid').set({
        'uid': uid,
        'roleId': role,
      });
    }
  }

  group('leaveWorkspace', () {
    test('ends the membership and drops the legacy entry', () async {
      await seed({'u1': 'admin', 'u2': 'dev'});
      await db.doc('users_workspaces/u2').set({
        'workspaces': [
          {'workspaceId': 'w1'},
          {'workspaceId': 'w2'},
        ],
      });
      await MembershipRepository(db).leaveWorkspace('w1', uid: 'u2');
      expect(await exists('workspaces/w1/members/u2'), isFalse);
      final legacy = await db.doc('users_workspaces/u2').get();
      expect(legacy.data()?['workspaces'], [
        {'workspaceId': 'w2'},
      ]);
    });

    for (final (others, last) in [
      ({'u2': 'dev'}, true),
      ({'u2': 'admin'}, false),
    ]) {
      test('refuses an admin (last: $last)', () async {
        await seed({'u1': 'admin', ...others});
        await expectLater(
          MembershipRepository(db).leaveWorkspace('w1', uid: 'u1'),
          throwsA(
            isA<LeaveBlockedException>().having(
              (e) => e.isLastAdmin,
              'isLastAdmin',
              last,
            ),
          ),
        );
        expect(await exists('workspaces/w1/members/u1'), isTrue);
      });
    }
  });

  test('sent invitations are listed newest first and can be revoked', () async {
    Future<void> invite(String id, String workspace, int day) =>
        db.doc('pending_assignments/$id').set({
          'workspaceId': workspace,
          'email': '$id@test.com',
          'roleId': 'dev',
          'inviterId': 'u1',
          'inviterName': 'Sam',
          'createdAt': Timestamp.fromDate(DateTime(2026, 1, day)),
        });
    await invite('old', 'w1', 1);
    await invite('new', 'w1', 2);
    await invite('elsewhere', 'w2', 3);

    final repo = InvitationRepository(db);
    Future<List<String>> ids() async => [
      for (final i in await repo.watchSentInvitations('w1').first) i.id,
    ];
    expect(await ids(), ['new', 'old']);
    await repo.revokeInvitation('new');
    expect(await ids(), ['old']);
  });

  test('deleteWorkspace keeps other people\'s notifications', () async {
    await seed({'u1': 'admin', 'u2': 'dev'});
    await db.doc('tasks/t1').set({'workspaceId': 'w1'});
    await db.doc('tasks/t2').set({'workspaceId': 'w2'});
    for (final uid in ['u1', 'u2']) {
      await db.doc('notifications/n_$uid').set({
        'workspaceId': 'w1',
        'userId': uid,
      });
    }
    await WorkspaceRepository(db).deleteWorkspace('w1', callerUid: 'u1');

    expect(await exists('workspaces/w1'), isFalse);
    expect(await exists('workspaces/w1/members/u1'), isFalse);
    expect(await exists('workspaces/w1/members/u2'), isFalse);
    expect(await exists('tasks/t1'), isFalse);
    expect(await exists('tasks/t2'), isTrue);
    expect(await exists('notifications/n_u1'), isFalse);
    expect(await exists('notifications/n_u2'), isTrue);
  });

  test('a large workspace goes in the last batch with its members', () async {
    await seed({'u1': 'admin', 'u2': 'admin'});
    for (var i = 0; i < 451; i++) {
      await db.doc('tasks/t$i').set({'workspaceId': 'w1'});
    }
    final recording = _RecordingFirestore(db);
    await WorkspaceRepository(recording).deleteWorkspace('w1', callerUid: 'u1');

    expect(recording.batches.map((b) => b.length), [450, 1, 3]);
    expect(recording.batches.last, [
      'workspaces/w1/members/u2',
      'workspaces/w1/members/u1',
      'workspaces/w1',
    ]);
  });

  group('role rules', () {
    final all = {for (final key in allPermissionKeys) key: true};
    final permissions = <String, dynamic>{
      'admin': all,
      'lead': {'people_add': true, 'people_edit': true, 'tasks_add': true},
      'dev': {'tasks_add': true, 'tasks_delete': false},
      'guest': <String, bool>{},
    };
    const roles = {
      'admin': 'Admin',
      'lead': 'Lead',
      'dev': 'Developer',
      'guest': 'Guest',
    };

    Iterable<String> assignable(String? role) => assignableRolesFor(
      roles: roles,
      rolePermissions: permissions,
      myRoleId: role,
    ).keys;

    test('only roles within one\'s own permissions are assignable', () {
      expect(assignable('admin'), roles.keys);
      expect(assignable('lead'), ['lead', 'dev', 'guest']);
      expect(assignable('dev'), ['dev', 'guest']);
      expect(assignable(null), ['guest']);
    });

    test('an admin is protected from those with fewer permissions', () {
      bool may(String mine, String theirs) => mayActOnMember(
        rolePermissions: permissions,
        myRoleId: mine,
        memberRoleId: theirs,
      );
      expect(may('lead', 'admin'), isFalse);
      expect(may('admin', 'admin'), isTrue);
      expect(may('dev', 'lead'), isTrue);
    });

    RoleSaveRefusal? refusal(
      Map<String, bool> mine,
      RoleSetup Function(RoleSetup before) change, {
      Map<String, Map<String, bool>> others = const {},
    }) {
      final before = RoleSetup(
        roles: {'me': 'Me', for (final id in others.keys) id: id},
        scheme: const {},
        permissions: {'me': mine, ...others},
      );
      return roleSaveRefusal(
        before: before,
        after: change(before),
        myRoleId: 'me',
      );
    }

    RoleSetup withRole(
      RoleSetup s,
      String id,
      Map<String, bool> perms, {
      String? name,
    }) => RoleSetup(
      roles: {...s.roles, id: name ?? s.roles[id] ?? id},
      scheme: s.scheme,
      permissions: {...s.permissions, id: perms},
    );

    test('explains what each roles_* permission lacks', () {
      const add = {'roles_add': true};
      const edit = {'roles_edit': true};
      const delete = {'roles_delete': true};
      const x = {'x': <String, bool>{}};
      RoleSetup without(RoleSetup s) => RoleSetup(
        roles: {...s.roles}..remove('x'),
        scheme: s.scheme,
        permissions: {...s.permissions}..remove('x'),
      );
      RoleSetup rename(RoleSetup s) => withRole(s, 'x', const {}, name: 'New');

      expect(refusal(add, (s) => withRole(s, 'n', const {})), isNull);
      expect(
        refusal(edit, (s) => withRole(s, 'n', const {})),
        RoleSaveRefusal.needsAdd,
      );
      expect(refusal(edit, rename, others: x), isNull);
      expect(refusal(add, rename, others: x), RoleSaveRefusal.needsEdit);
      expect(refusal(delete, without, others: x), isNull);
      expect(refusal(edit, without, others: x), RoleSaveRefusal.needsDelete);
    });

    test('refuses permissions the user lacks and changes to their role', () {
      const edit = {'roles_edit': true};
      expect(
        refusal(
          edit,
          (s) => withRole(s, 'x', const {'tasks_add': true}),
          others: {'x': {}},
        ),
        RoleSaveRefusal.grantsUnheldPermission,
      );
      expect(
        refusal(edit, (s) => withRole(s, 'me', const {})),
        RoleSaveRefusal.ownRole,
      );
      expect(
        refusal(
          edit,
          (s) => withRole(s, 'x', const {}),
          others: {
            'x': {'workspace_delete': true},
          },
        ),
        RoleSaveRefusal.weakensAdmin,
      );
    });

    test('limits how much someone without every permission can save', () {
      const mine = {'roles_edit': true, 'tasks_add': true};
      Map<String, Map<String, bool>> others(int n) => {
        for (var i = 0; i < n; i++) 'x$i': {},
      };
      RoleSetup grantAll(RoleSetup s) => RoleSetup(
        roles: s.roles,
        scheme: s.scheme,
        permissions: {
          for (final id in s.permissions.keys)
            id: id == 'me' ? mine : const {'tasks_add': true},
        },
      );
      expect(refusal(mine, grantAll, others: others(4)), isNull);
      expect(
        refusal(mine, grantAll, others: others(5)),
        RoleSaveRefusal.tooManyChanges,
      );
      expect(
        refusal(
          mine,
          (s) => withRole(s, 'x0', const {'tasks_add': true}),
          others: others(12),
        ),
        RoleSaveRefusal.tooManyRoles,
      );
      expect(
        refusal(
          all,
          (s) => RoleSetup(
            roles: s.roles,
            scheme: s.scheme,
            permissions: {for (final id in s.permissions.keys) id: all},
          ),
          others: others(12),
        ),
        isNull,
      );
    });
  });
}

/// Passes everything to [_db], noting the paths deleted by each batch.
class _RecordingFirestore extends Fake implements FirebaseFirestore {
  _RecordingFirestore(this._db);

  final FakeFirebaseFirestore _db;
  final batches = <List<String>>[];

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _db.collection(path);

  @override
  WriteBatch batch() {
    final paths = <String>[];
    batches.add(paths);
    return _RecordingBatch(_db.batch(), paths);
  }
}

class _RecordingBatch extends Fake implements WriteBatch {
  _RecordingBatch(this._batch, this._paths);

  final WriteBatch _batch;
  final List<String> _paths;

  @override
  void delete(DocumentReference document) {
    _paths.add(document.path);
    _batch.delete(document);
  }

  @override
  Future<void> commit() => _batch.commit();
}
