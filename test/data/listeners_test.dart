import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/invitation_providers.dart';
import 'package:teamtasks/data/providers/notification_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/membership_repository.dart';
import 'package:teamtasks/data/repositories/notification_repository.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/data/repositories/workspace_repository.dart';
import 'package:teamtasks/data/services/shared_queries.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';

import '../helpers/fakes.dart';

void main() {
  group('SharedQueries', () {
    late SharedQueries<int> queries;
    late List<StreamController<int>> opened;
    late int cancelled;

    setUp(() {
      queries = SharedQueries();
      opened = [];
      cancelled = 0;
    });

    Stream<int> watch() => queries.watch('key', () {
      // ignore: close_sinks, ends with its listener like a Firestore query
      final controller = StreamController<int>(onCancel: () => cancelled++);
      opened.add(controller);
      return controller.stream;
    });

    test('one query serves everyone and closes after the last', () async {
      final a = <int>[];
      final b = <int>[];
      final first = watch().listen(a.add);
      opened.single.add(1);
      await pumpEventQueue();
      final second = watch().listen(b.add);
      await pumpEventQueue();
      expect(a, [1]);
      expect(b, [1], reason: 'late ones get the latest value');
      opened.single.add(2);
      await pumpEventQueue();
      expect((a.last, b.last, opened.length), (2, 2, 1));

      await first.cancel();
      expect(cancelled, 0);
      await second.cancel();
      expect(cancelled, 1);

      final third = watch().listen(a.add);
      await pumpEventQueue();
      expect(opened, hasLength(2));
      expect(a, [1, 2], reason: 'nothing old from a closed query');
      await third.cancel();
    });

    test('a failed query is opened again, also while others hold it', () async {
      final events = <Object>[];
      final stale = watch().listen(events.add, onError: events.add);
      opened.single.addError('refused');
      await pumpEventQueue();
      expect(events, ['refused']);

      final retry = watch().listen(events.add);
      expect(opened, hasLength(2));
      await stale.cancel();
      opened.last.add(1);
      await pumpEventQueue();
      expect(events, ['refused', 1]);
      final joined = watch().listen((_) {});
      expect(opened, hasLength(2));
      await joined.cancel();
      await retry.cancel();
      expect(cancelled, 2);
    });
  });

  group('repositories', () {
    late _CountingDb db;

    setUp(() async {
      db = _CountingDb();
      for (final id in ['w1', 'w2']) {
        await db.doc('workspaces/$id').set({
          'name': id,
          'createdAt': '2026-01-01T00:00:00.000',
          'rolePermissions': {id: <String, dynamic>{}},
        });
      }
      await db.doc('workspaces/w1/members/u1').set({
        'uid': 'u1',
        'roleId': 'r1',
      });
      await db.doc('workspaces/w2/members/u1').set({'uid': 'u1'});
      db.queries.clear();
    });

    test('ids and roles of the user come from one query', () async {
      final repository = MembershipRepository(db);
      final events = <Object>[];
      repository.watchWorkspaceIds('u1').listen(events.add);
      repository.watchMyRoleIds('u1').listen(events.add);
      await pumpEventQueue();
      expect(
        events,
        unorderedEquals(<Object>[
          ['w1', 'w2'],
          {'w1': 'r1', 'w2': null},
        ]),
      );
      expect(db.queries.where((q) => q == 'group members'), hasLength(1));
    });

    test('workspaces and their permissions come from one query', () async {
      final repository = WorkspaceRepository(db);
      const ids = ['w1', 'w2'];
      final lists = <int>[];
      final roles = <Object>[];
      repository.watchWorkspacesByIds(ids).listen((l) => lists.add(l.length));
      for (final id in ids) {
        repository.watchRolePermissions(id, among: ids).listen(roles.add);
      }
      await pumpEventQueue();
      expect(lists, [2]);
      expect(
        roles,
        unorderedEquals(<Object>[
          {'w1': <String, dynamic>{}},
          {'w2': <String, dynamic>{}},
        ]),
      );
      expect(db.queries, ['workspaces']);
    });
  });

  test('a cold start to Today opens six listeners', () async {
    final db = _CountingDb();
    final memberLists = <String>[];
    for (final id in ['w1', 'w2']) {
      await db.doc('workspaces/$id').set({
        'name': id,
        'createdAt': '2026-01-01T00:00:00.000',
        'rolePermissions': {
          'r1': {'tasks_add': true},
        },
      });
      await db.doc('workspaces/$id/members/u1').set({
        'uid': 'u1',
        'roleId': 'r1',
      });
    }
    SharedPreferences.setMockInitialValues({});
    final c = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        fbAuthProvider.overrideWithValue(FakeAuth(FakeUser('u1'))),
        fbFirestoreProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
        workspaceMembersProvider.overrideWith((ref, id) {
          memberLists.add(id);
          return Stream.value(const []);
        }),
      ],
    );
    db.queries.clear();
    // What the shell and an empty Today watch.
    c.listen(currentUserDataProvider, (_, _) {});
    c.listen(currentUserPermissionsProvider, (_, _) {});
    c.listen(unreadNotificationsCountProvider, (_, _) {});
    c.listen(
      Provider((ref) {
        final id = ref.watch(selectedWorkspaceProvider.select((w) => w?.id));
        return id == null ? null : ref.watch(todayGroupsProvider(id)).value;
      }),
      (_, _) {},
    );
    await pumpEventQueue(times: 100);
    expect(c.read(currentUserPermissionsProvider).value?.tasks.add, isTrue);
    expect(memberLists, isEmpty);
    // The legacy index is only named, and listened to if the query fails. The
    // fake looks through each members collection to answer the group query.
    expect(
      db.queries.where(
        (q) => q != 'users_workspaces' && !q.endsWith('/members'),
      ),
      unorderedEquals([
        'users',
        'group members',
        'workspaces',
        'pending_assignments',
        'notifications',
        'tasks',
      ]),
    );
  });

  group('providers', () {
    late FakeFirebaseFirestore db;
    late SharedPreferences prefs;
    late _Memberships memberships;
    late _Workspaces workspaces;
    late _Tasks tasks;
    late ProviderContainer c;

    Future<void> addWorkspace(String id, {String? role = 'r1'}) async {
      await db.doc('workspaces/$id').set({
        'name': id,
        'color': '#000000',
        'createdAt': '2026-01-01T00:00:00.000',
        'roles': {'r1': 'Admin', 'r2': 'Guest'},
        'rolePermissions': {
          'r1': {'tasks_add': true},
          'r2': {'tasks_add': false},
        },
      });
      await db.doc('workspaces/$id/members/u1').set({
        'uid': 'u1',
        'email': 'u1@test.com',
        'displayName': 'Ann',
        'roleId': role,
        'joinedAt': '2026-01-01T00:00:00.000',
      });
      memberships.setRole(id, role);
    }

    setUp(() async {
      db = FakeFirebaseFirestore();
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      memberships = _Memberships(db);
      workspaces = _Workspaces(db);
      tasks = _Tasks(db);
      await addWorkspace('w1');
      await addWorkspace('w2', role: null);
      c = ProviderContainer.test(
        retry: (_, _) => null,
        overrides: [
          fbFirestoreProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          authStateProvider.overrideWith((_) => Stream.value(FakeUser('u1'))),
          membershipRepositoryProvider.overrideWithValue(memberships),
          workspaceRepositoryProvider.overrideWithValue(workspaces),
          taskRepositoryProvider.overrideWithValue(tasks),
        ],
      );
      await c.read(selectedWorkspaceIdProvider.notifier).select('w1');
    });

    bool? mayAddTasks() =>
        c.read(currentUserPermissionsProvider).value?.tasks.add;

    test('a new role is not a new list of workspaces', () async {
      c.listen(workspaceIdsProvider, (_, _) {});
      c.listen(myRoleIdsProvider, (_, _) {});
      await pumpEventQueue();
      expect(c.read(workspaceIdsProvider).value, ['w1', 'w2']);
      expect(c.read(myRoleIdsProvider).value, {'w1': 'r1', 'w2': null});

      final ids = <Object?>[];
      c.listen(workspaceIdsProvider, (_, next) => ids.add(next));
      memberships.setRole('w1', 'r2');
      await pumpEventQueue();
      expect(c.read(myRoleIdsProvider).value, {'w1': 'r2', 'w2': null});
      expect(ids, isEmpty, reason: 'the same workspaces as before');
    });

    test('permissions follow the role without reading the members', () async {
      c.listen(currentUserPermissionsProvider, (_, _) {});
      c.listen(myRoleIdProvider('w1'), (_, _) {});
      await pumpEventQueue();
      expect(mayAddTasks(), isTrue);
      expect(c.read(myRoleIdProvider('w1')), 'r1');

      memberships.setRole('w1', 'r2');
      await pumpEventQueue();
      expect(mayAddTasks(), isFalse);

      await db.doc('workspaces/w1').update({
        'rolePermissions': {
          'r2': {'tasks_add': true},
        },
      });
      await pumpEventQueue();
      expect(mayAddTasks(), isTrue);
      expect(memberships.memberLists, isEmpty);
    });

    test('the members tell the role when the records cannot', () async {
      memberships.roleIdsError = StateError('refused');
      c.listen(currentUserPermissionsProvider, (_, _) {});
      await pumpEventQueue();
      expect(mayAddTasks(), isTrue);
      expect(memberships.memberLists, ['w1']);
    });

    test('role permissions share the listener of the list', () async {
      c.listen(rolePermissionsProvider('w1'), (_, _) {});
      c.listen(rolePermissionsProvider('w2'), (_, _) {});
      await pumpEventQueue();
      expect(c.read(rolePermissionsProvider('w1')).value, hasLength(2));
      expect(workspaces.rolesAmong, {
        'w1': ['w1', 'w2'],
        'w2': ['w1', 'w2'],
      });
    });

    test('a workspace outside the list is read by itself', () async {
      await db.doc('workspaces/w3').set({
        'rolePermissions': {'r1': <String, dynamic>{}},
      });
      c.listen(rolePermissionsProvider('w3'), (_, _) {});
      c.listen(rolePermissionsProvider('gone'), (_, _) {});
      await pumpEventQueue();
      expect(c.read(rolePermissionsProvider('w3')).value, hasLength(1));
      expect(c.read(rolePermissionsProvider('gone')).value, isEmpty);
      expect(workspaces.rolesAmong, {'w3': null, 'gone': null});
    });

    test('joining a workspace keeps what is shown of the others', () async {
      final seen = <bool>[];
      c.listen(
        rolePermissionsProvider('w1'),
        (_, next) => seen.add(next.hasValue),
      );
      await pumpEventQueue();
      seen.clear();
      await addWorkspace('w3');
      await pumpEventQueue();
      expect(c.read(workspacesProvider).value, hasLength(3));
      expect(c.read(rolePermissionsProvider('w1')).value, hasLength(2));
      expect(seen, everyElement(isTrue));
      expect(workspaces.rolesAmong['w1'], ['w1', 'w2', 'w3']);
    });

    test('renaming the workspace opens no listener again', () async {
      // As the screens do: the tasks of whichever workspace is selected.
      final shown = Provider((ref) {
        final id = ref.watch(selectedWorkspaceProvider.select((w) => w?.id));
        if (id == null) return null;
        ref.watch(workspaceContextProvider(id));
        return ref.watch(myOpenTasksProvider(id)).value;
      });
      c.listen(shown, (_, _) {});
      c.listen(currentUserPermissionsProvider, (_, _) {});
      await pumpEventQueue();
      List<int> opened() => [
        tasks.openLists,
        memberships.memberLists.length,
        memberships.idLists,
        workspaces.lists,
        workspaces.roleLists,
      ];
      final before = opened();
      expect(before.take(4), [1, 1, 1, 1]);

      await db.doc('workspaces/w1').update({'name': 'Renamed'});
      await pumpEventQueue();
      expect(c.read(selectedWorkspaceProvider)?.name, 'Renamed');
      expect(
        c.read(workspaceContextProvider('w1')).value?.workspace.name,
        'Renamed',
      );
      expect(opened(), before);
    });

    test('retrying a failed list reads it again', () async {
      workspaces.failure = StateError('offline');
      c.listen(workspacesProvider, (_, _) {});
      c.listen(rolePermissionsProvider('w1'), (_, _) {});
      await pumpEventQueue();
      expect(c.read(workspacesProvider).hasError, isTrue);

      workspaces.failure = null;
      c.invalidate(workspacesProvider);
      await pumpEventQueue();
      expect(c.read(workspacesProvider).value, hasLength(2));
    });

    test('roles recover when only the ids are retried', () async {
      c.listen(workspaceIdsProvider, (_, _) {});
      c.listen(currentUserPermissionsProvider, (_, _) {});
      await pumpEventQueue();
      expect(mayAddTasks(), isTrue);

      memberships.fail(StateError('refused'));
      await pumpEventQueue();
      expect(c.read(workspaceIdsProvider).hasError, isTrue);

      memberships.recover();
      c.invalidate(workspaceIdsProvider);
      await pumpEventQueue();
      memberships.setRole('w1', 'r2');
      await pumpEventQueue();
      expect(c.read(myRoleIdsProvider).value?['w1'], 'r2');
      expect(mayAddTasks(), isFalse);
    });

    test('role permissions do without a list that failed', () async {
      workspaces.failure = StateError('refused');
      c.listen(rolePermissionsProvider('w1'), (_, _) {});
      await pumpEventQueue();
      expect(c.read(workspacesProvider).hasError, isTrue);
      expect(c.read(rolePermissionsProvider('w1')).value, hasLength(2));
      expect(workspaces.rolesAmong, {'w1': null});

      workspaces.failure = null;
      c.invalidate(workspacesProvider);
      await pumpEventQueue();
      expect(c.read(rolePermissionsProvider('w1')).value, hasLength(2));
      expect(workspaces.rolesAmong, {
        'w1': ['w1', 'w2'],
      });
    });
  });
}

