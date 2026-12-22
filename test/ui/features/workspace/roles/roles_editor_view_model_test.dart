import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_draft.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_editor_view_model.dart';

import '../members/people_fixture.dart';

void main() {
  final provider = rolesEditorViewModelProvider('w1');

  Future<ProviderContainer> start(PeopleFixture fixture) async {
    final container = ProviderContainer(
      overrides: [
        ...fixture.overrides,
        clockProvider.overrideWithValue(() => DateTime(2026, 3, 4)),
      ],
      retry: (_, _) => null,
    );
    addTearDown(container.dispose);
    container.listen(provider, (_, _) {});
    await pumpEventQueue();
    return container;
  }

  Map<String, dynamic> role(PeopleFixture fixture, String id) =>
      fixture.saving.saves.last.permissions[id] as Map<String, dynamic>;

  test('saves only the touched keys and keeps messages_*', () async {
    final fixture = PeopleFixture();
    final container = await start(fixture);
    final vm = container.read(provider.notifier)
      ..setPermission('dev', 'tasks_edit', value: true);
    expect(container.read(provider).isDirty, isTrue);
    expect(fixture.saving.saves, isEmpty);

    final result = await vm.save();
    expect(result.ok, isTrue);
    expect(role(fixture, 'dev'), {
      'tasks_add': true,
      'messages_edit': true,
      'tasks_edit': true,
    });
    expect(role(fixture, 'admin'), allGranted());
    await pumpEventQueue();
    expect(container.read(provider).isDirty, isFalse);
    expect(container.read(provider).conflicts, isEmpty);
  });

  test('the draft survives a live change and a refresh', () async {
    final fixture = PeopleFixture();
    final container = await start(fixture);
    final vm = container.read(provider.notifier)
      ..rename('dev', 'Engineer')
      ..setPermission('dev', 'tasks_edit', value: true);

    fixture.workspaces.add(
      fixture.workspaces.value.copyWith(
        name: 'Renamed',
        roles: {...fixture.workspaces.value.roles!, 'lead': 'Captain'},
      ),
    );
    await pumpEventQueue();
    container
      ..invalidate(workspacesProvider)
      ..invalidate(rolePermissionsProvider('w1'))
      ..invalidate(workspaceContextProvider('w1'));
    await pumpEventQueue();

    final state = container.read(provider);
    expect(state.setup.roles['dev'], 'Engineer');
    expect(state.setup.roles['lead'], 'Captain');
    expect(state.isAllowed('dev', 'tasks_edit'), isTrue);
    expect(state.conflicts, isEmpty);

    await vm.save();
    expect(fixture.saving.saves.single.roles!['lead'], 'Captain');
  });

  test('roles added at the same moment are different ones', () async {
    final container = await start(PeopleFixture());
    final vm = container.read(provider.notifier);
    final ids = [
      for (final name in ['Tester', 'Writer', 'Editor']) vm.addRole(name).value,
    ];
    expect(ids.toSet(), hasLength(3));
    final names = container.read(provider).setup.roles;
    expect([for (final id in ids) names[id]], ['Tester', 'Writer', 'Editor']);
  });

  test('a conflict keeps the user\'s version and is reported', () async {
    final fixture = PeopleFixture();
    final container = await start(fixture);
    container.read(provider.notifier).rename('dev', 'Engineer');
    fixture.workspaces.add(
      fixture.workspaces.value.copyWith(
        roles: {...fixture.workspaces.value.roles!, 'dev': 'Coder'},
      ),
    );
    await pumpEventQueue();
    expect(container.read(provider).conflicts, {'dev'});
    expect(container.read(provider).setup.roles['dev'], 'Engineer');
    container.read(provider.notifier).discard();
    expect(container.read(provider).conflicts, isEmpty);
    expect(container.read(provider).setup.roles['dev'], 'Coder');
  });

  test('a refused save keeps the edits', () async {
    final fixture = PeopleFixture()
      ..saving.error = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
    final container = await start(fixture);
    final vm = container.read(provider.notifier)..rename('dev', 'Engineer');
    final result = await vm.save();
    await pumpEventQueue();
    expect(result.feedback!.tone, FeedbackTone.error);
    final state = container.read(provider);
    expect(state.isDirty, isTrue);
    expect(state.saving, isFalse);
    expect(state.setup.roles['dev'], 'Engineer');
    expect(state.stored!.roles['dev'], 'Developer');
    expect(state.conflicts, isEmpty);
  });

  for (final permissionsFirst in [false, true]) {
    test('a refused save loses no edit when it is taken back in two steps, '
        'permissions first: $permissionsFirst', () async {
      final fixture = PeopleFixture()
        ..saving.permissionsRevertFirst = permissionsFirst
        ..saving.error = FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
        );
      final container = await start(fixture);
      final vm = container.read(provider.notifier)
        ..rename('dev', 'Engineer')
        ..setPermission('dev', 'tasks_edit', value: true)
        ..setManager('design', 'lead');
      final added = vm.addRole('Tester').value!;
      vm.setPermission(added, 'tasks_add', value: true);
      final wanted = container.read(provider).setup;

      expect((await vm.save()).ok, isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await pumpEventQueue();

      final state = container.read(provider);
      expect(state.stored!.roles, isNot(contains(added)));
      expect(state.stored!.permissions, isNot(contains(added)));
      expect(state.setup.roles, wanted.roles);
      expect(state.setup.scheme, wanted.scheme);
      expect(state.setup.permissions, wanted.permissions);
      expect(state.conflicts, isEmpty);
      expect(state.gone, isEmpty);

      // Later changes by others are followed again.
      fixture.workspaces.add(
        fixture.workspaces.value.copyWith(
          roles: {...fixture.workspaces.value.roles!, 'lead': 'Captain'},
        ),
      );
      await pumpEventQueue();
      expect(container.read(provider).setup.roles['lead'], 'Captain');
    });
  }

  test('takes over what someone else changed during a save', () async {
    final fixture = PeopleFixture()..saving.gate = Completer();
    final container = await start(fixture);
    final vm = container.read(provider.notifier)..rename('dev', 'Engineer');
    final save = vm.save();
    await pumpEventQueue();
    fixture.workspaces.add(
      fixture.workspaces.value.copyWith(
        roles: {...fixture.workspaces.value.roles!, 'lead': 'Captain'},
      ),
    );
    await pumpEventQueue();
    fixture.saving.gate!.complete();
    expect((await save).ok, isTrue);
    final state = container.read(provider);
    expect(state.setup.roles['lead'], 'Captain');
    expect(state.setup.roles['dev'], 'Engineer');
    expect(state.isDirty, isFalse);
  });

  test('refuses a reporting circle and names both roles', () async {
    final container = await start(PeopleFixture());
    final result = container.read(provider.notifier).setManager('admin', 'dev');
    expect(result.ok, isFalse);
    expect(result.feedback!.message, contains('Developer'));
    expect(result.feedback!.message, contains('Admin'));
    expect(container.read(provider).isDirty, isFalse);
  });

  group('locks', () {
    test('an admin is locked out of their own role only', () async {
      final container = await start(PeopleFixture());
      final state = container.read(provider);
      expect(state.lockOf('admin', 'tasks_add'), PermissionLock.ownRole);
      expect(state.lockOf('dev', 'workspace_delete'), isNull);
      expect(state.canEdit('admin'), isTrue);
      expect(state.canDelete('admin'), isFalse);
    });

    test('a limited editor cannot hand out what they lack', () async {
      final container = await start(PeopleFixture(me: 'omar'));
      final state = container.read(provider);
      expect(state.lockOf('dev', 'tasks_edit'), isNull);
      expect(state.lockOf('dev', 'tasks_delete'), PermissionLock.notHeld);
      expect(state.lockOf('lead', 'tasks_add'), PermissionLock.ownRole);
      expect(state.lockOf('admin', 'tasks_add'), PermissionLock.protectedAdmin);
      expect(state.canAdd, isFalse);
      expect(state.canDelete('dev'), isFalse);

      container
          .read(provider.notifier)
          .setPermission('dev', 'tasks_delete', value: true);
      expect(container.read(provider).isDirty, isFalse);
    });

    test('a member without role permissions may change nothing', () async {
      final container = await start(PeopleFixture(me: 'ahmad'));
      final state = container.read(provider);
      expect(state.canChange, isFalse);
      expect(state.lockOf('design', 'tasks_add'), PermissionLock.readOnly);
    });

    test('roles_add alone sets up the role it adds', () async {
      final fixture = PeopleFixture(
        me: 'omar',
        permissions: {
          'admin': allGranted(),
          'lead': {'roles_add': true, 'tasks_add': true},
        },
      );
      final container = await start(fixture);
      final vm = container.read(provider.notifier);
      final id = vm.addRole('Tester').value!;
      vm
        ..setPermission(id, 'tasks_add', value: true)
        ..setPermission('dev', 'tasks_add', value: true);
      expect(vm.setManager(id, 'lead').ok, isTrue);
      expect(vm.setManager('dev', null).ok, isFalse);
      expect((await vm.save()).ok, isTrue);
      expect(fixture.saving.saves.single.roles![id], 'Tester');
      expect(fixture.saving.saves.single.scheme![id], 'lead');
      expect(role(fixture, id)['tasks_add'], isTrue);
    });
  });

  group('saving is refused in words', () {
    test('for more than four roles at a time', () async {
      final fixture = PeopleFixture(
        me: 'omar',
        roles: {
          'admin': 'Admin',
          'lead': 'Lead',
          for (var i = 0; i < 5; i++) 'r$i': 'Role $i',
        },
        scheme: const {},
      );
      final container = await start(fixture);
      final vm = container.read(provider.notifier);
      for (var i = 0; i < 5; i++) {
        vm.setPermission('r$i', 'tasks_add', value: true);
      }
      final result = await vm.save();
      expect(result.feedback!.message, contains('at most 4 roles'));
      expect(fixture.saving.saves, isEmpty);
    });

    test('for a missing or repeated name', () async {
      final fixture = PeopleFixture();
      final container = await start(fixture);
      final vm = container.read(provider.notifier)..rename('dev', '  ');
      expect((await vm.save()).feedback!.message, 'Enter a name.');
      vm.rename('dev', 'lead');
      expect(
        (await vm.save()).feedback!.message,
        'Another role has this name.',
      );
      expect(fixture.saving.saves, isEmpty);
    });
  });

  group('a role with everything on', () {
    const hidden = ['messages_add', 'messages_edit', 'messages_delete'];
    final visible = [for (final g in PermissionGroup.values) ...g.keys];

    void switchOn(RolesEditorViewModel vm, String roleId, {String? except}) {
      for (final key in visible) {
        if (key != except) vm.setPermission(roleId, key, value: true);
      }
    }

    test('becomes a full admin when new', () async {
      final fixture = PeopleFixture();
      final container = await start(fixture);
      final vm = container.read(provider.notifier);
      final id = vm.addRole('Owner').value!;
      switchOn(vm, id);
      expect((await vm.save()).ok, isTrue);
      expect(role(fixture, id), allGranted());
      await pumpEventQueue();
      expect(container.read(provider).isDirty, isFalse);
    });

    test('becomes a full admin when it existed', () async {
      final fixture = PeopleFixture();
      final container = await start(fixture);
      final vm = container.read(provider.notifier);
      switchOn(vm, 'dev');
      expect((await vm.save()).ok, isTrue);
      expect(role(fixture, 'dev'), allGranted());
    });

    test('does not with one permission off', () async {
      final fixture = PeopleFixture();
      final container = await start(fixture);
      final vm = container.read(provider.notifier);
      final id = vm.addRole('Owner').value!;
      switchOn(vm, id, except: 'tasks_delete');
      switchOn(vm, 'dev', except: 'tasks_delete');
      expect((await vm.save()).ok, isTrue);
      for (final key in hidden) {
        expect(role(fixture, id)[key], isFalse);
      }
      expect(role(fixture, 'dev')['messages_edit'], isTrue);
      expect(role(fixture, 'dev'), isNot(contains('messages_add')));
      expect(role(fixture, 'dev'), isNot(contains('messages_delete')));
    });

    test('does not when the user lacks a hidden permission', () async {
      final fixture = PeopleFixture(
        permissions: {
          'admin': allGranted()..['messages_delete'] = false,
          'dev': {'messages_edit': true},
        },
      );
      final container = await start(fixture);
      final vm = container.read(provider.notifier);
      switchOn(vm, 'dev');
      expect((await vm.save()).ok, isTrue);
      expect(role(fixture, 'dev'), {
        for (final key in visible) key: true,
        'messages_edit': true,
      });
    });
  });

  group('deleting', () {
    test('is refused while members or invitations use the role', () async {
      final fixture = PeopleFixture()..membership.usage['dev'] = 2;
      final container = await start(fixture);
      final vm = container.read(provider.notifier);
      final members = await vm.deleteRole('dev');
      expect(members.feedback!.message, contains('2 people have this role'));
      fixture.membership.usage.clear();
      fixture.inviting.usage['dev'] = 1;
      final invites = await vm.deleteRole('dev');
      expect(invites.feedback!.message, contains('1 pending invitation'));
      expect(container.read(provider).setup.roles, contains('dev'));
      expect(container.read(provider).isBusy, isFalse);
    });

    test('checks again when saving', () async {
      final fixture = PeopleFixture();
      final container = await start(fixture);
      final vm = container.read(provider.notifier);
      expect((await vm.deleteRole('design')).ok, isTrue);
      fixture.membership.usage['design'] = 1;
      expect((await vm.save()).ok, isFalse);
      expect(fixture.saving.saves, isEmpty);
      expect(container.read(provider).isDirty, isTrue);
      fixture.membership.usage.clear();
      expect((await vm.save()).ok, isTrue);
      expect(fixture.saving.saves.single.roles, isNot(contains('design')));
      expect(
        fixture.saving.saves.single.permissions,
        isNot(contains('design')),
      );
    });

    test('an unsaved role goes without asking the server', () async {
      final fixture = PeopleFixture();
      final container = await start(fixture);
      final vm = container.read(provider.notifier);
      final id = vm.addRole('Tester').value!;
      expect((await vm.deleteRole(id)).ok, isTrue);
      expect(fixture.membership.usageChecks, 0);
      expect(container.read(provider).isDirty, isFalse);
    });
  });

  test('changes are not accepted while saving', () async {
    final fixture = PeopleFixture()..saving.gate = Completer();
    final container = await start(fixture);
    final vm = container.read(provider.notifier)..rename('dev', 'Engineer');
    final save = vm.save();
    await pumpEventQueue();
    expect(container.read(provider).saving, isTrue);
    vm.rename('dev', 'Other');
    fixture.saving.gate!.complete();
    expect((await save).ok, isTrue);
    expect(container.read(provider).setup.roles['dev'], 'Engineer');
  });
}
