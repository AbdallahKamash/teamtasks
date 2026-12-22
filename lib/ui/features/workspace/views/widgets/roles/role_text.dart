import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_draft.dart';
import 'package:teamtasks/ui/features/workspace/view_models/roles_editor_view_model.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart';

String groupTitle(AppLocalizations l10n, PermissionGroup group) =>
    switch (group) {
      PermissionGroup.workspace => l10n.permCategoryWorkspace,
      PermissionGroup.tasks => l10n.permCategoryTasks,
      PermissionGroup.roles => l10n.pplRolesSection,
      PermissionGroup.people => l10n.permCategoryPeople,
    };

/// What a permission is called and what someone who has it can do.
({String title, String description}) permissionText(
  AppLocalizations l10n,
  String key,
) {
  final (title, description) = switch (key) {
    'workspace_edit' => (
      l10n.pplPermWorkspaceEdit,
      l10n.pplPermWorkspaceEditDesc,
    ),
    'workspace_delete' => (
      l10n.pplPermWorkspaceDelete,
      l10n.pplPermWorkspaceDeleteDesc,
    ),
    'tasks_add' => (l10n.pplPermTasksAdd, l10n.pplPermTasksAddDesc),
    'tasks_edit' => (l10n.pplPermTasksEdit, l10n.pplPermTasksEditDesc),
    'tasks_delete' => (l10n.pplPermTasksDelete, l10n.pplPermTasksDeleteDesc),
    'roles_add' => (l10n.pplPermRolesAdd, l10n.pplPermRolesAddDesc),
    'roles_edit' => (l10n.pplPermRolesEdit, l10n.pplPermRolesEditDesc),
    'roles_delete' => (l10n.pplPermRolesDelete, l10n.pplPermRolesDeleteDesc),
    'people_add' => (l10n.pplPermPeopleAdd, l10n.pplPermPeopleAddDesc),
    'people_edit' => (l10n.pplPermPeopleEdit, l10n.pplPermPeopleEditDesc),
    'people_delete' => (l10n.pplPermPeopleDelete, l10n.pplPermPeopleDeleteDesc),
    _ => throw ArgumentError.value(key, 'key', 'is not shown'),
  };
  return (title: title, description: description);
}

String lockReason(AppLocalizations l10n, PermissionLock lock) => switch (lock) {
  PermissionLock.readOnly => l10n.pplReadOnly,
  PermissionLock.ownRole => l10n.pplLockOwn,
  PermissionLock.notHeld => l10n.pplLockNotHeld,
  PermissionLock.protectedAdmin => l10n.pplLockAdmin,
};

String nameIssueText(AppLocalizations l10n, RoleNameIssue issue) =>
    switch (issue) {
      RoleNameIssue.empty => l10n.pplNameEmpty,
      RoleNameIssue.taken => l10n.pplNameTaken,
    };

/// The name of a role. A role whose name is being retyped may have none.
String roleName(AppLocalizations l10n, RolesEditorState state, String roleId) {
  final name = state.setup.roles[roleId]?.trim() ?? '';
  return name.isEmpty ? l10n.pplRoleName : name;
}

/// "Reports to Lead", or that the role has nobody above it.
String reportsToText(
  AppLocalizations l10n,
  RolesEditorState state,
  String roleId,
) {
  final manager = managerOf(state.setup, roleId);
  return manager == null
      ? l10n.pplCompletesDirectly
      : l10n.pplReportsTo(isolate(roleName(l10n, state, manager)));
}

/// Names in one sentence, each in its own direction.
String joinNames(AppLocalizations l10n, Iterable<String> names) =>
    names.map(isolate).join(l10n.localeName.startsWith('ar') ? '، ' : ', ');
