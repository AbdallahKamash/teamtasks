import 'dart:ui';

import 'package:teamtasks/l10n/app_localizations.dart';

/// The tabs of the Tasks screen. The names are the values of `?tab=`.
enum TasksTab {
  mine,
  assigned,
  done;

  /// Anything unknown opens [mine].
  static TasksTab parse(String? value) =>
      values.asNameMap()[value] ?? TasksTab.mine;
}

/// Every path of the app. See the route map in `docs/REDESIGN_PLAN.md`.
///
/// Shell destinations are opened with `context.go`, everything else with
/// `context.push`, so that Back returns to where the user came from.
abstract final class AppRoutes {
  /// Decides where to go and shows nothing.
  static const String launch = '/';

  // Signed out.
  static const String welcome = '/welcome';
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String forgotPassword = '/forgot-password';

  // Signed in, on the way into the app.
  static const String verify = '/verify';
  static const String start = '/start';

  // Shell destinations.
  static const String today = '/today';
  static const String tasks = '/tasks';
  static const String inbox = '/inbox';
  static const String workspace = '/workspace';

  static const String taskNew = '/tasks/new';
  static const String workspaceNew = '/workspaces/new';

  static const String settings = '/settings';
  static const String settingsProfile = '/settings/profile';
  static const String settingsPassword = '/settings/password';
  static const String settingsDeleteAccount = '/settings/delete-account';

  /// Debug builds only.
  static const String designGallery = '/_design';

  static String tasksTab(TasksTab tab) => '$tasks?tab=${tab.name}';

  static String taskDetail(String id) => '$tasks/${Uri.encodeComponent(id)}';
  static String taskEdit(String id) => '${taskDetail(id)}/edit';

  static String workspaceEdit(String id) => '${_workspace(id)}/edit';
  static String workspaceMembers(String id) => '${_workspace(id)}/members';
  static String workspaceRoles(String id) => '${_workspace(id)}/roles';
  static String _workspace(String id) =>
      '/workspaces/${Uri.encodeComponent(id)}';

  // Former names, for the legacy screens until they are deleted.
  @Deprecated('Use today')
  static const String home = today;
  @Deprecated('Use tasksTab(TasksTab.assigned)')
  static const String assigned = '/tasks?tab=assigned';
  @Deprecated('Use tasksTab(TasksTab.done)')
  static const String history = '/tasks?tab=done';
  @Deprecated('Use workspace')
  static const String workspaceSettings = workspace;
  @Deprecated('Use signIn or signUp')
  static const String auth = signIn;
  @Deprecated('Use settingsProfile')
  static const String editProfile = settingsProfile;
  @Deprecated('Use workspaceNew')
  static const String addWorkspace = workspaceNew;
  @Deprecated('Use inbox')
  static const String notifications = inbox;
  @Deprecated('Use taskNew')
  static const String addTask = taskNew;
  @Deprecated('Use taskEdit')
  static String editTask(String taskId) => taskEdit(taskId);
  @Deprecated('Use workspaceEdit')
  static String editWorkspace(String workspaceId) => workspaceEdit(workspaceId);
  @Deprecated('Use workspaceRoles')
  static String editWorkspaceScheme(String workspaceId) =>
      workspaceRoles(workspaceId);
  @Deprecated('Use workspaceMembers')
  static String workspaceUsers(String workspaceId) =>
      workspaceMembers(workspaceId);
  @Deprecated('Invitations are answered in the inbox')
  static String invitationDetail(String assignmentId) => inbox;

  /// The localized browser tab or OS task title for [location].
  static String titleForLocation(String location, [AppLocalizations? l10n]) {
    final t = l10n ?? lookupAppLocalizations(const Locale('ar'));
    String page(String name) => '$name · ${t.appName}';

    final uri = Uri.tryParse(location);
    return switch (uri?.pathSegments ?? const <String>[]) {
      ['sign-in'] => t.tabTitleAuth,
      ['sign-up'] => page(t.authSignUpTitle),
      ['forgot-password'] => t.tabTitleForgotPassword,
      ['verify'] => t.tabTitleVerify,
      ['start'] => page(t.shellGetStarted),
      ['today'] => page(t.shellToday),
      ['tasks'] => switch (TasksTab.parse(uri!.queryParameters['tab'])) {
        TasksTab.mine => page(t.shellTasks),
        TasksTab.assigned => t.tabTitleAssigned,
        TasksTab.done => t.tabTitleHistory,
      },
      ['tasks', 'new'] => t.tabTitleAddTask,
      ['tasks', _] => t.tabTitleTaskDetail,
      ['tasks', _, 'edit'] => t.tabTitleEditTask,
      ['inbox'] => page(t.shellInbox),
      ['workspace'] => page(t.shellWorkspace),
      ['workspaces', 'new'] => t.tabTitleAddWorkspace,
      ['workspaces', _, 'edit'] => t.tabTitleEditWorkspace,
      ['workspaces', _, 'members'] => t.tabTitleMembers,
      ['workspaces', _, 'roles'] => page(t.shellRoles),
      ['settings'] => t.tabTitleSettings,
      ['settings', 'profile'] => t.tabTitleEditProfile,
      ['settings', 'password'] => page(t.shellChangePassword),
      ['settings', 'delete-account'] => page(t.shellDeleteAccount),
      _ => t.appName,
    };
  }
}
