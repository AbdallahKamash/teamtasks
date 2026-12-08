import 'dart:ui';

import 'package:teamtasks/l10n/app_localizations.dart';

/// Canonical route paths and typed path builders for TeamTasks.
abstract final class AppRoutes {
  // Auth & public routes
  static const String launch = '/';
  static const String auth = '/auth';
  static const String forgotPassword = '/forgot-password';
  static const String verify = '/verify';

  // StatefulShellRoute tab branches
  static const String home = '/home';
  static const String assigned = '/assigned';
  static const String history = '/history';
  static const String workspaceSettings = '/workspace-settings';

  // Root-pushed feature routes
  static const String settings = '/settings';
  static const String editProfile = '/edit-profile';
  static const String addWorkspace = '/add-workspace';
  static const String notifications = '/notifications';
  static const String addTask = '/add-task';

  // Parameterized routes (deep-link & refresh safe)
  static String taskDetail(String taskId) => '/tasks/$taskId';
  static String editTask(String taskId) => '/tasks/$taskId/edit';
  static String editWorkspace(String workspaceId) =>
      '/workspace/$workspaceId/edit';
  static String editWorkspaceScheme(String workspaceId) =>
      '/workspace/$workspaceId/scheme';
  static String workspaceUsers(String workspaceId) =>
      '/workspace/$workspaceId/members';
  static String invitationDetail(String assignmentId) =>
      '/invitations/$assignmentId';

  /// Returns a localized browser tab / OS task title for any route location.
  static String titleForLocation(String location, [AppLocalizations? l10n]) {
    final t = l10n ?? lookupAppLocalizations(const Locale('ar'));
    if (location == home) return t.tabTitleMyTasks;
    if (location == assigned) return t.tabTitleAssigned;
    if (location == history) return t.tabTitleHistory;
    if (location == workspaceSettings) return t.tabTitleWorkspaceSettings;
    if (location == settings) return t.tabTitleSettings;
    if (location == editProfile) return t.tabTitleEditProfile;
    if (location == addWorkspace) return t.tabTitleAddWorkspace;
    if (location == notifications) return t.tabTitleNotifications;
    if (location == addTask) return t.tabTitleAddTask;
    if (location == auth) return t.tabTitleAuth;
    if (location == forgotPassword) return t.tabTitleForgotPassword;
    if (location == verify) return t.tabTitleVerify;
    if (location.endsWith('/edit') && location.startsWith('/tasks/')) {
      return t.tabTitleEditTask;
    }
    if (location.startsWith('/tasks/')) return t.tabTitleTaskDetail;
    if (location.startsWith('/workspace/')) {
      if (location.endsWith('/members')) return t.tabTitleMembers;
      if (location.endsWith('/scheme')) return t.tabTitleScheme;
      return t.tabTitleEditWorkspace;
    }
    if (location.startsWith('/invitations/')) return t.tabTitleInvitation;
    return t.appName;
  }
}