/// Counts the queries, by the collection they start from.
class _CountingDb extends FakeFirebaseFirestore {
  final queries = <String>[];

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) {
    queries.add(path);
    return super.collection(path);
  }

  @override
  CollectionReference<Map<String, dynamic>> collectionGroup(String path) {
    queries.add('group $path');
    return super.collectionGroup(path);
  }
}

/// The fake Firestore does not update live collection-group queries, so the
/// user's own records are set with [setRole].
class _Memberships extends MembershipRepository {
  _Memberships(super.firestore);

  BehaviorSubject<Map<String, String?>> _own = BehaviorSubject.seeded(const {});
  Map<String, String?> _roles = const {};

  void setRole(String workspaceId, String? roleId) =>
      _own.add(_roles = {..._roles, workspaceId: roleId});

  void fail(Error error) => _own.addError(error);

  /// Only for new listeners: one that failed gets nothing more.
  void recover() => _own = BehaviorSubject.seeded(_roles);

  int idLists = 0;
  final memberLists = <String>[];
  Error? roleIdsError;

  @override
  Stream<List<String>> watchWorkspaceIds(String userId) {
    idLists++;
    return _own.map((roles) => roles.keys.toList()).distinctByValue();
  }

  @override
  Stream<Map<String, String?>> watchMyRoleIds(String userId) =>
      switch (roleIdsError) {
        final error? => Stream.error(error),
        null => _own,
      };

