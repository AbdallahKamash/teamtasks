import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/services/role_rules.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_draft.dart';

void main() {
  const stored = RoleSetup(
    roles: {'admin': 'Admin', 'lead': 'Lead', 'dev': 'Developer'},
    scheme: {'lead': 'admin', 'dev': 'lead'},
    permissions: {
      'admin': {'workspace_delete': true},
      'lead': {'tasks_add': true, 'messages_add': true},
    },
  );
  RoleSetup with_({
    Map<String, String>? roles,
    Map<String, String>? scheme,
    Map<String, dynamic>? permissions,
  }) => RoleSetup(
    roles: roles ?? stored.roles,
    scheme: scheme ?? stored.scheme,
    permissions: permissions ?? stored.permissions,
  );

  test('no permission of a group is a hidden one', () {
    final shown = PermissionGroup.values.expand((g) => g.keys);
    expect(shown, hasLength(11));
    expect(shown.where((k) => k.startsWith('messages')), isEmpty);
  });

  group('applying', () {
    test('touches only what was edited', () {
      final edits = const RoleEdits().setPermission(
        'lead',
        'tasks_edit',
        value: true,
        stored: stored,
      );
      final after = edits.applyTo(stored);
      expect(after.permissions['lead'], {
        'tasks_add': true,
        'messages_add': true,
        'tasks_edit': true,
      });
      expect(after.permissions['admin'], same(stored.permissions['admin']));
      expect(after.permissions.containsKey('dev'), isFalse);
    });

    test('switching there and back is no change', () {
      var edits = const RoleEdits();
      for (final value in [true, false]) {
        edits = edits.setPermission(
          'dev',
          'tasks_add',
          value: value,
          stored: stored,
        );
      }
      expect(edits.changes(stored), isFalse);
      expect(
        const RoleEdits(names: {'dev': ' Developer '}).changes(stored),
        isFalse,
      );
    });

    test('deleting a role removes every trace of it', () {
      final after = const RoleEdits(
        managers: {'dev': 'admin'},
      ).delete('lead').applyTo(stored);
      expect(after.roles.keys, ['admin', 'dev']);
      expect(after.scheme, {'dev': 'admin'});
      expect(after.permissions.keys, ['admin']);
      expect(const RoleEdits().delete('lead').applyTo(stored).scheme, isEmpty);
    });

    test('deleting an unsaved role leaves no edit', () {
      final edits = const RoleEdits(
        added: {'new'},
        names: {'new': 'Designer'},
        managers: {'new': 'lead'},
      ).delete('new');
      expect(edits.changes(stored), isFalse);
      expect(edits.deleted, isEmpty);
    });
  });

  group('rebasing', () {
    test('takes over changes to what was not touched', () {
      const edits = RoleEdits(names: {'dev': 'Engineer'});
      final now = with_(
        roles: {'admin': 'Owner', 'lead': 'Lead', 'dev': 'Developer'},
      );
      final result = edits.rebase(stored, now);
      expect(result.conflicts, isEmpty);
      expect(result.edits.applyTo(now).roles, {
        'admin': 'Owner',
        'lead': 'Lead',
        'dev': 'Engineer',
      });
    });

    test('keeps the user\'s version of what both changed', () {
      const edits = RoleEdits(
        names: {'dev': 'Engineer'},
        managers: {'lead': null},
      );
      final now = with_(
        roles: {...stored.roles, 'dev': 'Coder'},
        scheme: {'lead': 'dev'},
      );
      final result = edits.rebase(stored, now);
      expect(result.conflicts, {'dev', 'lead'});
      expect(result.edits.applyTo(now).roles['dev'], 'Engineer');
      expect(result.edits.applyTo(now).scheme, isEmpty);
    });

    test('drops edits that someone else also made', () {
      const edits = RoleEdits(
        names: {'dev': 'Engineer'},
        permissions: {
          'dev': {'tasks_add': true},
        },
      );
      final now = with_(
        roles: {...stored.roles, 'dev': 'Engineer'},
        permissions: {
          ...stored.permissions,
          'dev': {'tasks_add': true},
        },
      );
      final result = edits.rebase(stored, now);
      expect(result.conflicts, isEmpty);
      expect(result.edits.changes(now), isFalse);
    });

    test('names edited roles that were deleted', () {
      const edits = RoleEdits(
        permissions: {
          'dev': {'tasks_add': true},
        },
      );
      final now = with_(
        roles: {'admin': 'Admin', 'lead': 'Lead'},
        scheme: {'lead': 'admin'},
      );
      final result = edits.rebase(stored, now);
      expect(result.gone, {'Developer'});
      expect(result.edits.changes(now), isFalse);
    });

    test('keeps a role that was only added here', () {
      const edits = RoleEdits(added: {'new'}, names: {'new': 'Designer'});
      final result = edits.rebase(stored, with_(scheme: const {}));
      expect(result.edits.added, {'new'});
      expect(result.gone, isEmpty);
    });
  });

  group('reporting', () {
    test('draws one line per branch, bottom to top', () {
      final setup = with_(
        roles: {...stored.roles, 'qa': 'Tester', 'solo': 'Guest'},
        scheme: {...stored.scheme, 'qa': 'lead', 'solo': 'deleted'},
      );
      expect(reportingLines(setup), [
        ['dev', 'lead', 'admin'],
        ['qa', 'lead', 'admin'],
        ['solo'],
      ]);
      expect(rolesTopDown(setup), ['admin', 'lead', 'dev', 'qa', 'solo']);
    });

    test('shows every role once even when the data goes in circles', () {
      final setup = with_(
        scheme: {'admin': 'lead', 'lead': 'admin', 'dev': 'dev'},
      );
      expect(rolesTopDown(setup).toSet(), stored.roles.keys.toSet());
      expect(
        reportingLines(setup).expand((l) => l).toSet(),
        stored.roles.keys.toSet(),
      );
      expect(hasReportingCircle(setup), isTrue);
      expect(hasReportingCircle(stored), isFalse);
    });
  });
}
