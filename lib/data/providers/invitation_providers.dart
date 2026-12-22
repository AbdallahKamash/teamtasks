import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/role_rules.dart';
import 'package:teamtasks/models/pending_assignment_model.dart';

part 'invitation_providers.g.dart';

/// The current user's role in [workspaceId]; null without one, or while it
/// loads.
@riverpod
String? myRoleId(Ref ref, String workspaceId) {
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  if (uid == null) return null;
  return ref.watch(
    workspaceMembersProvider(workspaceId).select(
      (members) =>
          members.value?.where((m) => m.uid == uid).firstOrNull?.roleId,
    ),
  );
}

/// Role id -> name of the roles the current user may assign to a member or
/// invite someone into: those granting nothing the user lacks. Empty while
/// loading. Whether they may invite or assign at all is a separate
/// permission (`people_add`, `people_edit`).
@riverpod
Map<String, String> assignableRoles(Ref ref, String workspaceId) {
  final roles = ref.watch(
    workspacesProvider.select(
      (a) => a.value?.where((w) => w.id == workspaceId).firstOrNull?.roles,
    ),
  );
  final permissions = ref.watch(rolePermissionsProvider(workspaceId)).value;
  final myRole = ref.watch(myRoleIdProvider(workspaceId));
  if (roles == null || permissions == null) return const {};
  return assignableRolesFor(
    roles: roles,
    rolePermissions: permissions,
    myRoleId: myRole,
  );
}

/// Open invitations into [workspaceId], newest first. Empty for members the
/// rules do not let see them.
@riverpod
Stream<List<PendingAssignmentModel>> sentInvitations(
  Ref ref,
  String workspaceId,
) {
  final role = ref.watch(myRoleIdProvider(workspaceId));
  final mayList = ref.watch(
    rolePermissionsProvider(workspaceId).select((permissions) {
      final all = permissions.value;
      if (all == null) return null;
      return grantedPermissions(all, role).any(
        const {
          'people_add',
          'roles_add',
          'roles_edit',
          'roles_delete',
          'workspace_delete',
        }.contains,
      );
    }),
  );
  if (mayList == null) return const Stream.empty();
  if (!mayList) return Stream.value(const []);
  return ref
      .watch(invitationRepositoryProvider)
      .watchSentInvitations(workspaceId);
}