  @override
  Stream<List<WorkspaceMemberModel>> watchWorkspaceMembers(String id) {
    memberLists.add(id);
    return super.watchWorkspaceMembers(id);
  }
}

class _Workspaces extends WorkspaceRepository {
  _Workspaces(super.firestore);

  int lists = 0;
  int roleLists = 0;
  Error? failure;

  /// The `among` of the latest call for each workspace.
  final rolesAmong = <String, List<String>?>{};

  @override
  Stream<List<WorkspaceModel>> watchWorkspacesByIds(List<String> ids) {
    lists++;
    if (failure case final error?) return Stream.error(error);
    return super.watchWorkspacesByIds(ids);
  }

  @override
  Stream<Map<String, dynamic>> watchRolePermissions(
    String workspaceId, {
    List<String>? among,
  }) {
    roleLists++;
    rolesAmong[workspaceId] = among;
    if (failure case final error? when among != null) {
      return Stream.error(error);
    }
    return super.watchRolePermissions(workspaceId, among: among);
  }
}

class _Tasks extends TaskRepository {
  _Tasks(FakeFirebaseFirestore db) : super(db, NotificationRepository(db));

  int openLists = 0;

  @override
  Stream<List<TaskModel>> watchMyOpenTasks(String workspaceId, String userId) {
    openLists++;
    return super.watchMyOpenTasks(workspaceId, userId);
  }
}
