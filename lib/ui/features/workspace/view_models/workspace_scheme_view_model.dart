import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/invitation_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/data/services/role_rules.dart';
import 'package:teamtasks/domain/models/permissions_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/domain/services/hierarchy_service.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

// Moved to the models layer; re-exported for existing imports.
export 'package:teamtasks/domain/models/permissions_model.dart'
    show allPermissionKeys, defaultPermissionMap;

part 'workspace_scheme_view_model.g.dart';

@immutable
class WorkspaceSchemeUiState {
  const WorkspaceSchemeUiState({
    required this.roles,
    required this.scheme,
    required this.permissions,
    this.expandedRoles = const {},
    this.isLoadingPermissions = true,
    this.loadError,
    this.isSaving = false,
    this.isCheckingRemoval = false,
    this.dirty = false,
  });

  final Map<String, String> roles;
  final Map<String, String> scheme;
  final Map<String, Map<String, bool>> permissions;
  final Set<String> expandedRoles;
  final bool isLoadingPermissions;
  final String? loadError;
  final bool isSaving;
  final bool isCheckingRemoval;
  final bool dirty;

  bool get isBusy => isSaving || isCheckingRemoval;

  WorkspaceSchemeUiState copyWith({
    Map<String, String>? roles,
    Map<String, String>? scheme,
    Map<String, Map<String, bool>>? permissions,
    Set<String>? expandedRoles,
    bool? isLoadingPermissions,
    String? loadError,
    bool clearLoadError = false,
    bool? isSaving,
    bool? isCheckingRemoval,
    bool? dirty,
  }) {
    return WorkspaceSchemeUiState(
      roles: roles ?? this.roles,
      scheme: scheme ?? this.scheme,
      permissions: permissions ?? this.permissions,
      expandedRoles: expandedRoles ?? this.expandedRoles,
      isLoadingPermissions: isLoadingPermissions ?? this.isLoadingPermissions,
      loadError: clearLoadError ? null : (loadError ?? this.loadError),
      isSaving: isSaving ?? this.isSaving,
      isCheckingRemoval: isCheckingRemoval ?? this.isCheckingRemoval,
      dirty: dirty ?? this.dirty,
    );
  }
}

@riverpod
class WorkspaceSchemeViewModel extends _$WorkspaceSchemeViewModel {
  /// What is stored, as far as this screen knows: loaded at the start,
  /// replaced by each save. The rules judge a save by its difference to this.
  late RoleSetup _stored;

  @override
  WorkspaceSchemeUiState build(WorkspaceModel workspace) {
    // Kept alive for [save], which needs the user's own role.
    ref.listen(myRoleIdProvider(workspace.id), (_, _) {});
    final initialRoles = Map<String, String>.from(workspace.roles ?? const {});
    final initialScheme = Map<String, String>.from(
      workspace.scheme ?? const {},
    );
    _stored = RoleSetup(
      roles: initialRoles,
      scheme: initialScheme,
      permissions: const {},
    );
    unawaited(Future.microtask(loadPermissions));
    return WorkspaceSchemeUiState(
      roles: initialRoles,
      scheme: initialScheme,
      permissions: const {},
    );
  }

  static bool hasAllPermissions(Map<String, bool> perms) =>
      allPermissionKeys.every((k) => perms[k] == true);

  Map<String, bool> permissionsFor(String roleId) {
    final existing = state.permissions[roleId];
    return {for (final key in allPermissionKeys) key: existing?[key] == true};
  }

  int _otherFullAdminCount(String excludingRoleId) {
    return state.roles.keys.where((id) {
      if (id == excludingRoleId) return false;
      return hasAllPermissions(permissionsFor(id));
    }).length;
  }

