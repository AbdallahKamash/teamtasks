import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/invitation_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/data/services/role_rules.dart';
import 'package:teamtasks/domain/models/pending_assignment_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/domain/services/search_folding.dart';
import 'package:teamtasks/domain/services/validation_service.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/workspace/view_models/workspace_scheme_view_model.dart';

part 'workspace_users_view_model.g.dart';

const String unassignedRoleFilter = '__unassigned__';

/// Why an invitation was not sent: the `value` of a failed
/// [WorkspaceUsersViewModel.inviteUser], so that the form can show it at the
/// right field. Null when sending itself failed.
enum InviteIssue {
  emailEmpty,
  emailInvalid,
  roleMissing,
  roleNotAllowed,
  self,
  alreadyMember,
  alreadyInvited,
  noAccount;

  bool get isAboutRole => this == roleMissing || this == roleNotAllowed;
}

@immutable
class WorkspaceUsersUiState {
  const WorkspaceUsersUiState({
    this.selectedInviteRoleId,
    this.searchQuery = '',
    this.filterRoleId,
    this.showFilterChips = false,
    this.isInviting = false,
    this.busyMemberIds = const {},
  });

  final String? selectedInviteRoleId;
  final String searchQuery;
  final String? filterRoleId;
  final bool showFilterChips;
  final bool isInviting;
  final Set<String> busyMemberIds;

  bool isMemberBusy(String uid) => busyMemberIds.contains(uid);

  WorkspaceUsersUiState copyWith({
    String? selectedInviteRoleId,
    bool clearInviteRole = false,
    String? searchQuery,
    String? filterRoleId,
    bool clearFilterRole = false,
    bool? showFilterChips,
    bool? isInviting,
    Set<String>? busyMemberIds,
  }) {
    return WorkspaceUsersUiState(
      selectedInviteRoleId: clearInviteRole
          ? null
          : (selectedInviteRoleId ?? this.selectedInviteRoleId),
      searchQuery: searchQuery ?? this.searchQuery,
      filterRoleId: clearFilterRole
          ? null
          : (filterRoleId ?? this.filterRoleId),
      showFilterChips: showFilterChips ?? this.showFilterChips,
      isInviting: isInviting ?? this.isInviting,
      busyMemberIds: busyMemberIds ?? this.busyMemberIds,
    );
  }
}

@riverpod
class WorkspaceUsersViewModel extends _$WorkspaceUsersViewModel {
  @override
  WorkspaceUsersUiState build(String workspaceId) =>
      const WorkspaceUsersUiState();

