import 'package:flutter/foundation.dart';
import 'package:teamtasks/data/services/role_rules.dart';
import 'package:teamtasks/domain/models/permissions_model.dart';
import 'package:teamtasks/domain/services/hierarchy_service.dart';

/// The permissions the roles screen shows, by group. The three `messages_*`
/// ones are left out because no feature uses them; saving keeps them as they
/// are.
enum PermissionGroup {
  workspace(['workspace_edit', 'workspace_delete']),
  tasks(['tasks_add', 'tasks_edit', 'tasks_delete']),
  roles(['roles_add', 'roles_edit', 'roles_delete']),
  people(['people_add', 'people_edit', 'people_delete']);

  const PermissionGroup(this.keys);

  final List<String> keys;
}

/// Changes to the stored roles that have not been saved.
///
/// Only what the user touched is in here. Everything else always comes from
/// the stored roles, so a change made by someone else shows up at once and is
/// never overwritten by a save.
@immutable
class RoleEdits {
  const RoleEdits({
    this.added = const {},
    this.deleted = const {},
    this.names = const {},
    this.managers = const {},
    this.permissions = const {},
  });

  /// Ids of new roles; their names are in [names].
  final Set<String> added;
  final Set<String> deleted;

  /// Role id to its new name, as typed.
  final Map<String, String> names;

  /// Role id to its new manager role; null for none.
  final Map<String, String?> managers;

  /// Role id to the permissions switched, by key.
  final Map<String, Map<String, bool>> permissions;

  RoleEdits copyWith({
    Set<String>? added,
    Set<String>? deleted,
    Map<String, String>? names,
    Map<String, String?>? managers,
    Map<String, Map<String, bool>>? permissions,
  }) => RoleEdits(
    added: added ?? this.added,
    deleted: deleted ?? this.deleted,
    names: names ?? this.names,
    managers: managers ?? this.managers,
    permissions: permissions ?? this.permissions,
  );

  /// Without anything about the roles in [ids].
  RoleEdits without(Set<String> ids) => RoleEdits(
    added: added.difference(ids),
    deleted: deleted.difference(ids),
    names: {...names}..removeWhere((id, _) => ids.contains(id)),
    managers: {...managers}
      ..removeWhere((id, to) => ids.contains(id) || ids.contains(to)),
    permissions: {...permissions}..removeWhere((id, _) => ids.contains(id)),
  );

  /// Deletes [id]. A role that was never saved just disappears.
  RoleEdits delete(String id) {
    final rest = without({id});
    return added.contains(id)
        ? rest
        : rest.copyWith(deleted: {...rest.deleted, id});
  }

  RoleEdits setPermission(
    String id,
    String key, {
    required bool value,
    required RoleSetup stored,
  }) {
    final role = {...?permissions[id]};
    if (grantedPermissions(stored.permissions, id).contains(key) == value) {
      role.remove(key);
    } else {
      role[key] = value;
    }
    final next = {...permissions, id: role};
    if (role.isEmpty) next.remove(id);
    return copyWith(permissions: next);
  }

  /// [stored] with these edits. Permission maps keep every key they had and
  /// roles nobody touched keep the very same map.
  RoleSetup applyTo(RoleSetup stored) => RoleSetup(
    roles: {
      for (final MapEntry(:key, :value) in stored.roles.entries)
        if (!deleted.contains(key)) key: names[key]?.trim() ?? value,
      for (final id in added) id: names[id]?.trim() ?? '',
    },
    scheme: {
      for (final MapEntry(:key, :value) in stored.scheme.entries)
        if (!managers.containsKey(key) &&
            !deleted.contains(key) &&
            !deleted.contains(value))
          key: value,
      for (final MapEntry(:key, :value) in managers.entries) key: ?value,
    },
    permissions: {
      for (final MapEntry(:key, :value) in stored.permissions.entries)
        if (!deleted.contains(key))
          key: switch (permissions[key]) {
            null => value,
            final changed => <String, dynamic>{
              if (value is Map) ...value.cast<String, dynamic>(),
              ...changed,
            },
          },
      for (final MapEntry(:key, :value) in permissions.entries)
        if (!stored.permissions.containsKey(key) && !added.contains(key))
          key: value,
      for (final id in added)
        id: {...defaultPermissionMap(), ...?permissions[id]},
    },
  );

  /// Whether applying these edits to [stored] changes anything.
  bool changes(RoleSetup stored) {
    if (added.isNotEmpty || deleted.isNotEmpty || permissions.isNotEmpty) {
      return true;
    }
    return !sameRoles(applyTo(stored), stored);
  }

