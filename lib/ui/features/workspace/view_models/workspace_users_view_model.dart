import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/services/validation_service.dart';
import 'package:teamtasks/models/pending_assignment_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/workspace/view_models/workspace_scheme_view_model.dart';

part 'workspace_users_view_model.g.dart';

const String unassignedRoleFilter = '__unassigned__';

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
    state = state.copyWith(selectedInviteRoleId: roleId);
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
    final normalizedQuery = query.trim().toLowerCase();
    return members.where((m) {
      final matchesRole = switch (filterRoleId) {
        null => true,
        unassignedRoleFilter => m.roleId == null,
        _ => m.roleId == filterRoleId,
      };
      if (!matchesRole) return false;
      if (normalizedQuery.isEmpty) return true;
      return m.displayName.toLowerCase().contains(normalizedQuery) ||
          m.email.toLowerCase().contains(normalizedQuery);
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

  Future<bool> inviteUser({
    required WorkspaceModel workspace,
    required String rawEmail,
    required List<WorkspaceMemberModel> currentMembers,
  }) async {
    if (state.isInviting) return false;
    final l10n = ref.read(appLocalizationsProvider);
    final email = rawEmail.trim().toLowerCase();
    if (email.isEmpty) {
      Toast.warning(
        l10n.authRequiredFieldTitle,
        message: l10n.inviteEnterEmailMessage,
      );
      return false;
    }
    if (!ValidationService.isValidEmail(email)) {
      Toast.warning(
        l10n.authInvalidEmailTitle,
        message: l10n.inviteValidEmailMessage,
      );
      return false;
    }
    final roleId = state.selectedInviteRoleId;
    if (roleId == null || !(workspace.roles?.containsKey(roleId) ?? false)) {
      Toast.warning(
        l10n.authRequiredFieldTitle,
        message: l10n.inviteSelectRoleMessage,
      );
      return false;
    }

    final currentUser = ref.read(authStateProvider).value;
    final currentEmail = (currentUser?.email ?? '').trim().toLowerCase();
    if (currentEmail.isNotEmpty && currentEmail == email) {
      Toast.warning(
        l10n.inviteSelfWarningTitle,
        message: l10n.inviteSelfWarningMessage,
      );
      return false;
    }

    final alreadyMember = currentMembers.any(
      (m) => m.email.trim().toLowerCase() == email,
    );
    if (alreadyMember) {
      Toast.warning(
        l10n.inviteAlreadyMemberTitle,
        message: l10n.inviteAlreadyMemberMessage,
      );
      return false;
    }

    state = state.copyWith(isInviting: true);
    try {
      final repo = ref.read(invitationRepositoryProvider);
      if (await repo.isUserPending(workspace.id, email)) {
        Toast.warning(
          l10n.inviteAlreadySentTitle,
          message: l10n.inviteAlreadySentMessage,
        );
        return false;
      }

      final invitedUser = await repo.getUserByEmail(email);
      if (invitedUser == null) {
        Toast.error(
          l10n.inviteUserNotFoundTitle,
          message: l10n.inviteUserNotFoundMessage,
        );
        return false;
      }

      final userData = ref.read(currentUserDataProvider).value;
      final inviterName =
          userData?.displayName ??
          currentUser?.displayName ??
          l10n.defaultUserName;

      await repo.addPendingAssignment(
        PendingAssignmentModel(
          id: '',
          workspaceId: workspace.id,
          inviterName: inviterName,
          inviterId: currentUser?.uid ?? '',
          roleId: roleId,
          email: email,
          inviteeId: invitedUser.uid,
          createdAt: DateTime.now(),
        ),
      );

      if (ref.mounted) {
        state = state.copyWith(isInviting: false, clearInviteRole: true);
      }
      Toast.success(
        l10n.inviteSuccessTitle,
        message: l10n.inviteSuccessMessage,
      );
      return true;
    } catch (e) {
      debugPrint('inviteUser error: $e');
      Toast.error(
        l10n.inviteErrorTitle,
        message: describeAuthError(e, l10n).message,
      );
      return false;
    } finally {
      if (ref.mounted && state.isInviting) {
        state = state.copyWith(isInviting: false);
      }
    }
  }

  Future<void> updateMemberRole({
    required WorkspaceMemberModel member,
    required String? newRoleId,
    required List<WorkspaceMemberModel> members,
    required Map<String, dynamic> rolePermissions,
  }) async {
    if (newRoleId == member.roleId || state.isMemberBusy(member.uid)) return;
    final l10n = ref.read(appLocalizationsProvider);

    final targetWasLastAdmin = isLastAdminMember(
      target: member,
      members: members,
      rolePermissions: rolePermissions,
    );
    final newIsAdmin = roleHasAllAdminPermissions(newRoleId, rolePermissions);
    if (targetWasLastAdmin && !newIsAdmin) {
      Toast.warning(
        l10n.cannotChangeRoleTitle,
        message: l10n.keepOneAdminMessage,
      );
      return;
    }

    state = state.copyWith(busyMemberIds: {...state.busyMemberIds, member.uid});
    try {
      await ref
          .read(membershipRepositoryProvider)
          .updateMemberRole(workspaceId, member.uid, newRoleId);
      Toast.success(l10n.roleUpdatedToast);
    } catch (e) {
      debugPrint('updateMemberRole error: $e');
      Toast.error(
        l10n.roleUpdateErrorToast,
        message: describeAuthError(e, l10n).message,
      );
    } finally {
      if (ref.mounted) {
        final next = {...state.busyMemberIds}..remove(member.uid);
        state = state.copyWith(busyMemberIds: next);
      }
    }
  }

  Future<({bool removed, bool removedSelf})> removeMember({
    required WorkspaceMemberModel member,
    required List<WorkspaceMemberModel> members,
    required Map<String, dynamic> rolePermissions,
  }) async {
    if (state.isMemberBusy(member.uid)) {
      return (removed: false, removedSelf: false);
    }

    final l10n = ref.read(appLocalizationsProvider);
    final currentUid = ref.read(authStateProvider).value?.uid ?? '';
    final isSelf = member.uid == currentUid;

    state = state.copyWith(busyMemberIds: {...state.busyMemberIds, member.uid});
    try {
      await ref
          .read(membershipRepositoryProvider)
          .removeMemberFromWorkspace(workspaceId, member.uid);
      if (isSelf) {
        await ref.read(selectedWorkspaceIdProvider.notifier).clear();
      }
      Toast.success(l10n.memberRemovedToast);
      return (removed: true, removedSelf: isSelf);
    } catch (e) {
      debugPrint('removeMember error: $e');
      Toast.error(
        l10n.memberRemoveErrorToast,
        message: describeAuthError(e, l10n).message,
      );
      return (removed: false, removedSelf: false);
    } finally {
      if (ref.mounted) {
        final next = {...state.busyMemberIds}..remove(member.uid);
        state = state.copyWith(busyMemberIds: next);
      }
    }
  }
}
