import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/repositories/workspace_repository.dart';
import 'package:teamtasks/models/workspace_model.dart';

void main() {
  test('inviteId is {workspaceId}_{lowercased email}, matching the rules', () {
    expect(
      WorkspaceRepository.inviteId('w1', '  Sam@Example.Test '),
      'w1_sam@example.test',
    );
  });

  group('saving a workspace only writes the fields that screen owns', () {
    late FakeFirebaseFirestore db;
    late WorkspaceRepository repo;

    // The copy the screen loaded earlier.
    final loaded = WorkspaceModel(
      id: 'w1',
      name: 'Old name',
      color: '#7C3AED',
      createdAt: DateTime(2026),
      roles: const {'r1': 'Admin'},
      scheme: const {},
    );

    setUp(() async {
      db = FakeFirebaseFirestore();
      repo = WorkspaceRepository(db);
      // Meanwhile someone renamed it and added a role.
      await db.collection('workspaces').doc('w1').set({
        ...loaded.toJson(),
        'name': 'Renamed elsewhere',
        'roles': {'r1': 'Admin', 'r2': 'Added elsewhere'},
        'rolePermissions': {
          'r1': {'tasks_add': true},
        },
      });
    });

    Future<Map<String, dynamic>> stored() async =>
        (await db.collection('workspaces').doc('w1').get()).data()!;

    test('editing details keeps roles changed elsewhere', () async {
      await repo.updateWorkspace(
        loaded.copyWith(description: 'New description'),
      );
      final data = await stored();
      expect(data['description'], 'New description');
      expect((data['roles'] as Map)['r2'], 'Added elsewhere');
    });

    test('saving roles keeps a name changed elsewhere', () async {
      await repo.updateWorkspaceSchemeAndPermissions(
        loaded.copyWith(roles: const {'r1': 'Owner'}),
        {
          'r1': {'tasks_add': true, 'tasks_edit': true},
        },
      );
      final data = await stored();
      expect(data['name'], 'Renamed elsewhere');
      expect((data['roles'] as Map)['r1'], 'Owner');
      expect(
        ((data['rolePermissions'] as Map)['r1'] as Map)['tasks_edit'],
        true,
      );
    });
  });
}
