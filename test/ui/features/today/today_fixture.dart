import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/permissions_model.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/services/task_grouping.dart';
import 'package:teamtasks/ui/features/shell/view_models/shell_view_model.dart';

import '../../../router/router_harness.dart';

/// A Tuesday.
final kNow = DateTime(2026, 12, 22, 12);

TaskModel todayTask(
  String id,
  String title, {
  int dueInDays = 0,
  TaskStatus status = TaskStatus.assigned,
  TaskPriority priority = TaskPriority.normal,
  String worker = 'u1',
}) => TaskModel(
  id: id,
  workspaceId: 'w1',
  title: title,
  description: '',
  type: priority.value,
  assigneeId: 'u1',
  workerId: worker,
  creatorId: 'u2',
  status: status.value,
  createdAt: kNow,
  dueAt: DateTime(kNow.year, kNow.month, kNow.day + dueInDays, 17),
);

/// One or more tasks in every group; Omar's is waiting for a review.
List<TaskModel> sampleTasks({bool arabic = false}) {
  String t(String en, String ar) => arabic ? ar : en;
  return [
    todayTask(
      'review',
      t('Floor plan, second draft', 'مخطط الطابق، المسودة الثانية'),
      dueInDays: 1,
      status: TaskStatus.submittedForReview,
      worker: 'u2',
    ),
    todayTask(
      'returned',
      t('Update the supplier list', 'تحديث قائمة الموردين'),
      dueInDays: 2,
      status: TaskStatus.rejected,
    ),
    todayTask(
      'late1',
      t(
        'Send the signed supply contract back to the company',
        'إعادة عقد التوريد الموقّع إلى الشركة قبل نهاية الأسبوع',
      ),
      dueInDays: -3,
      priority: TaskPriority.veryUrgent,
    ),
    todayTask('late2', t('Renew the permit', 'تجديد التصريح'), dueInDays: -1),
    todayTask(
      'today',
      t('Order the cables', 'طلب الكابلات'),
      priority: TaskPriority.urgent,
    ),
    todayTask('soon', t('Book the venue', 'حجز القاعة'), dueInDays: 3),
  ];
}

TodayGroups groupsOf(List<TaskModel> tasks) =>
    groupForToday(tasks, now: kNow, uid: 'u1');

WorkspaceMemberModel _member(String uid, String name) => WorkspaceMemberModel(
  uid: uid,
  email: '$uid@example.com',
  displayName: name,
  joinedAt: kNow,
);

final kMembers = [_member('u1', 'Sara Ali'), _member('u2', 'Omar Nabil')];

/// What the Today screen reads besides the selected workspace.
/// [todayGroupsProvider] is replaced because it does not follow
/// [clockProvider].
List<Override> todayData(AsyncValue<TodayGroups> groups) => [
  clockProvider.overrideWithValue(() => kNow),
  todayGroupsProvider('w1').overrideWithValue(groups),
  workspaceContextProvider('w1').overrideWith(
    (_) => WorkspaceContext(
      uid: 'u1',
      workspace: kWorkspace,
      members: kMembers,
      permissions: Permissions.fromMap(const {}),
    ),
  ),
];

/// [todayData] for the screen on its own, without the router and the shell.
List<Override> todayOverrides(
  AsyncValue<TodayGroups> groups, {
  bool canAddTasks = true,
}) => [
  ...todayData(groups),
  authStateProvider.overrideWith((_) => Stream.value(TestUser())),
  selectedWorkspaceProvider.overrideWithValue(kWorkspace),
  canAddTasksProvider.overrideWithValue(canAddTasks),
  shellAccountProvider.overrideWithValue((name: 'Sara Ali', imageUrl: null)),
];
