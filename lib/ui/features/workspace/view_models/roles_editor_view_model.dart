import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/data/services/role_rules.dart';
import 'package:teamtasks/domain/services/hierarchy_service.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_draft.dart';

part 'roles_editor_view_model.g.dart';

/// Why a permission of a role cannot be switched.
enum PermissionLock {
  /// The user may not edit this role at all.
  readOnly,

  /// Nobody changes the permissions of their own role.
  ownRole,

  /// The user lacks the permission, so they cannot hand it out.
  notHeld,

  /// An admin role holding something the user lacks cannot be limited.
  protectedAdmin,
}

enum RoleNameIssue { empty, taken }

/// A [RolesEditorState] that equals another while everything but the edited
/// permissions is the same. Watch the editor through it wherever permissions
/// are not shown, so that switching one leaves the rest of the screen alone:
///
/// ```dart
/// ref.watch(provider.select(RolesOutline.new)).state
/// ```
@immutable
class RolesOutline {
  const RolesOutline(this.state);

  /// Its edited permissions may be out of date.
  final RolesEditorState state;

  @override
  bool operator ==(Object other) =>
      other is RolesOutline &&
      identical(other.state.workspace, state.workspace) &&
      identical(other.state.stored, state.stored) &&
      other.state.error == state.error &&
      other.state.saving == state.saving &&
      other.state.checkingUsage == state.checkingUsage &&
      setEquals(other.state.edits.added, state.edits.added) &&
      mapEquals(other.state.setup.roles, state.setup.roles) &&
      mapEquals(other.state.setup.scheme, state.setup.scheme);

  @override
  int get hashCode => Object.hash(
    state.workspace,
    state.stored,
    state.saving,
    state.setup.roles.length,
  );
}

@immutable
class RolesEditorState {
  RolesEditorState({
    this.workspace,
    this.stored,
    this.error,
    this.edits = const RoleEdits(),
    this.conflicts = const {},
    this.gone = const {},
    this.refusedRoles,
    this.refusedPermissions,
    this.saving = false,
    this.checkingUsage = false,
  });

  /// The last workspace that loaded. Null until the first one has.
  final WorkspaceContext? workspace;

  /// The roles as they are stored. Null until they have loaded.
  final RoleSetup? stored;

  /// Why nothing has loaded yet.
  final Object? error;
  final RoleEdits edits;

  /// Roles someone else changed in the same place as the user.
  final Set<String> conflicts;

  /// Names of edited roles that someone else deleted.
  final Set<String> gone;

  /// What a refused save wrote, for as long as the names and the reporting
  /// lines, or the permissions, that arrive are still that. The app shows a
  /// write before the server answers and takes it back afterwards, for each of
  /// the two on its own.
  final RoleSetup? refusedRoles;
  final RoleSetup? refusedPermissions;
  final bool saving;
  final bool checkingUsage;

  bool get isBusy => saving || checkingUsage;
  bool get isLoaded => stored != null && workspace != null;

  /// The stored roles with the edits applied: what the screen shows.
  late final RoleSetup setup = stored == null
      ? const RoleSetup(roles: {}, scheme: {}, permissions: {})
      : edits.applyTo(stored!);

  late final bool isDirty = stored != null && edits.changes(stored!);

  String? get myRoleId => workspace?.roleId;

  /// What the user may do now, by what is stored.
  late final Set<String> mine = stored == null
      ? const {}
      : grantedPermissions(stored!.permissions, myRoleId);

  bool get canAdd => mine.contains('roles_add');

  /// Whether the user may change anything here.
  bool get canChange =>
      canAdd || mine.contains('roles_edit') || mine.contains('roles_delete');

  bool isNew(String roleId) => edits.added.contains(roleId);

  /// Whether the name and the manager of [roleId] may change.
  bool canEdit(String roleId) =>
      isNew(roleId) ? canAdd : mine.contains('roles_edit');

  bool canDelete(String roleId) =>
      isNew(roleId) ||
      mine.contains('roles_delete') &&
          roleId != myRoleId &&
          !_isProtected(roleId);

  bool _isProtected(String roleId) {
    final held = grantedPermissions(stored!.permissions, roleId);
    return isAdminRole(stored!.permissions, roleId) && !mine.containsAll(held);
  }

