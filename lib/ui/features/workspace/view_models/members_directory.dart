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
}

/// Everyone in a workspace, arranged for the members screen.
@immutable
class MembersDirectory {
  const MembersDirectory._({
    required this.visible,
    required this.total,
    required this.filters,
    required this.filterRoleId,
  });

  factory MembersDirectory({
    required WorkspaceContext workspace,
    required String query,
    required String? filterRoleId,
  }) {
    final roles = workspace.workspace.roles ?? const <String, String>{};
    // A role that no longer exists counts as having none.
    final members = [
      for (final member in workspace.members)
        roles.containsKey(member.roleId)
            ? member
            : member.copyWith(roleId: null),
    ]..sort((a, b) => _compare(a, b, workspace.uid));

    int count(String? role) => members.where((m) => m.roleId == role).length;
    final filters = {
      for (final role in roles.keys)
        if (count(role) case final n when n > 0) role: n,
      if (count(null) case final n when n > 0) unassignedRoleFilter: n,
    };
    // The last person with the chosen role may have moved on.
    final active = filters.containsKey(filterRoleId) ? filterRoleId : null;
    return MembersDirectory._(
      visible: WorkspaceUsersViewModel.filterMembers(
        members,
        query: query,
        filterRoleId: active,
      ),
      total: members.length,
      filters: filters,
      filterRoleId: active,
    );
  }

  /// The members to show, the current user first and then by name.
  final List<WorkspaceMemberModel> visible;
  final int total;

  /// Role id, or [unassignedRoleFilter], to how many people have it.
  final Map<String, int> filters;
  final String? filterRoleId;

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
