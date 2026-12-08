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
  static String titleForLocation(String location) {
    if (location == home) return 'مهامي · TeamTasks';
    if (location == assigned) return 'المهام المسندة · TeamTasks';
    if (location == history) return 'سجل المهام · TeamTasks';
    if (location == workspaceSettings) return 'إعدادات المساحة · TeamTasks';
    if (location == settings) return 'الإعدادات · TeamTasks';
    if (location == editProfile) return 'تعديل الحساب · TeamTasks';
    if (location == addWorkspace) return 'مساحة عمل جديدة · TeamTasks';
    if (location == notifications) return 'التنبيهات · TeamTasks';
    if (location == addTask) return 'مهمة جديدة · TeamTasks';
    if (location == auth) return 'تسجيل الدخول · TeamTasks';
    if (location == forgotPassword) return 'استعادة كلمة المرور · TeamTasks';
    if (location == verify) return 'تأكيد البريد · TeamTasks';
    if (location.endsWith('/edit') && location.startsWith('/tasks/')) {
      return 'تعديل المهمة · TeamTasks';
    }
    if (location.startsWith('/tasks/')) return 'تفاصيل المهمة · TeamTasks';
    if (location.startsWith('/workspace/')) {
      if (location.endsWith('/members')) return 'الأعضاء · TeamTasks';
      if (location.endsWith('/scheme')) return 'الهيكل التنظيمي · TeamTasks';
      return 'تعديل المساحة · TeamTasks';
    }
    if (location.startsWith('/invitations/')) return 'تفاصيل الدعوة · TeamTasks';
    return 'TeamTasks';
  }
}