  Future<void> loadPermissions() async {
    if (!ref.mounted) return;
    state = state.copyWith(isLoadingPermissions: true, clearLoadError: true);
    final sub = ref.listen(rolePermissionsProvider(workspace.id), (_, _) {});
    try {
      final raw = await ref.read(rolePermissionsProvider(workspace.id).future);
      if (!ref.mounted) return;
      _stored = RoleSetup(
        roles: _stored.roles,
        scheme: _stored.scheme,
        permissions: raw,
      );
      final normalized = <String, Map<String, bool>>{};
      raw.forEach((roleId, val) {
        if (val is Map) {
          normalized[roleId] = {
            for (final key in allPermissionKeys) key: val[key] == true,
          };
        }
      });
      for (final roleId in state.roles.keys) {
        normalized.putIfAbsent(roleId, defaultPermissionMap);
      }
      state = state.copyWith(
        permissions: normalized,
        isLoadingPermissions: false,
        clearLoadError: true,
      );
    } catch (e) {
      debugPrint('loadPermissions error: $e');
      if (!ref.mounted) return;
      final l10n = ref.read(appLocalizationsProvider);
      state = state.copyWith(
        isLoadingPermissions: false,
        loadError: describeAuthError(e, l10n).message,
      );
    } finally {
      sub.close();
    }
  }

  void toggleExpanded(String roleId) {
    final next = Set<String>.from(state.expandedRoles);
    if (!next.add(roleId)) {
      next.remove(roleId);
    }
    state = state.copyWith(expandedRoles: next);
  }

  ActionResult addRole(String rawTitle) {
    final l10n = ref.read(appLocalizationsProvider);
    final title = rawTitle.trim();
    if (title.isEmpty) return const ActionResult.ignored();
    if (state.roles.values.any((existing) => existing.trim() == title)) {
      return _refused(l10n.schemeRoleExistsTitle, l10n.schemeRoleExistsMessage);
    }

    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final nextRoles = Map<String, String>.from(state.roles)..[id] = title;
    final nextPerms = Map<String, Map<String, bool>>.from(state.permissions)
      ..[id] = defaultPermissionMap();
    final nextExpanded = Set<String>.from(state.expandedRoles)..add(id);

    state = state.copyWith(
      roles: nextRoles,
      permissions: nextPerms,
      expandedRoles: nextExpanded,
      dirty: true,
    );
    return const ActionResult.success();
  }

  static ActionResult _refused(
    String title, [
    String? message,
    FeedbackTone tone = FeedbackTone.warning,
  ]) => ActionResult.failure(ActionFeedback(tone, title, message));

