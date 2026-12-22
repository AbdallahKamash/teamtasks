import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';

class _FakeUser extends Fake implements User {
  @override
  String get uid => 'dev';
}

void main() {
  late FakeFirebaseFirestore db;
  late SharedPreferences prefs;

  ProviderContainer container() => ProviderContainer.test(
    retry: (_, _) => null,
    overrides: [
      fbFirestoreProvider.overrideWithValue(db),
      sharedPreferencesProvider.overrideWithValue(prefs),
      authStateProvider.overrideWith((_) => Stream.value(_FakeUser())),
    ],
  );

  Future<void> addWorkspace(
    String id, {
    required Map<String, String> members,
    Map<String, String> scheme = const {'r_dev': 'r_lead'},
  }) async {
    await db.collection('workspaces').doc(id).set({
      'id': id,
      'name': id,
      'color': '#000000',
      'createdAt': '2026-01-01T00:00:00.000',
      'roles': {'r_dev': 'Developer', 'r_lead': 'Lead'},
      'scheme': scheme,
      'rolePermissions': {
        'r_dev': {'tasks_add': true},
        'r_lead': {'tasks_edit': true},
      },
    });
    for (final MapEntry(key: uid, value: role) in members.entries) {
      await db.collection('workspaces/$id/members').doc(uid).set({
        'uid': uid,
        'email': '$uid@test.com',
        'displayName': 'Name of $uid',
        'roleId': role,
        'joinedAt': '2026-01-01T00:00:00.000',
      });
    }
  }

  setUp(() async {
    db = FakeFirebaseFirestore();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  group('workspaceContextProvider', () {
    test('describes a workspace that is not the selected one', () async {
      await addWorkspace('w1', members: {'dev': 'r_lead'});
      await addWorkspace('w2', members: {'dev': 'r_dev', 'ann': 'r_lead'});
      final c = container();
      c.listen(selectedWorkspaceProvider, (_, _) {});
      await c.read(selectedWorkspaceIdProvider.notifier).select('w1');
      c.listen(workspaceContextProvider('w2'), (_, _) {});

      final context = await c.read(workspaceContextProvider('w2').future);

      expect(context.workspace.id, 'w2');
      expect(context.roleId, 'r_dev');
      expect(context.permissions.tasks.add, isTrue);
      expect(context.permissions.tasks.edit, isFalse);
      expect(context.reviewers.map((m) => m.uid), ['ann']);
      expect(context.completesDirectly, isFalse);
      expect(context.actor?.name, 'Name of dev');
      expect(context.actor?.workspaceId, 'w2');
      expect(context.actor?.memberIds, {'dev', 'ann'});
    });

    test('follows members joining and leaving', () async {
      await addWorkspace('w1', members: {'dev': 'r_dev', 'ann': 'r_lead'});
      final c = container();
      c.listen(workspaceContextProvider('w1'), (_, _) {});
      await c.read(workspaceContextProvider('w1').future);

      await db.doc('workspaces/w1/members/ann').delete();
      await pumpEventQueue();

      final context = c.read(workspaceContextProvider('w1')).requireValue;
      expect(context.reviewers, isEmpty);
      // The manager role still exists, so work is not completed directly.
      expect(context.completesDirectly, isFalse);
    });

    test('fails for a workspace that does not exist', () async {
      await addWorkspace('w1', members: {'dev': 'r_dev'});
      final c = container();
      c.listen(workspaceContextProvider('nope'), (_, _) {});
      await pumpEventQueue();
      expect(
        c.read(workspaceContextProvider('nope')).error,
        isA<NotAWorkspaceMember>(),
      );
    });

    test('fails, and does not hang, when members cannot be loaded', () async {
      await addWorkspace('w1', members: {'dev': 'r_dev'});
      final c = ProviderContainer.test(
        retry: (_, _) => null,
        overrides: [
          fbFirestoreProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          authStateProvider.overrideWith((_) => Stream.value(_FakeUser())),
          workspaceMembersProvider(
            'w1',
          ).overrideWith((_) => Stream.error(Exception('offline'))),
        ],
      );
      c.listen(workspaceContextProvider('w1'), (_, _) {});
      await pumpEventQueue();
      final state = c.read(workspaceContextProvider('w1'));
      expect(state.hasError, isTrue);
      expect(state.hasValue, isFalse);
    });
  });

  group('workspaceSelectionProvider', () {
    Future<WorkspaceSelection> selectionFor(
      Stream<List<WorkspaceModel>> workspaces,
    ) async {
      final c = ProviderContainer.test(
        retry: (_, _) => null,
        overrides: [
          fbFirestoreProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          authStateProvider.overrideWith((_) => Stream.value(_FakeUser())),
          workspacesProvider.overrideWith((_) => workspaces),
        ],
      );
      c.listen(workspaceSelectionProvider, (_, _) {});
      await pumpEventQueue();
      return c.read(workspaceSelectionProvider);
    }

    test('tells loading, failed, none and selected apart', () async {
      final workspace = WorkspaceModel(
        id: 'w1',
        name: 'Team',
        color: '#000000',
        createdAt: DateTime(2026),
      );
      expect(
        await selectionFor(const Stream.empty()),
        isA<WorkspaceSelectionLoading>(),
      );
      expect(
        await selectionFor(Stream.error(Exception('offline'))),
        isA<WorkspaceSelectionFailed>(),
      );
      expect(await selectionFor(Stream.value([])), isA<NoWorkspace>());
      expect(
        await selectionFor(Stream.value([workspace])),
        isA<WorkspaceSelected>().having((s) => s.workspace.id, 'id', 'w1'),
      );
    });
  });
}
