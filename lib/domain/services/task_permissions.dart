import 'package:teamtasks/domain/models/permissions_model.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/domain/services/hierarchy_service.dart';

/// What one user may do with one task. Mirrors `firestore.rules`, so an action
/// offered here is one the server accepts.
class TaskPermissions {
  const TaskPermissions({
    this.canEdit = false,
    this.canDelete = false,
    this.canSubmit = false,
    this.canReview = false,
    this.canReassign = false,
    this.canComment = false,
    this.canEditChecklist = false,
  });

  /// Works out what [uid] may do with [task].
  ///
  /// [permissions] are those of the user's role in the task's workspace, and
  /// [members] that workspace's members. Someone who is not among them may do
  /// nothing, which is also the answer while members are still loading.
  factory TaskPermissions.forTask({
    required TaskModel task,
    required String uid,
    required List<WorkspaceMemberModel> members,
    required Permissions permissions,
  }) {
    if (_memberOf(members, uid) == null) return none;

    final status = task.taskStatus;
    final isAssignee = task.assigneeId == uid;
    final isWorker = task.workerId == uid;
    return TaskPermissions(
      canEdit: permissions.tasks.edit,
      canDelete: permissions.tasks.delete,
      canSubmit: status.canWorkerSubmit && isAssignee,
      canReview: status.isPendingReview && isAssignee && !isWorker,
      canReassign: status.isCompleted && permissions.tasks.add,
      canComment: true,
      canEditChecklist:
          permissions.tasks.edit ||
          (!status.isCompleted && (isAssignee || isWorker)),
    );
  }

  /// Nothing is allowed.
  static const none = TaskPermissions();

  /// Change the title, description, priority, assignee or due date.
  final bool canEdit;
  final bool canDelete;

  /// Hand in the work: the current assignee, while the task is assigned or
  /// rejected. Whether that completes the task or sends it to a reviewer is
  /// up to [submitCompletesDirectly] and [eligibleReviewers].
  final bool canSubmit;

  /// Approve or reject: the assignee of a task in review, unless they did the
  /// work themselves. No permission flag gets around this.
  final bool canReview;

  /// Reopen a completed task by giving it to someone. Changing the assignee
  /// of an open task is part of [canEdit].
  final bool canReassign;
  final bool canComment;

  /// Tick, add or remove checklist items: anyone who may edit the task, and
  /// its worker and assignee until it is completed.
  final bool canEditChecklist;

  @override
  bool operator ==(Object other) =>
      other is TaskPermissions &&
      other.canEdit == canEdit &&
      other.canDelete == canDelete &&
      other.canSubmit == canSubmit &&
      other.canReview == canReview &&
      other.canReassign == canReassign &&
      other.canComment == canComment &&
      other.canEditChecklist == canEditChecklist;

  @override
  int get hashCode => Object.hash(
    canEdit,
    canDelete,
    canSubmit,
    canReview,
    canReassign,
    canComment,
    canEditChecklist,
  );

  @override
  String toString() =>
      'TaskPermissions(edit: $canEdit, delete: $canDelete, '
      'submit: $canSubmit, review: $canReview, reassign: $canReassign, '
      'comment: $canComment, editChecklist: $canEditChecklist)';
}

/// The role that reviews the work of [workerId]: the manager of their role in
/// the workspace scheme. Null when they are not a member, have no role, or
/// their role has no manager.
String? reviewerRoleFor({
  required WorkspaceModel workspace,
  required List<WorkspaceMemberModel> members,
  required String workerId,
}) => HierarchyService.findParentRole(
  _memberOf(members, workerId)?.roleId,
  workspace.scheme ?? const {},
);

/// The members who can review the work of [workerId], in member order. The
/// first is the one a submitted task goes to by default.
///
/// Empty in two different cases: nobody reviews this worker
/// ([submitCompletesDirectly] is true), or a manager role exists but no member
/// holds it, so the work cannot be submitted until someone does.
List<WorkspaceMemberModel> eligibleReviewers({
  required WorkspaceModel workspace,
  required List<WorkspaceMemberModel> members,
  required String workerId,
}) {
  final role = reviewerRoleFor(
    workspace: workspace,
    members: members,
    workerId: workerId,
  );
  if (role == null) return const [];
  return [
    for (final member in members)
      if (member.roleId == role) member,
  ];
}

/// Whether the work of [workerId] is completed on submission, with no review:
/// only when their role has no manager role in the scheme. A manager role that
/// nobody holds still counts, so its vacancy does not skip the review.
///
/// A member without a role has no manager. A non-member gets false.
bool submitCompletesDirectly({
  required WorkspaceModel workspace,
  required List<WorkspaceMemberModel> members,
  required String workerId,
}) =>
    _memberOf(members, workerId) != null &&
    reviewerRoleFor(
          workspace: workspace,
          members: members,
          workerId: workerId,
        ) ==
        null;

/// The members [uid] may give a task to, in member order: themself, and
/// everyone whose role is anywhere below theirs in the scheme. Empty when
/// [uid] is not a member.
List<WorkspaceMemberModel> eligibleAssignees({
  required WorkspaceModel workspace,
  required List<WorkspaceMemberModel> members,
  required String uid,
}) {
  final below = HierarchyService.getDescendantRoles(
    _memberOf(members, uid)?.roleId,
    allRoleIds: workspace.roles?.keys ?? const [],
    scheme: workspace.scheme ?? const {},
  );
  return [
    for (final member in members)
      if (member.uid == uid || below.contains(member.roleId)) member,
  ];
}

WorkspaceMemberModel? _memberOf(
  List<WorkspaceMemberModel> members,
  String uid,
) => members.where((member) => member.uid == uid).firstOrNull;
