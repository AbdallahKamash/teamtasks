import 'package:flutter/foundation.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/role_rules.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/services/search_folding.dart';
import 'package:teamtasks/ui/features/workspace/view_models/workspace_users_view_model.dart';

/// What the current user may do with one member of the list.
@immutable
class MemberActions {
  const MemberActions({this.changeRole = false, this.remove = false});

  /// Mirrors `firestore.rules`. [rolePermissions] is null while it loads, and
  /// then nothing is offered: nobody can tell yet who the admins are.
  factory MemberActions.of({
    required WorkspaceContext workspace,
    required Map<String, dynamic>? rolePermissions,
    required WorkspaceMemberModel member,
  }) {
    if (rolePermissions == null ||
        workspace.me == null ||
        member.uid == workspace.uid ||
        !mayActOnMember(
          rolePermissions: rolePermissions,
          myRoleId: workspace.roleId,
          memberRoleId: member.roleId,
        )) {
      return none;
    }
    final permissions = workspace.permissions;
    return MemberActions(
      changeRole: permissions.people.edit,
      remove: permissions.people.delete || permissions.workspace.delete,
    );
  }

  static const none = MemberActions();

  final bool changeRole;
  final bool remove;

  bool get isEmpty => !changeRole && !remove;

  @override
  bool operator ==(Object other) =>
      other is MemberActions &&
      other.changeRole == changeRole &&
      other.remove == remove;

  @override
  int get hashCode => Object.hash(changeRole, remove);
}

/// Everyone in a workspace, arranged for the members screen. Made once for each
/// version of the workspace: searching only picks from it.
@immutable
class MembersDirectory {
  const MembersDirectory._({required this.everyone, required this.filters});

  factory MembersDirectory(WorkspaceContext workspace) {
    final roles = workspace.workspace.roles ?? const <String, String>{};
    // A role that no longer exists counts as having none.
    final everyone = [
      for (final member in workspace.members)
        roles.containsKey(member.roleId)
            ? member
            : member.copyWith(roleId: null),
    ]..sort((a, b) => _compare(a, b, workspace.uid));

    int count(String? role) => everyone.where((m) => m.roleId == role).length;
    return MembersDirectory._(
      everyone: everyone,
      filters: {
        for (final role in roles.keys)
          if (count(role) case final n when n > 0) role: n,
        if (count(null) case final n when n > 0) unassignedRoleFilter: n,
      },
    );
  }

  /// The current user first and then by name.
  final List<WorkspaceMemberModel> everyone;

  /// Role id, or [unassignedRoleFilter], to how many people have it.
  final Map<String, int> filters;

  /// [roleId], or null when the last person with that role has moved on.
  String? activeFilter(String? roleId) =>
      filters.containsKey(roleId) ? roleId : null;

  static int _compare(
    WorkspaceMemberModel a,
    WorkspaceMemberModel b,
    String uid,
  ) {
    if (a.uid == uid || b.uid == uid) return a.uid == uid ? -1 : 1;
    final byName = foldForSearch(
      a.displayName,
    ).compareTo(foldForSearch(b.displayName));
    return byName != 0 ? byName : a.uid.compareTo(b.uid);
  }
}