  /// Carries these edits over when the stored roles go from [before] to
  /// [after].
  ///
  /// `edits` drops what is no longer an edit. `conflicts` are the roles where
  /// someone else changed the very thing the user changed, to something else;
  /// the user's version stays. `gone` are edited roles that no longer exist,
  /// by their last name.
  ({RoleEdits edits, Set<String> conflicts, Set<String> gone}) rebase(
    RoleSetup before,
    RoleSetup after,
  ) {
    final removed = before.roles.keys.toSet().difference(
      after.roles.keys.toSet(),
    )..removeAll(added);
    final gone = {
      for (final id in removed)
        if (names.containsKey(id) ||
            managers.containsKey(id) ||
            permissions.containsKey(id))
          names[id]?.trim() ?? before.roles[id]!,
    };
    final kept = without(removed);
    final conflicts = <String>{};

    final nextNames = {...kept.names};
    for (final MapEntry(key: id, value: name) in kept.names.entries) {
      if (added.contains(id)) continue;
      final was = before.roles[id];
      final now = after.roles[id];
      if (name.trim() == now || name.trim() == was) {
        nextNames.remove(id);
      } else if (was != now) {
        conflicts.add(id);
      }
    }
    final nextManagers = {...kept.managers};
    for (final MapEntry(key: id, value: manager) in kept.managers.entries) {
      if (added.contains(id)) continue;
      final was = before.scheme[id];
      final now = after.scheme[id];
      if (manager == now || manager == was) {
        nextManagers.remove(id);
      } else if (was != now) {
        conflicts.add(id);
      }
    }
    // A switch has two positions: when someone else moves it, it lands where
    // the user already put it.
    final nextPermissions = <String, Map<String, bool>>{};
    for (final MapEntry(key: id, value: role) in kept.permissions.entries) {
      final stored = grantedPermissions(after.permissions, id);
      final open = {
        for (final MapEntry(:key, :value) in role.entries)
          if (stored.contains(key) != value) key: value,
      };
      if (open.isNotEmpty) nextPermissions[id] = open;
    }
    return (
      edits: kept.copyWith(
        names: nextNames,
        managers: nextManagers,
        permissions: nextPermissions,
      ),
      conflicts: conflicts,
      gone: gone,
    );
  }
}

/// [setup] with the hidden permissions granted to every role that has all the
/// visible ones, so that "everything on" makes a full admin to the security
/// rules too.
///
/// Only when [mine], what the user may do, is every permission: nobody grants
/// what they lack, and the rules limit how much anyone else changes at once.
/// Never takes a hidden permission away.
RoleSetup completeFullAdmins(RoleSetup setup, Set<String> mine) {
  if (!mine.containsAll(allPermissionKeys)) return setup;
  final visible = {for (final group in PermissionGroup.values) ...group.keys};
  return RoleSetup(
    roles: setup.roles,
    scheme: setup.scheme,
    permissions: {
      for (final MapEntry(key: id, :value) in setup.permissions.entries)
        id: switch (grantedPermissions(setup.permissions, id)) {
          final held
              when value is Map &&
                  held.containsAll(visible) &&
                  !held.containsAll(allPermissionKeys) =>
            <String, dynamic>{
              ...value.cast<String, dynamic>(),
              for (final key in allPermissionKeys) key: true,
            },
          _ => value,
        },
    },
  );
}

/// Whether both hold the same roles, reporting to the same ones.
bool sameRoles(RoleSetup a, RoleSetup b) =>
    mapEquals(a.roles, b.roles) && mapEquals(a.scheme, b.scheme);

/// Whether both hold the same stored permissions, hidden ones included.
bool samePermissions(RoleSetup a, RoleSetup b) =>
    a.permissions.length == b.permissions.length &&
    a.permissions.entries.every((role) {
      final other = b.permissions[role.key];
      final value = role.value;
      return value is Map && other is Map
          ? mapEquals(value, other)
          : b.permissions.containsKey(role.key) && value == other;
    });

/// The manager of [id] among the roles that exist, or null.
String? managerOf(RoleSetup setup, String id) {
  final manager = HierarchyService.findParentRole(id, setup.scheme);
  return setup.roles.containsKey(manager) ? manager : null;
}

/// Every role once, each followed by the ones that report to it. Roles that
/// report to each other in a circle, which only broken data has, come last.
List<String> rolesTopDown(RoleSetup setup) {
  final ordered = <String>{};
  void visit(String id) {
    if (!ordered.add(id)) return;
    for (final other in setup.roles.keys) {
      if (managerOf(setup, other) == id) visit(other);
    }
  }

  setup.roles.keys.where((id) => managerOf(setup, id) == null).forEach(visit);
  setup.roles.keys.forEach(visit);
  return ordered.toList();
}

/// The reporting lines, each from a role nobody reports to up to the top. In
/// a circle, a line ends where it would repeat itself.
List<List<String>> reportingLines(RoleSetup setup) {
  List<String> lineFrom(String id) {
    final line = <String>[];
    for (
      String? role = id;
      role != null && !line.contains(role);
      role = managerOf(setup, role)
    ) {
      line.add(role);
    }
    return line;
  }

  final managers = {for (final id in setup.roles.keys) ?managerOf(setup, id)};
  final order = rolesTopDown(setup);
  final lines = [
    for (final id in order)
      if (!managers.contains(id)) lineFrom(id),
  ];
  final drawn = {for (final line in lines) ...line};
  for (final id in order) {
    if (drawn.contains(id)) continue;
    final line = lineFrom(id);
    lines.add(line);
    drawn.addAll(line);
  }
  return lines;
}

/// Whether any role reports to itself through others.
bool hasReportingCircle(RoleSetup setup) => setup.scheme.entries.any(
  (link) =>
      link.key != link.value &&
      HierarchyService.wouldCreateCycle(
        link.key,
        link.value,
        {...setup.scheme}..remove(link.key),
      ),
);
