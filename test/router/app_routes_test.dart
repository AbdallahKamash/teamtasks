import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/l10n/app_localizations_en.dart';
import 'package:teamtasks/router/app_routes.dart';

void main() {
  test('builders produce the paths of the route map', () {
    expect(AppRoutes.taskDetail('abc'), '/tasks/abc');
    expect(AppRoutes.taskEdit('abc'), '/tasks/abc/edit');
    expect(AppRoutes.taskDetail('a/b'), '/tasks/a%2Fb');
    expect(AppRoutes.workspaceEdit('w1'), '/workspaces/w1/edit');
    expect(AppRoutes.workspaceMembers('w1'), '/workspaces/w1/members');
    expect(AppRoutes.workspaceRoles('w1'), '/workspaces/w1/roles');
    for (final tab in TasksTab.values) {
      final uri = Uri.parse(AppRoutes.tasksTab(tab));
      expect(uri.path, AppRoutes.tasks);
      expect(TasksTab.parse(uri.queryParameters['tab']), tab);
    }
    expect(TasksTab.parse(null), TasksTab.mine);
    expect(TasksTab.parse('nonsense'), TasksTab.mine);
  });

  test('titles follow the location and the language', () {
    final en = AppLocalizationsEn();
    const titles = {
      '/': 'TeamTasks',
      '/unknown': 'TeamTasks',
      '/sign-up': 'Create account · TeamTasks',
      '/today': 'Today · TeamTasks',
      '/tasks': 'Tasks · TeamTasks',
      '/tasks?tab=done': 'Task History · TeamTasks',
      '/tasks/new': 'New Task · TeamTasks',
      '/tasks/t1': 'Task Details · TeamTasks',
      '/tasks/t1/edit': 'Edit Task · TeamTasks',
      '/inbox': 'Inbox · TeamTasks',
      '/workspace': 'Workspace · TeamTasks',
      '/workspaces/new': 'New Workspace · TeamTasks',
      '/workspaces/w1/members': 'Members · TeamTasks',
      '/workspaces/w1/roles': 'Roles · TeamTasks',
      '/settings/password': 'Change password · TeamTasks',
    };
    titles.forEach(
      (location, title) =>
          expect(AppRoutes.titleForLocation(location, en), title),
    );
    expect(AppRoutes.titleForLocation('/today'), 'اليوم · TeamTasks');
  });
}
