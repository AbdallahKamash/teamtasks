import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/services/hierarchy_service.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

part 'workspace_scheme_view_model.g.dart';

const List<String> allPermissionKeys = [
  'tasks_add',
  'tasks_edit',
  'tasks_delete',
  'messages_add',
  'messages_edit',
  'messages_delete',
  'workspace_edit',
  'workspace_delete',
  'roles_add',
  'roles_edit',
  'roles_delete',
  'people_add',
  'people_edit',
  'people_delete',
];

Map<String, bool> defaultPermissionMap({bool allEnabled = false}) => {
      for (final key in allPermissionKeys) key: allEnabled,
    };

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
  @override
  WorkspaceSchemeUiState build(WorkspaceModel workspace) {
    final initialRoles = Map<String, String>.from(workspace.roles ?? const {});
    final initialScheme = Map<String, String>.from(workspace.scheme ?? const {});
    unawaited(Future.microtask(loadPermissions));
    return WorkspaceSchemeUiState(
      roles: initialRoles,
      scheme: initialScheme,
      permissions: const {},
      isLoadingPermissions: true,
    );
  }

  static bool hasAllPermissions(Map<String, bool> perms) =>
      allPermissionKeys.every((k) => perms[k] == true);

  Map<String, bool> permissionsFor(String roleId) {
    final existing = state.permissions[roleId];
    return {
      for (final key in allPermissionKeys) key: existing?[key] == true,
    };
  }

  int _otherFullAdminCount(String excludingRoleId) {
    return state.roles.keys.where((id) {
      if (id == excludingRoleId) return false;
      return hasAllPermissions(permissionsFor(id));
    }).length;
  }

  Future<void> loadPermissions() async {
    state = state.copyWith(isLoadingPermissions: true, clearLoadError: true);
    final sub = ref.listen(rolePermissionsProvider(workspace.id), (_, _) {});
    try {
      final raw = await ref.read(
        rolePermissionsProvider(workspace.id).future,
      );
      if (!ref.mounted) return;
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

  bool addRole(String rawTitle) {
    final l10n = ref.read(appLocalizationsProvider);
    final title = rawTitle.trim();
    if (title.isEmpty) return false;
    if (state.roles.values.any((existing) => existing.trim() == title)) {
      Toast.warning(
        l10n.schemeRoleExistsTitle,
        message: l10n.schemeRoleExistsMessage,
      );
      return false;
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
    return true;
  }

  Future<void> removeRole(String roleId) async {
    if (state.isBusy) return;
    final l10n = ref.read(appLocalizationsProvider);
    if (hasAllPermissions(permissionsFor(roleId)) &&
        _otherFullAdminCount(roleId) == 0) {
      Toast.warning(
        l10n.schemeCannotDeleteTitle,
        message: l10n.schemeKeepOneAdminMessage,
      );
      return;
    }

    state = state.copyWith(isCheckingRemoval: true);
    try {
      final repo = ref.read(workspaceRepositoryProvider);
      final pendingCount = await repo.getPendingAssignmentsCountForRole(
        workspace.id,
        roleId,
      );
      if (pendingCount > 0) {
        Toast.error(
          l10n.schemeCannotDeleteTitle,
          message: l10n.schemePendingInvitesMessage(pendingCount),
        );
        return;
      }

      final activeCount = await repo.getActiveMembersCountForRole(
        workspace.id,
        roleId,
      );
      if (activeCount > 0) {
        Toast.error(
          l10n.schemeCannotDeleteTitle,
          message: l10n.schemeActiveMembersMessage(activeCount),
        );
        return;
      }

      if (!ref.mounted) return;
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
    } catch (e) {
      debugPrint('removeRole error: $e');
      Toast.error(
        l10n.schemeVerifyRoleError,
        message: describeAuthError(e, l10n).message,
      );
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isCheckingRemoval: false);
      }
    }
  }

  void setManager(String roleId, String? managerId) {
    if (managerId == null) {
      final next = Map<String, String>.from(state.scheme)..remove(roleId);
      state = state.copyWith(scheme: next, dirty: true);
      return;
    }

    if (HierarchyService.wouldCreateCycle(roleId, managerId, state.scheme)) {
      Toast.warning(ref.read(appLocalizationsProvider).schemeCycleWarning);
      return;
    }

    final next = Map<String, String>.from(state.scheme)..[roleId] = managerId;
    state = state.copyWith(scheme: next, dirty: true);
  }

  void setPermission(String roleId, String key, bool value) {
    final l10n = ref.read(appLocalizationsProvider);
    final current = permissionsFor(roleId);
    if (!value &&
        hasAllPermissions(current) &&
        _otherFullAdminCount(roleId) == 0) {
      Toast.warning(
        l10n.schemeCannotRemovePermission,
        message: l10n.schemeKeepOneAdminMessage,
      );
      return;
    }

    final nextRolePerms = Map<String, bool>.from(current)..[key] = value;
    final nextPerms = Map<String, Map<String, bool>>.from(state.permissions)
      ..[roleId] = nextRolePerms;
    state = state.copyWith(permissions: nextPerms, dirty: true);
  }

  void toggleAllAdminPermissions(String roleId, bool enableAll) {
    final l10n = ref.read(appLocalizationsProvider);
    final current = permissionsFor(roleId);
    if (!enableAll &&
        hasAllPermissions(current) &&
        _otherFullAdminCount(roleId) == 0) {
      Toast.warning(
        l10n.schemeCannotRemoveAllPermissions,
        message: l10n.schemeKeepOneAdminMessage,
      );
      return;
    }

    final nextPerms = Map<String, Map<String, bool>>.from(state.permissions)
      ..[roleId] = defaultPermissionMap(allEnabled: enableAll);
    state = state.copyWith(permissions: nextPerms, dirty: true);
  }

  Future<bool> save() async {
    if (state.isBusy || state.isLoadingPermissions || state.loadError != null) {
      return false;
    }

    final l10n = ref.read(appLocalizationsProvider);
    state = state.copyWith(isSaving: true);
    try {
      final updatedWorkspace = workspace.copyWith(
        roles: state.roles,
        scheme: state.scheme,
      );
      await ref
          .read(workspaceRepositoryProvider)
          .updateWorkspaceSchemeAndPermissions(
            updatedWorkspace,
            state.permissions,
          );

      ref.invalidate(rolePermissionsProvider(workspace.id));
      ref.invalidate(currentUserPermissionsProvider);
      ref.invalidate(workspacesProvider);
      ref.invalidate(workspaceByIdProvider(workspace.id));

      if (ref.mounted) {
        state = state.copyWith(isSaving: false, dirty: false);
      }
      Toast.success(l10n.schemeSavedToast);
      return true;
    } catch (e) {
      debugPrint('save scheme error: $e');
      if (ref.mounted) state = state.copyWith(isSaving: false);
      Toast.error(
        l10n.schemeSaveErrorToast,
        message: describeAuthError(e, l10n).message,
      );
      return false;
    }
  }
}
