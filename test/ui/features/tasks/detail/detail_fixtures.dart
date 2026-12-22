import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/providers/activity_providers.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/permissions_model.dart';
import 'package:teamtasks/domain/models/task_activity.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_view_model.dart';

/// Wednesday 13 May 2026, noon.
final kNow = DateTime(2026, 5, 13, 12);

const kEditor = {'tasks_edit': true, 'tasks_add': true, 'tasks_delete': true};

WorkspaceMemberModel member(String uid, String name, [String? role]) =>
    WorkspaceMemberModel(
      uid: uid,
      email: '$uid@test.com',
      displayName: name,
      roleId: role,
      joinedAt: DateTime(2026),
    );

/// Lina is reviewed by Omar. Nour is an admin whom nobody reviews. Sami holds
/// a role without any relation to the other two.
final kTeam = [
  member('lina', 'Lina Haddad', 'field'),
  member('omar', 'Omar Saleh', 'lead'),
  member('nour', 'Nour Aziz', 'admin'),
  member('sami', 'Sami Khoury', 'guest'),
];

WorkspaceContext team(
  String uid, {
  List<WorkspaceMemberModel>? members,
  Map<String, bool> permissions = const {},
  String id = 'w1',
}) => WorkspaceContext(
  uid: uid,
  workspace: WorkspaceModel(
    id: id,
    name: 'Field operations',
    color: '#1F6FEB',
    createdAt: DateTime(2026),
    roles: const {
      'field': 'Field',
      'lead': 'Team lead',
      'admin': 'Admin',
      'guest': 'Guest',
    },
    scheme: const {'field': 'lead', 'lead': 'admin'},
  ),
  members: members ?? kTeam,
  permissions: Permissions.fromMap(permissions),
);

TaskModel sampleTask({
  TaskStatus status = TaskStatus.assigned,
  String? workerId = 'lina',
  String? assigneeId,
  String title = 'Confirm the supplier for the site cables',
  String description = 'Call both suppliers and compare delivery dates.',
  List<ChecklistItem>? checklist,
  Map<String, dynamic>? meta,
  DateTime? dueAt,
  TaskPriority priority = TaskPriority.urgent,
  String workspaceId = 'w1',
  String creatorId = 'nour',
}) => TaskModel(
  id: 't1',
  workspaceId: workspaceId,
  title: title,
  description: description,
  type: priority.value,
  assigneeId:
      assigneeId ??
      (status.isPendingReview || status.isCompleted ? 'omar' : workerId),
  workerId: workerId,
  creatorId: creatorId,
  status: status.value,
  createdAt: DateTime(2026, 5, 4, 9, 30),
  dueAt: dueAt ?? DateTime(2026, 5, 15, 23, 59, 59),
  meta: meta,
  checklist:
      checklist ??
      const [
        ChecklistItem(id: 'a', title: 'Call the first supplier', done: true),
        ChecklistItem(id: 'b', title: 'Call the second supplier'),
        ChecklistItem(id: 'c', title: 'Send the comparison'),
      ],
);

TaskActivity entry(
  String id,
  TaskActivityType type, {
  String author = 'lina',
  String name = 'Lina Haddad',
  String body = '',
  Duration ago = const Duration(hours: 2),
}) => TaskActivity(
  id: id,
  taskId: 't1',
  workspaceId: 'w1',
  authorId: author,
  authorName: name,
  type: type,
  body: body,
  createdAt: kNow.subtract(ago),
);

class FakeUser extends Fake implements User {
  FakeUser(this.uid);

  @override
  final String uid;
}

/// Records the calls and answers with [result], or waits for [gate].
class FakeActions extends TaskDetailViewModel {
  FakeActions(this.log);

  final ActionLog log;

  Future<bool> _call(String name) async {
    log.calls.add(name);
    if (log.error case final error?) throw error;
    await log.gate?.future;
    return log.result;
  }

  @override
  Future<bool> submit(TaskModel task, {String? reviewerId}) =>
      _call('submit:$reviewerId');

  @override
  Future<bool> approveTask(TaskModel task) => _call('approve');

  @override
  Future<bool> undoApprove(String taskId) => _call('undo:$taskId');

  @override
  Future<bool> rejectTask(TaskModel task, String reason) =>
      _call('reject:$reason');

  @override
  Future<bool> deleteTask(TaskModel task) => _call('delete');

  @override
  Future<bool> reassignTask({
    required TaskModel task,
    required String newAssigneeId,
  }) => _call('reassign:$newAssigneeId');

  @override
  Future<bool> setDueDate(TaskModel task, DateTime? dueAt) =>
      _call('due:$dueAt');

  @override
  Future<bool> setChecklist(TaskModel task, List<ChecklistItem> items) {
    log.checklists.add(items);
    return _call('checklist');
  }

  @override
  Future<bool> toggleChecklistItem(TaskModel task, String itemId, bool done) =>
      _call('toggle:$itemId:$done');

  @override
  Future<bool> addComment(TaskModel task, String body) =>
      _call('comment:$body');

  @override
  Future<bool> deleteComment(String activityId) =>
      _call('deleteComment:$activityId');
}

class ActionLog {
  final calls = <String>[];
  final checklists = <List<ChecklistItem>>[];
  bool result = true;
  Object? error;
  Completer<void>? gate;
}

/// What the screen needs, with [tasks] as the live task.
List<Override> detailOverrides({
  required Stream<TaskModel?> tasks,
  required WorkspaceContext context,
  required ActionLog log,
  List<TaskActivity> activity = const [],
  Stream<List<TaskActivity>>? activityStream,
}) => [
  nowProvider.overrideWithValue(kNow),
  authStateProvider.overrideWith((_) => Stream.value(FakeUser(context.uid))),
  taskProvider('t1').overrideWith((_) => tasks),
  taskActivityProvider(
    't1',
  ).overrideWith((_) => activityStream ?? Stream.value(activity)),
  workspaceContextProvider(context.workspace.id).overrideWith((_) => context),
  taskDetailViewModelProvider('t1').overrideWith(() => FakeActions(log)),
];
