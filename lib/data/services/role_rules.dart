import 'package:flutter/foundation.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/domain/models/permissions_model.dart';

/// What the security rules allow with roles, so the app can offer only that
/// and explain a refusal. The rules stay the authority: keep both in step.

const _workspaceDelete = 'workspace_delete';

/// Limits of the rules for editors who do not hold every permission.
const kMaxRolesForLimitedEditor = 12;
const kMaxRoleChangesForLimitedEditor = 4;

/// The permissions [role] really grants: known keys whose value is true.
Set<String> grantedPermissions(Map<String, dynamic> allPerms, String? role) {
  final perms = role == null ? null : allPerms[role];
  if (perms is! Map) return const {};
  return {
    for (final key in allPermissionKeys)
      if (perms[key] == true) key,
  };
}

/// Roles that may delete the workspace are protected: their members cannot
/// leave or demote themselves.
bool isAdminRole(Map<String, dynamic> allPerms, String? role) =>
    grantedPermissions(allPerms, role).contains(_workspaceDelete);

/// The entries of [roles] (id -> name) someone in [myRoleId] may assign or
/// invite into: those granting nothing they lack.
Map<String, String> assignableRolesFor({
  required Map<String, String> roles,
  required Map<String, dynamic> rolePermissions,
  required String? myRoleId,
}) {
  final mine = grantedPermissions(rolePermissions, myRoleId);
  return {
    for (final MapEntry(:key, :value) in roles.entries)
      if (mine.containsAll(grantedPermissions(rolePermissions, key)))
        key: value,
  };
}

/// Whether someone in [myRoleId] may demote or remove a member in
/// [memberRoleId].
bool mayActOnMember({
  required Map<String, dynamic> rolePermissions,
  required String? myRoleId,
  required String? memberRoleId,
}) =>
    !isAdminRole(rolePermissions, memberRoleId) ||
    grantedPermissions(
      rolePermissions,
      myRoleId,
    ).containsAll(grantedPermissions(rolePermissions, memberRoleId));

/// Everything the roles screen saves together.
@immutable
class RoleSetup {
  const RoleSetup({
    required this.roles,
    required this.scheme,
    required this.permissions,
  });

  /// Role id -> name.
  final Map<String, String> roles;

  /// Role id -> manager role id.
  final Map<String, String> scheme;

  /// Role id -> permission key -> granted.
  final Map<String, dynamic> permissions;
}

/// Why the rules would refuse to turn [before] into [after] for someone in
/// [myRoleId], or null when they would accept it.
RoleSaveRefusal? roleSaveRefusal({
  required RoleSetup before,
  required RoleSetup after,
  required String? myRoleId,
}) {
  final mine = grantedPermissions(before.permissions, myRoleId);
  final canAdd = mine.contains('roles_add');
  final canEdit = mine.contains('roles_edit');
  final canDelete = mine.contains('roles_delete');

  final added = after.roles.keys.toSet().difference(before.roles.keys.toSet());
  final removed = before.roles.keys.toSet().difference(
    after.roles.keys.toSet(),
  );
  final renamed = before.roles.keys.any(
    (id) => after.roles.containsKey(id) && after.roles[id] != before.roles[id],
  );

  final mineAfter = grantedPermissions(after.permissions, myRoleId);
  if (removed.contains(myRoleId) || !setEquals(mine, mineAfter)) {
    return RoleSaveRefusal.ownRole;
  }
  if (added.isNotEmpty && !canAdd) return RoleSaveRefusal.needsAdd;
  if (removed.isNotEmpty && !canDelete) return RoleSaveRefusal.needsDelete;
  if (renamed && !canEdit) return RoleSaveRefusal.needsEdit;

  final hierarchy = _hierarchyRefusal(
    before.scheme,
    after.scheme,
    added: added,
    removed: removed,
    canAdd: canAdd,
    canEdit: canEdit,
    canDelete: canDelete,
  );
  if (hierarchy != null) return hierarchy;

  // Full admins pass every remaining check.
  if (mine.length == allPermissionKeys.length) return null;

  final ids = {...before.permissions.keys, ...after.permissions.keys};
  var changes = 0;
  for (final id in ids) {
    final had = grantedPermissions(before.permissions, id);
    final has = grantedPermissions(after.permissions, id);
    if (setEquals(had, has)) continue;
    changes++;
    if (!mine.containsAll(has.difference(had))) {
      return RoleSaveRefusal.grantsUnheldPermission;
    }
    if (!has.containsAll(had) &&
        had.contains(_workspaceDelete) &&
        !mine.containsAll(had)) {
      return RoleSaveRefusal.weakensAdmin;
    }
    if (added.contains(id) && had.isEmpty) {
      if (!canAdd) return RoleSaveRefusal.needsAdd;
    } else if (removed.contains(id)) {
      if (!canDelete) return RoleSaveRefusal.needsDelete;
    } else if (!canEdit) {
      return RoleSaveRefusal.needsEdit;
    }
  }
  final stored = _samePermissionMaps(before.permissions, after.permissions);
  if (!stored && ids.length > kMaxRolesForLimitedEditor) {
    return RoleSaveRefusal.tooManyRoles;
  }
  if (changes > kMaxRoleChangesForLimitedEditor) {
    return RoleSaveRefusal.tooManyChanges;
  }
  return null;
}

/// roles_edit may rearrange the hierarchy freely. Otherwise links may only
/// come with an added role or go with a deleted one.
RoleSaveRefusal? _hierarchyRefusal(
  Map<String, String> before,
  Map<String, String> after, {
  required Set<String> added,
  required Set<String> removed,
  required bool canAdd,
  required bool canEdit,
  required bool canDelete,
}) {
  if (canEdit || mapEquals(before, after)) return null;
  for (final id in {...before.keys, ...after.keys}) {
    final was = before[id];
    final now = after[id];
    if (was == now) continue;
    final allowed = was == null
        ? canAdd && added.contains(id)
        : now == null &&
              canDelete &&
              (removed.contains(id) || removed.contains(was));
    if (!allowed) return RoleSaveRefusal.needsEdit;
  }
  return null;
}

/// Compares the stored maps, not what they grant: the rules count roles
/// whenever anything in the map differs, even an added `false`.
bool _samePermissionMaps(Map<String, dynamic> a, Map<String, dynamic> b) {
  if (a.length != b.length) return false;
  for (final key in a.keys) {
    final x = a[key];
    final y = b[key];
    if (x is! Map || y is! Map || !mapEquals<dynamic, dynamic>(x, y)) {
      return false;
    }
  }
  return true;
}