  Future<ActionResult> removeRole(String roleId) async {
    if (state.isBusy) return const ActionResult.ignored();
    final l10n = ref.read(appLocalizationsProvider);
    if (hasAllPermissions(permissionsFor(roleId)) &&
        _otherFullAdminCount(roleId) == 0) {
      return _refused(
        l10n.schemeCannotDeleteTitle,
        l10n.schemeKeepOneAdminMessage,
      );
    }

    final invitations = ref.read(invitationRepositoryProvider);
    final memberships = ref.read(membershipRepositoryProvider);
    state = state.copyWith(isCheckingRemoval: true);
    try {
      final pendingCount = await invitations.getPendingAssignmentsCountForRole(
        workspace.id,
        roleId,
      );
      if (pendingCount > 0) {
        return _refused(
          l10n.schemeCannotDeleteTitle,
          l10n.schemePendingInvitesMessage(pendingCount),
          FeedbackTone.error,
        );
      }

      final activeCount = await memberships.getActiveMembersCountForRole(
        workspace.id,
        roleId,
      );
      if (activeCount > 0) {
        return _refused(
          l10n.schemeCannotDeleteTitle,
          l10n.schemeActiveMembersMessage(activeCount),
          FeedbackTone.error,
        );
      }

      if (!ref.mounted) return const ActionResult.ignored();
      final nextRoles = Map<String, String>.from(state.roles)..remove(roleId);
      final nextScheme = Map<String, String>.from(state.scheme)
        ..remove(roleId)
        ..removeWhere((_, value) => value == roleId);
      final nextPerms = Map<String, Map<String, bool>>.from(state.permissions)
        ..remove(roleId);
      final nextExpanded = Set<String>.from(state.expandedRoles)
        ..remove(roleId);

      state = state.copyWith(
        roles: nextRoles,
        scheme: nextScheme,
        permissions: nextPerms,
        expandedRoles: nextExpanded,
        dirty: true,
      );
      return const ActionResult.success();
    } catch (e) {
      debugPrint('removeRole error: $e');
      return _refused(
        l10n.schemeVerifyRoleError,
        describeAuthError(e, l10n).message,
        FeedbackTone.error,
      );
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isCheckingRemoval: false);
      }
    }
  }

  ActionResult setManager(String roleId, String? managerId) {
    if (managerId == null) {
      final next = Map<String, String>.from(state.scheme)..remove(roleId);
      state = state.copyWith(scheme: next, dirty: true);
      return const ActionResult.success();
    }

    if (HierarchyService.wouldCreateCycle(roleId, managerId, state.scheme)) {
      return _refused(ref.read(appLocalizationsProvider).schemeCycleWarning);
    }

    final next = Map<String, String>.from(state.scheme)..[roleId] = managerId;
    state = state.copyWith(scheme: next, dirty: true);
    return const ActionResult.success();
  }

  ActionResult setPermission(String roleId, String key, bool value) {
    final l10n = ref.read(appLocalizationsProvider);
    final current = permissionsFor(roleId);
    if (!value &&
        hasAllPermissions(current) &&
        _otherFullAdminCount(roleId) == 0) {
      return _refused(
        l10n.schemeCannotRemovePermission,
        l10n.schemeKeepOneAdminMessage,
      );
    }

    final nextRolePerms = Map<String, bool>.from(current)..[key] = value;
    final nextPerms = Map<String, Map<String, bool>>.from(state.permissions)
      ..[roleId] = nextRolePerms;
    state = state.copyWith(permissions: nextPerms, dirty: true);
    return const ActionResult.success();
  }

  ActionResult toggleAllAdminPermissions(String roleId, bool enableAll) {
    final l10n = ref.read(appLocalizationsProvider);
    final current = permissionsFor(roleId);
    if (!enableAll &&
        hasAllPermissions(current) &&
        _otherFullAdminCount(roleId) == 0) {
      return _refused(
        l10n.schemeCannotRemoveAllPermissions,
        l10n.schemeKeepOneAdminMessage,
      );
    }

    final nextPerms = Map<String, Map<String, bool>>.from(state.permissions)
      ..[roleId] = defaultPermissionMap(allEnabled: enableAll);
    state = state.copyWith(permissions: nextPerms, dirty: true);
    return const ActionResult.success();
  }

  /// Saves roles, hierarchy and permissions together. What the rules would
  /// refuse is explained without asking the server.
  Future<ActionResult> save() async {
    if (state.isBusy || state.isLoadingPermissions || state.loadError != null) {
      return const ActionResult.ignored();
    }

    final l10n = ref.read(appLocalizationsProvider);
    final setup = RoleSetup(
      roles: state.roles,
      scheme: state.scheme,
      permissions: state.permissions,
    );
    state = state.copyWith(isSaving: true);
    try {
      final myRoleId = ref.read(myRoleIdProvider(workspace.id));
      // Unknown until the members have loaded: then the rules decide.
      if (myRoleId != null) {
        final refusal = roleSaveRefusal(
          before: _stored,
          after: setup,
          myRoleId: myRoleId,
        );
        if (refusal != null) throw RoleSaveException(refusal);
      }
      await ref
          .read(workspaceRepositoryProvider)
          .updateWorkspaceSchemeAndPermissions(
            workspace.copyWith(roles: setup.roles, scheme: setup.scheme),
            setup.permissions,
          );
      _stored = setup;

      // Everything else watches live data. Without the check, leaving the
      // screen early would turn a successful save into a failure.
      if (ref.mounted) {
        ref.invalidate(workspaceByIdProvider(workspace.id));
        state = state.copyWith(isSaving: false, dirty: false);
      }
      return ActionResult.success(
        feedback: ActionFeedback(FeedbackTone.success, l10n.schemeSavedToast),
      );
    } catch (e) {
      debugPrint('save scheme error: $e');
      if (ref.mounted) state = state.copyWith(isSaving: false);
      return _refused(
        l10n.schemeSaveErrorToast,
        describeAuthError(e, l10n).message,
        FeedbackTone.error,
      );
    }
  }
}