  /// Null when [key] of [roleId] may be switched.
  PermissionLock? lockOf(String roleId, String key) {
    if (!canEdit(roleId)) return PermissionLock.readOnly;
    if (roleId == myRoleId) return PermissionLock.ownRole;
    if (!mine.contains(key)) return PermissionLock.notHeld;
    if (isAllowed(roleId, key) &&
        grantedPermissions(stored!.permissions, roleId).contains(key) &&
        _isProtected(roleId)) {
      return PermissionLock.protectedAdmin;
    }
    return null;
  }

  bool isAllowed(String roleId, String key) =>
      grantedPermissions(setup.permissions, roleId).contains(key);

  int memberCount(String roleId) =>
      workspace?.members.where((m) => m.roleId == roleId).length ?? 0;

  RoleNameIssue? nameIssue(String roleId) {
    final name = setup.roles[roleId]?.trim() ?? '';
    if (name.isEmpty) return RoleNameIssue.empty;
    return _taken(name, except: roleId) ? RoleNameIssue.taken : null;
  }

  bool _taken(String name, {String? except}) => setup.roles.entries.any(
    (role) =>
        role.key != except &&
        role.value.trim().toLowerCase() == name.trim().toLowerCase(),
  );

  RolesEditorState copyWith({
    WorkspaceContext? workspace,
    RoleSetup? stored,
    Object? Function()? error,
    RoleEdits? edits,
    Set<String>? conflicts,
    Set<String>? gone,
    RoleSetup? Function()? refusedRoles,
    RoleSetup? Function()? refusedPermissions,
    bool? saving,
    bool? checkingUsage,
  }) => RolesEditorState(
    workspace: workspace ?? this.workspace,
    stored: stored ?? this.stored,
    error: error == null ? this.error : error(),
    edits: edits ?? this.edits,
    conflicts: conflicts ?? this.conflicts,
    gone: gone ?? this.gone,
    refusedRoles: refusedRoles == null ? this.refusedRoles : refusedRoles(),
    refusedPermissions: refusedPermissions == null
        ? this.refusedPermissions
        : refusedPermissions(),
    saving: saving ?? this.saving,
    checkingUsage: checkingUsage ?? this.checkingUsage,
  );
}

/// Edits the roles of a workspace: their names, who reports to whom and what
/// each may do. Nothing is written before [save].
///
/// Follows the workspace live. It listens instead of watching, so that new
/// data and a refresh are merged into the edits and never replace them.
@riverpod
class RolesEditorViewModel extends _$RolesEditorViewModel {
  @override
  RolesEditorState build(String workspaceId) {
    final workspace = workspaceContextProvider(workspaceId);
    final permissions = rolePermissionsProvider(workspaceId);
    ref
      ..listen(workspace, (_, next) => _receive(next, ref.read(permissions)))
      ..listen(permissions, (_, next) => _receive(ref.read(workspace), next));
    return _merge(
      RolesEditorState(),
      ref.read(workspace),
      ref.read(permissions),
    );
  }

  void _receive(
    AsyncValue<WorkspaceContext> workspace,
    AsyncValue<Map<String, dynamic>> permissions,
  ) => state = _merge(state, workspace, permissions);

  static RolesEditorState _merge(
    RolesEditorState state,
    AsyncValue<WorkspaceContext> workspace,
    AsyncValue<Map<String, dynamic>> permissions,
  ) {
    final context = workspace.value;
    final roles = permissions.value;
    if (context == null || roles == null) {
      return state.copyWith(error: () => workspace.error ?? permissions.error);
    }
    // While saving, what arrives is this very save, shown before the server
    // has agreed to it. It settles in [save].
    if (state.saving) return state.copyWith(workspace: context);
    final arrived = RoleSetup(
      roles: context.workspace.roles ?? const {},
      scheme: context.workspace.scheme ?? const {},
      permissions: roles,
    );
    final before = state.stored;
    if (before == null) {
      return state.copyWith(
        workspace: context,
        stored: arrived,
        error: () => null,
      );
    }
    // Taking a refused write for the stored roles would drop the edits in it.
    final refusedRoles = switch (state.refusedRoles) {
      final refused? when sameRoles(refused, arrived) => refused,
      _ => null,
    };
    final refusedPermissions = switch (state.refusedPermissions) {
      final refused? when samePermissions(refused, arrived) => refused,
      _ => null,
    };
    final stored = RoleSetup(
      roles: refusedRoles == null ? arrived.roles : before.roles,
      scheme: refusedRoles == null ? arrived.scheme : before.scheme,
      permissions: refusedPermissions == null
          ? arrived.permissions
          : before.permissions,
    );
    final rebased = state.edits.rebase(before, stored);
    return state.copyWith(
      workspace: context,
      stored: stored,
      error: () => null,
      edits: rebased.edits,
      conflicts: {...state.conflicts, ...rebased.conflicts}
        ..retainAll(stored.roles.keys),
      gone: {...state.gone, ...rebased.gone},
      refusedRoles: () => refusedRoles,
      refusedPermissions: () => refusedPermissions,
    );
  }

