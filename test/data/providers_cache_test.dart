import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/data/repositories/workspace_repository.dart';
import 'package:teamtasks/models/task_model.dart';

class _FakeUser extends Fake implements User {
  _FakeUser(this._uid);
  final String _uid;

  @override
  String get uid => _uid;
}

class _FakeTaskRepo extends Fake implements TaskRepository {
  int watchCalls = 0;

  @override
  Stream<List<TaskModel>> watchAssignedTasks(
    String workspaceId,
    String userId,
  ) {
    watchCalls++;
    return Stream.value([
      TaskModel(
        id: 't1',
        workspaceId: workspaceId,
        title: 'مهمة محفوظة',
        description: '',
        type: 'normal',
        creatorId: userId,
        assigneeId: userId,
        workerId: userId,
        status: 'assigned',
        createdAt: DateTime(2026),
      ),
    ]);
  }
}

void main() {
  group('Firestore persistence & KeepAlive stream caching', () {
    test(
      'rolePermissionsFromDoc handles current, legacy, and null maps safely',
      () {
        expect(WorkspaceRepository.rolePermissionsFromDoc(null), isEmpty);
        expect(
          WorkspaceRepository.rolePermissionsFromDoc({
            'rolePermissions': {
              'r1': {'tasks_add': true},
            },
          }),
          {
            'r1': {'tasks_add': true},
          },
        );
        expect(
          WorkspaceRepository.rolePermissionsFromDoc({
            'permissions': {
              'r2': {'people_edit': true},
            },
          }),
          {
            'r2': {'people_edit': true},
          },
        );
      },
    );

    test(
      'assignedTasksProvider keeps cached stream alive across listener cancel/resubscribe and clears on logout',
      () async {
        final authCtrl = StreamController<User?>.broadcast();
        final fakeRepo = _FakeTaskRepo();

        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((_) => authCtrl.stream),
            taskRepositoryProvider.overrideWithValue(fakeRepo),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await authCtrl.close();
        });

        final authSub = container.listen(authStateProvider, (_, _) {});
        addTearDown(authSub.close);

        authCtrl.add(_FakeUser('u1'));
        await Future<void>.delayed(Duration.zero);

        final sub1 = container.listen(assignedTasksProvider('w1'), (_, _) {});
        await Future<void>.delayed(Duration.zero);
        expect(container.read(assignedTasksProvider('w1')).value?.length, 1);
        expect(fakeRepo.watchCalls, 1);

        // Cancel active listener -> provider stays alive for warm re-entry.
        sub1.close();
        await Future<void>.delayed(Duration.zero);

        final sub2 = container.listen(assignedTasksProvider('w1'), (_, _) {});
        expect(container.read(assignedTasksProvider('w1')).value?.length, 1);
        expect(fakeRepo.watchCalls, 1);
        sub2.close();

        // Auth sign-out immediately resets tasks stream to empty list.
        authCtrl.add(null);
        await Future<void>.delayed(Duration.zero);
        final sub3 = container.listen(assignedTasksProvider('w1'), (_, _) {});
        await Future<void>.delayed(Duration.zero);
        expect(container.read(assignedTasksProvider('w1')).value, isEmpty);
        sub3.close();
      },
    );
  });
}