  void setInviteRole(String? roleId) {
    state = state.copyWith(
      selectedInviteRoleId: roleId,
      clearInviteRole: roleId == null,
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setFilterRole(String? roleId) {
    if (roleId == null) {
      state = state.copyWith(clearFilterRole: true);
    } else {
      state = state.copyWith(filterRoleId: roleId);
    }
  }

  void toggleFilterChips() {
    state = state.copyWith(showFilterChips: !state.showFilterChips);
  }

  static List<WorkspaceMemberModel> filterMembers(
    List<WorkspaceMemberModel> members, {
    required String query,
    required String? filterRoleId,
  }) {
    return members.where((m) {
      final matchesRole = switch (filterRoleId) {
        null => true,
        unassignedRoleFilter => m.roleId == null,
        _ => m.roleId == filterRoleId,
      };
      return matchesRole &&
          matchesSearch('${m.displayName}\n${m.email}', query);
    }).toList();
  }

  static bool roleHasAllAdminPermissions(
    String? roleId,
    Map<String, dynamic> allRolePermissions,
  ) {
    if (roleId == null) return false;
    final rolePerms = allRolePermissions[roleId];
    if (rolePerms is! Map) return false;
    for (final perm in allPermissionKeys) {
      if (rolePerms[perm] != true) return false;
    }
    return true;
  }

  static bool isLastAdminMember({
    required WorkspaceMemberModel target,
    required List<WorkspaceMemberModel> members,
    required Map<String, dynamic> rolePermissions,
  }) {
    if (!roleHasAllAdminPermissions(target.roleId, rolePermissions)) {
      return false;
    }
    final adminCount = members
        .where((m) => roleHasAllAdminPermissions(m.roleId, rolePermissions))
        .length;
    return adminCount <= 1;
  }

  static ActionResult _warning(
    String title,
    String message, [
    InviteIssue? issue,
  ]) => ActionResult.failure(
    ActionFeedback(FeedbackTone.warning, title, message),
    issue,
  );

  static ActionResult _error(
    String title,
    String message, [
    InviteIssue? issue,
  ]) => ActionResult.failure(
    ActionFeedback(FeedbackTone.error, title, message),
    issue,
  );

  static ActionResult _success(String title, [String? message]) =>
      ActionResult.success(
        feedback: ActionFeedback(FeedbackTone.success, title, message),
      );

  Future<ActionResult> inviteUser({
    required WorkspaceModel workspace,
    required String rawEmail,
    required List<WorkspaceMemberModel> currentMembers,
  }) async {
    if (state.isInviting) return const ActionResult.ignored();
    final l10n = ref.read(appLocalizationsProvider);
    final email = rawEmail.trim().toLowerCase();
    if (email.isEmpty) {
      return _warning(
        l10n.authRequiredFieldTitle,
        l10n.inviteEnterEmailMessage,
        InviteIssue.emailEmpty,
      );
    }
    if (!ValidationService.isValidEmail(email)) {
      return _warning(
        l10n.authInvalidEmailTitle,
        l10n.inviteValidEmailMessage,
        InviteIssue.emailInvalid,
      );
    }
    final roleId = state.selectedInviteRoleId;
    if (roleId == null || !(workspace.roles?.containsKey(roleId) ?? false)) {
      return _warning(
        l10n.authRequiredFieldTitle,
        l10n.inviteSelectRoleMessage,
        InviteIssue.roleMissing,
      );
    }
    if (!ref.read(assignableRolesProvider(workspace.id)).containsKey(roleId)) {
      return _warning(
        l10n.inviteErrorTitle,
        l10n.acctRoleExceedsYoursMessage,
        InviteIssue.roleNotAllowed,
      );
    }

    final currentUser = ref.read(authStateProvider).value;
    if (currentUser == null) return const ActionResult.ignored();
    if (currentUser.email?.trim().toLowerCase() == email) {
      return _warning(
        l10n.inviteSelfWarningTitle,
        l10n.inviteSelfWarningMessage,
        InviteIssue.self,
      );
    }

    final alreadyMember = currentMembers.any(
      (m) => m.email.trim().toLowerCase() == email,
    );
    if (alreadyMember) {
      return _warning(
        l10n.inviteAlreadyMemberTitle,
        l10n.inviteAlreadyMemberMessage,
        InviteIssue.alreadyMember,
      );
    }

    final repo = ref.read(invitationRepositoryProvider);
    final inviterName =
        ref.read(currentUserDataProvider).value?.displayName ??
        currentUser.displayName ??
        l10n.defaultUserName;
    state = state.copyWith(isInviting: true);
    try {
      if (await repo.isUserPending(workspace.id, email)) {
        return _warning(
          l10n.inviteAlreadySentTitle,
          l10n.inviteAlreadySentMessage,
          InviteIssue.alreadyInvited,
        );
      }

      final invitedUser = await repo.getUserByEmail(email);
      if (invitedUser == null) {
        return _error(
          l10n.inviteUserNotFoundTitle,
          l10n.inviteUserNotFoundMessage,
          InviteIssue.noAccount,
        );
      }

      await repo.addPendingAssignment(
        PendingAssignmentModel(
          id: '',
          workspaceId: workspace.id,
          inviterName: inviterName,
          inviterId: currentUser.uid,
          roleId: roleId,
          email: email,
          inviteeId: invitedUser.uid,
          createdAt: DateTime.now(),
        ),
      );

      if (ref.mounted) state = state.copyWith(clearInviteRole: true);
      return _success(l10n.inviteSuccessTitle, l10n.inviteSuccessMessage);
    } catch (e) {
      debugPrint('inviteUser error: $e');
      return _error(l10n.inviteErrorTitle, describeAuthError(e, l10n).message);
    } finally {
      if (ref.mounted) state = state.copyWith(isInviting: false);
    }
  }

  Future<ActionResult> revokeInvitation(String invitationId) async {
    final l10n = ref.read(appLocalizationsProvider);
    try {
      await ref
          .read(invitationRepositoryProvider)
          .revokeInvitation(invitationId);
      return _success(l10n.acctInviteRevokedToast);
    } catch (e) {
      debugPrint('revokeInvitation error: $e');
      return _error(
        l10n.acctInviteRevokeErrorTitle,
        describeAuthError(e, l10n).message,
      );
    }
  }

  /// Runs [action] with [uid] shown as busy.
  Future<ActionResult> _whileBusy(
    String uid,
    Future<ActionResult> Function() action, {
    required String errorTitle,
  }) async {
    if (state.isMemberBusy(uid)) return const ActionResult.ignored();
    final l10n = ref.read(appLocalizationsProvider);
    state = state.copyWith(busyMemberIds: {...state.busyMemberIds, uid});
    try {
      return await action();
    } catch (e) {
      debugPrint('$errorTitle: $e');
      return _error(errorTitle, describeAuthError(e, l10n).message);
    } finally {
      if (ref.mounted) {
        state = state.copyWith(
          busyMemberIds: {...state.busyMemberIds}..remove(uid),
        );
      }
    }
  }

  Future<ActionResult> updateMemberRole({
    required WorkspaceMemberModel member,
    required String? newRoleId,
    required List<WorkspaceMemberModel> members,
    required Map<String, dynamic> rolePermissions,
  }) async {
    if (newRoleId == member.roleId) return const ActionResult.ignored();
    final l10n = ref.read(appLocalizationsProvider);
    final uid = ref.read(authStateProvider).value?.uid;

    final refusal = roleChangeRefusal(
      member: member,
      newRoleId: newRoleId,
      myUid: uid,
      myRoleId: members.where((m) => m.uid == uid).firstOrNull?.roleId,
      rolePermissions: rolePermissions,
    );
    if (refusal != null) {
      return _warning(
        l10n.cannotChangeRoleTitle,
        describeAuthError(RoleAssignmentException(refusal), l10n).message,
      );
    }

    final repo = ref.read(membershipRepositoryProvider);
    return _whileBusy(member.uid, () async {
      await repo.updateMemberRole(workspaceId, member.uid, newRoleId);
      return _success(l10n.roleUpdatedToast);
    }, errorTitle: l10n.roleUpdateErrorToast);
  }

  /// Why the rules would refuse to give [member] the role [newRoleId], or
  /// null when they would accept it.
  static RoleAssignmentRefusal? roleChangeRefusal({
    required WorkspaceMemberModel member,
    required String? newRoleId,
    required String? myUid,
    required String? myRoleId,
    required Map<String, dynamic> rolePermissions,
  }) {
    if (member.uid == myUid) return RoleAssignmentRefusal.ownRole;
    if (!mayActOnMember(
      rolePermissions: rolePermissions,
      myRoleId: myRoleId,
      memberRoleId: member.roleId,
    )) {
      return RoleAssignmentRefusal.memberIsProtected;
    }
    final mine = grantedPermissions(rolePermissions, myRoleId);
    return mine.containsAll(grantedPermissions(rolePermissions, newRoleId))
        ? null
        : RoleAssignmentRefusal.roleExceedsYours;
  }

  /// Removes someone else, or leaves when [member] is the current user.
  Future<ActionResult> removeMember({
    required WorkspaceMemberModel member,
    required List<WorkspaceMemberModel> members,
    required Map<String, dynamic> rolePermissions,
  }) async {
    final uid = ref.read(authStateProvider).value?.uid;
    if (member.uid == uid) return leave();

    final l10n = ref.read(appLocalizationsProvider);
    if (!mayActOnMember(
      rolePermissions: rolePermissions,
      myRoleId: members.where((m) => m.uid == uid).firstOrNull?.roleId,
      memberRoleId: member.roleId,
    )) {
      return _warning(
        l10n.cannotRemoveMemberTitle,
        l10n.acctMemberProtectedMessage,
      );
    }

    final repo = ref.read(membershipRepositoryProvider);
    return _whileBusy(member.uid, () async {
      await repo.removeMemberFromWorkspace(workspaceId, member.uid);
      return _success(l10n.memberRemovedToast);
    }, errorTitle: l10n.memberRemoveErrorToast);
  }

  /// Leaves the workspace. Admins are told to hand it over or delete it.
  Future<ActionResult> leave() async {
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return const ActionResult.ignored();
    final l10n = ref.read(appLocalizationsProvider);
    final repo = ref.read(membershipRepositoryProvider);
    final selection = ref.read(selectedWorkspaceIdProvider.notifier);
    final wasSelected = ref.read(selectedWorkspaceIdProvider) == workspaceId;
    return _whileBusy(uid, () async {
      await repo.leaveWorkspace(workspaceId, uid: uid);
      if (wasSelected) await selection.clear();
      return _success(l10n.acctLeftWorkspaceToast);
    }, errorTitle: l10n.acctLeaveErrorTitle);
  }
}