  static ActionResult _refused(
    String title, [
    String? message,
    FeedbackTone tone = FeedbackTone.warning,
  ]) => ActionResult.failure(ActionFeedback(tone, title, message));

  bool get _editable => state.isLoaded && !state.isBusy;

  /// Why [name] cannot be given to a new role; null when it can.
  RoleNameIssue? newNameIssue(String name) => name.trim().isEmpty
      ? RoleNameIssue.empty
      : state._taken(name)
      ? RoleNameIssue.taken
      : null;

  /// Adds a role that may do nothing yet. Its id is the result's value.
  ActionResult<String> addRole(String name) {
    if (!_editable || !state.canAdd || newNameIssue(name) != null) {
      return const ActionResult.ignored();
    }
    final id = _newId();
    state = state.copyWith(
      edits: state.edits.copyWith(
        added: {...state.edits.added, id},
        names: {...state.edits.names, id: name},
      ),
    );
    return ActionResult.success(value: id);
  }

  /// Made from the time, and moved on past the ids in use: two roles may be
  /// added within one tick of the clock.
  String _newId() {
    final used = {
      ...state.setup.roles.keys,
      ...?state.stored?.roles.keys,
      ...state.edits.deleted,
    };
    var id = ref.read(clockProvider)().microsecondsSinceEpoch;
    while (used.contains('$id')) {
      id++;
    }
    return '$id';
  }

  void rename(String roleId, String name) {
    if (!_editable || !state.canEdit(roleId)) return;
    state = state.copyWith(
      edits: state.edits.copyWith(names: {...state.edits.names, roleId: name}),
    );
  }

  /// Makes [roleId] report to [managerId], or to nobody. Refused when that
  /// would close a circle.
  ActionResult setManager(String roleId, String? managerId) {
    if (!_editable || !state.canEdit(roleId)) {
      return const ActionResult.ignored();
    }
    final setup = state.setup;
    if (HierarchyService.wouldCreateCycle(roleId, managerId, setup.scheme)) {
      final l10n = ref.read(appLocalizationsProvider);
      return _refused(
        l10n.schemeCycleWarning,
        l10n.pplCycle(
          '\u2068${setup.roles[roleId]}\u2069',
          '\u2068${setup.roles[managerId]}\u2069',
        ),
      );
    }
    state = state.copyWith(
      edits: state.edits.copyWith(
        managers: {...state.edits.managers, roleId: managerId},
      ),
    );
    return const ActionResult.success();
  }

  void setPermission(String roleId, String key, {required bool value}) {
    if (!_editable || state.lockOf(roleId, key) != null) return;
    state = state.copyWith(
      edits: state.edits.setPermission(
        roleId,
        key,
        value: value,
        stored: state.stored!,
      ),
    );
  }

  /// Marks [roleId] for deletion on the next save. Refused while a member or
  /// an invitation still uses it.
  Future<ActionResult> deleteRole(String roleId) async {
    if (!_editable || !state.canDelete(roleId)) {
      return const ActionResult.ignored();
    }
    if (!state.isNew(roleId)) {
      state = state.copyWith(checkingUsage: true);
      try {
        final refusal = await _usageRefusal(roleId);
        if (refusal != null) return refusal;
      } catch (e) {
        debugPrint('deleteRole error: $e');
        return _failure(
          ref.read(appLocalizationsProvider).schemeCannotDeleteTitle,
          e,
        );
      } finally {
        if (ref.mounted) state = state.copyWith(checkingUsage: false);
      }
      if (!ref.mounted) return const ActionResult.ignored();
    }
    state = state.copyWith(edits: state.edits.delete(roleId));
    return const ActionResult.success();
  }

  Future<ActionResult?> _usageRefusal(String roleId) async {
    final l10n = ref.read(appLocalizationsProvider);
    final invitations = ref.read(invitationRepositoryProvider);
    final memberships = ref.read(membershipRepositoryProvider);
    final members = await memberships.getActiveMembersCountForRole(
      workspaceId,
      roleId,
    );
    if (members > 0) {
      return _refused(
        l10n.schemeCannotDeleteTitle,
        l10n.pplDeleteMembers(members),
      );
    }
    final pending = await invitations.getPendingAssignmentsCountForRole(
      workspaceId,
      roleId,
    );
    return pending == 0
        ? null
        : _refused(
            l10n.schemeCannotDeleteTitle,
            l10n.pplDeleteInvites(pending),
          );
  }

  ActionResult _failure(String title, Object error) => _refused(
    title,
    describeAccountError(error, ref.read(appLocalizationsProvider)).message,
    FeedbackTone.error,
  );

  void discard() {
    if (state.isBusy) return;
    state = state.copyWith(
      edits: const RoleEdits(),
      conflicts: const {},
      gone: const {},
    );
  }

  void dismissNotices() =>
      state = state.copyWith(conflicts: const {}, gone: const {});

  /// Writes every edit at once. What the security rules would refuse is
  /// explained without asking the server.
  Future<ActionResult> save() async {
    if (!_editable || !state.isDirty) return const ActionResult.ignored();
    final l10n = ref.read(appLocalizationsProvider);
    final before = state.stored!;
    final after = completeFullAdmins(state.setup, state.mine);
    final workspace = state.workspace!.workspace;

    final issue = after.roles.keys.map(state.nameIssue).nonNulls.firstOrNull;
    if (issue != null) {
      return _refused(l10n.schemeSaveErrorToast, switch (issue) {
        RoleNameIssue.empty => l10n.pplNameEmpty,
        RoleNameIssue.taken => l10n.pplNameTaken,
      });
    }
    if (hasReportingCircle(after) && !hasReportingCircle(before)) {
      return _refused(l10n.schemeSaveErrorToast, l10n.pplCycleSave);
    }
    final refusal = roleSaveRefusal(
      before: before,
      after: after,
      myRoleId: state.myRoleId,
    );
    if (refusal != null) {
      return _failure(l10n.schemeSaveErrorToast, RoleSaveException(refusal));
    }

    state = state.copyWith(saving: true);
    final repository = ref.read(workspaceRepositoryProvider);
    try {
      // Someone may have been given the role since it was marked.
      for (final roleId in state.edits.deleted) {
        final inUse = await _usageRefusal(roleId);
        if (!ref.mounted) return const ActionResult.ignored();
        if (inUse != null) {
          _settle(stored: before);
          return inUse;
        }
      }
      await repository.updateWorkspaceSchemeAndPermissions(
        workspace.copyWith(roles: after.roles, scheme: after.scheme),
        after.permissions,
      );
      if (ref.mounted) {
        state = state.copyWith(
          edits: const RoleEdits(),
          conflicts: const {},
          gone: const {},
        );
        _settle(stored: after);
      }
      return ActionResult.success(
        feedback: ActionFeedback(FeedbackTone.success, l10n.schemeSavedToast),
      );
    } catch (e) {
      debugPrint('save roles error: $e');
      // The edits stay, on top of what was stored before.
      if (ref.mounted) _settle(stored: before, refused: after);
      return _refused(
        l10n.schemeSaveErrorToast,
        describeAccountError(e, l10n).message,
        FeedbackTone.error,
      );
    }
  }

  /// Ends a save on [stored] and catches up with what arrived during it.
  void _settle({required RoleSetup stored, RoleSetup? refused}) {
    state = _merge(
      state.copyWith(
        saving: false,
        stored: stored,
        // Only what the save changed is taken back.
        refusedRoles: () =>
            refused == null || sameRoles(refused, stored) ? null : refused,
        refusedPermissions: () =>
            refused == null || samePermissions(refused, stored)
            ? null
            : refused,
      ),
      ref.read(workspaceContextProvider(workspaceId)),
      ref.read(rolePermissionsProvider(workspaceId)),
    );
  }
}
