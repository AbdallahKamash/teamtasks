import 'dart:async';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';
import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/data/converters/firestore_dates.dart';
import 'package:teamtasks/data/converters/task_converter.dart';
import 'package:teamtasks/data/repositories/activity_repository.dart';
import 'package:teamtasks/data/repositories/notification_repository.dart';
import 'package:teamtasks/data/services/firestore_reads.dart';
import 'package:teamtasks/data/services/firestore_timeouts.dart';
import 'package:teamtasks/data/services/firestore_write.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/task_activity.dart';
import 'package:teamtasks/domain/models/task_draft.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/l10n/app_localizations.dart';

/// A checklist that cannot be stored; [problem] says why.
class InvalidChecklistException implements Exception {
  const InvalidChecklistException(this.problem);

  final ChecklistProblem problem;

  @override
  String toString() => 'InvalidChecklistException(${problem.name})';
}

/// The worker's role has a manager role, but no member holds it. The work can
/// be neither completed directly nor sent to anyone until somebody does.
class NoReviewerAvailable implements Exception {
  const NoReviewerAvailable();

  @override
  String toString() => 'NoReviewerAvailable';
}

/// An approval that was just made: what is needed to recognise it again.
@immutable
class TaskApproval {
  const TaskApproval({required this.taskId, required this.completedAt});

  final String taskId;

  /// The stored `meta.completedAt`, which no other approval shares.
  final String completedAt;
}

/// Part of the completed tasks, newest first.
@immutable
class DoneTasksPage {
  const DoneTasksPage({
    required this.tasks,
    required this.hasMore,
    DocumentSnapshot<Map<String, dynamic>>? cursor,
  }) : _cursor = cursor;

  final List<TaskModel> tasks;

  /// Whether older tasks may follow this page.
  final bool hasMore;
  final DocumentSnapshot<Map<String, dynamic>>? _cursor;

  /// The cursor's document may be one that [tasks] leaves out as malformed.
  (String?, Object?) get _cursorPosition =>
      (_cursor?.id, _cursor?.data()?['createdAt']);

  @override
  bool operator ==(Object other) =>
      other is DoneTasksPage &&
      listEquals(other.tasks, tasks) &&
      other.hasMore == hasMore &&
      other._cursorPosition == _cursorPosition;

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(tasks), hasMore, _cursorPosition);
}

/// Handles task CRUD, real-time queries, and review lifecycle transitions.
///
/// The fields each method writes are exactly those `firestore.rules` accepts
/// for that change; adding one makes the server refuse the whole write.
class TaskRepository {
  TaskRepository(
    this._firestore,
    this._notifications, {
    this.onSnapshotMetadata,
  });

  final FirebaseFirestore _firestore;
  final NotificationRepository _notifications;
  final void Function({
    required bool isFromCache,
    required bool hasPendingWrites,
  })?
  onSnapshotMetadata;

  /// The most open tasks one list loads.
  static const int openTasksLimit = 200;
  static const int donePageSize = 30;

  static final List<String> _openStatuses = [
    for (final status in TaskStatus.values)
      if (!status.isCompleted) status.value,
  ];

  CollectionReference<Map<String, dynamic>> get _tasks =>
      _firestore.collection('tasks');

  // ----------------------------------------------------------------- reading

  /// Reads a task. While a write is on its way, Firestore reports its server
  /// timestamp as null; that is "now" for all we know, not "never".
  static TaskModel? _parse(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) return null;
    final isPending =
        doc.metadata.hasPendingWrites &&
        data.containsKey('updatedAt') &&
        data['updatedAt'] == null;
    return taskFromFirestore(doc.id, {
      ...data,
      if (isPending) 'updatedAt': DateTime.now(),
    });
  }

  static List<TaskModel> _parseAll(
    Iterable<DocumentSnapshot<Map<String, dynamic>>> docs,
  ) => [for (final doc in docs) ?_parse(doc)];

  /// Open tasks [userId] is assigned to or works on, including their own work
  /// while somebody else reviews it. In no particular order: ordering by
  /// `dueAt` on the server would drop the tasks without one.
  Stream<List<TaskModel>> watchMyOpenTasks(String workspaceId, String userId) {
    return _tasks
        .where(
          Filter.and(
            Filter('workspaceId', isEqualTo: workspaceId),
            Filter('status', whereIn: _openStatuses),
            Filter.or(
              Filter('assigneeId', isEqualTo: userId),
              Filter('workerId', isEqualTo: userId),
            ),
          ),
        )
        .limit(openTasksLimit)
        // Metadata changes feed the connection banner. Without them it would
        // never hear that a list first shown from the cache is up to date.
        .snapshots(includeMetadataChanges: onSnapshotMetadata != null)
        .map((snap) {
          onSnapshotMetadata?.call(
            isFromCache: snap.metadata.isFromCache,
            hasPendingWrites: snap.metadata.hasPendingWrites,
          );
          return _parseAll(snap.docs);
        })
        .distinctByValue();
  }

  /// Open tasks [userId] created, whoever is working on them. Unordered, like
  /// [watchMyOpenTasks].
  Stream<List<TaskModel>> watchCreatedOpenTasks(
    String workspaceId,
    String userId,
  ) => _tasks
      .where('workspaceId', isEqualTo: workspaceId)
      .where('creatorId', isEqualTo: userId)
      .where('status', whereIn: _openStatuses)
      .limit(openTasksLimit)
      .snapshots()
      .map((snap) => _parseAll(snap.docs))
      .distinctByValue();

  /// Completed tasks [userId] worked on, reviewed or created, newest first.
  /// One OR query, so no task appears twice and pages have no gaps. Each
  /// branch is served by its own index (worker, assignee, creator).
  Query<Map<String, dynamic>> _doneTasks(String workspaceId, String userId) =>
      _tasks
          .where(
            Filter.and(
              Filter('workspaceId', isEqualTo: workspaceId),
              Filter('status', isEqualTo: TaskStatus.completed.value),
              Filter.or(
                Filter('workerId', isEqualTo: userId),
                Filter('assigneeId', isEqualTo: userId),
                Filter('creatorId', isEqualTo: userId),
              ),
            ),
          )
          .orderBy('createdAt', descending: true);

  static DoneTasksPage _page(
    QuerySnapshot<Map<String, dynamic>> snap,
    int limit,
  ) => DoneTasksPage(
    tasks: _parseAll(snap.docs),
    hasMore: snap.docs.length >= limit,
    cursor: snap.docs.lastOrNull,
  );

  /// The newest page of completed tasks, live.
  Stream<DoneTasksPage> watchDoneTasks(
    String workspaceId,
    String userId, {
    int limit = donePageSize,
  }) => _doneTasks(workspaceId, userId)
      .limit(limit)
      .snapshots()
      .map((snap) => _page(snap, limit))
      .distinctByValue();

  /// The page of completed tasks that follows [after].
  Future<DoneTasksPage> fetchDoneTasksAfter(
    DoneTasksPage after,
    String workspaceId,
    String userId, {
    int limit = donePageSize,
  }) async {
    final cursor = after._cursor;
    if (cursor == null) return const DoneTasksPage(tasks: [], hasMore: false);
    final snap = await _doneTasks(
      workspaceId,
      userId,
    ).startAfterDocument(cursor).limit(limit).get().withReadTimeout();
    return _page(snap, limit);
  }

  /// The task, live. Null when it does not exist, was deleted, or is not
  /// visible to the user: the rules answer all of these with a refusal once
  /// there is no document to check membership against.
  Stream<TaskModel?> watchTask(String taskId) => _tasks
      .doc(taskId)
      .snapshots()
      .map(_parse)
      .onErrorResume(
        (error, stackTrace) =>
            error is FirebaseException && error.code == 'permission-denied'
            ? Stream.value(null)
            : Stream.error(error, stackTrace),
      )
      .distinctByValue();

  // ----------------------------------------------------------------- writing

  AppLocalizations _l10n(AppLocalizations? l10n) =>
      l10n ?? lookupAppLocalizations(const Locale('ar'));

  static String _isoUtc(DateTime date) => date.toUtc().toIso8601String();

  /// Applies [update] to [taskId] together with its history entry: both land
  /// or neither does.
  Future<void> _change(
    String taskId,
    Map<String, dynamic> update, {
    required String operation,
    TaskActor? actor,
    List<TaskActivityType> activity = const [],
    String activityBody = '',
  }) async {
    final batch = _firestore.batch()
      ..update(_tasks.doc(taskId), {
        ...update,
        // The server's clock: the rules measure the undo window from it.
        'updatedAt': FieldValue.serverTimestamp(),
      });
    if (actor != null) {
      for (final type in activity) {
        ActivityRepository.record(
          _firestore,
          batch,
          taskId: taskId,
          actor: actor,
          type: type,
          body: activityBody,
        );
      }
    }
    await awaitLocalCommit(batch.commit(), operation: operation);
  }

  Future<String> createTask(
    TaskDraft draft, {
    required TaskActor actor,
    AppLocalizations? l10n,
  }) async {
    checkActorWorkspace(actor, draft.workspaceId);
    final docRef = _tasks.doc();
    final batch = _firestore.batch()
      ..set(docRef, {
        ...taskDraftToFirestore(draft),
        'id': docRef.id,
        // A string, not a timestamp: app versions already installed parse it
        // as one, and mixing both types would break the order of lists.
        'createdAt': _isoUtc(DateTime.now()),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    ActivityRepository.record(
      _firestore,
      batch,
      taskId: docRef.id,
      actor: actor,
      type: TaskActivityType.created,
    );
    await awaitLocalCommit(batch.commit(), operation: 'task.create');

    final t = _l10n(l10n);
    final title = draft.title.trim();
    unawaited(
      _notifications.notifyAboutTask(
        actor: actor,
        recipients: [draft.assigneeId],
        title: t.notifTaskAssignedTitle,
        body: t.notifTaskAssignedBody(title),
        type: NotificationType.taskAssigned,
        taskId: docRef.id,
        params: {'taskTitle': title},
      ),
    );
    return docRef.id;
  }

  /// Saves an edit ([TaskDraft.edit]): only the fields the user changed, and
  /// nothing at all when there are none.
  Future<void> editTask(
    String taskId,
    TaskDraft draft, {
    required TaskActor actor,
  }) async {
    checkActorWorkspace(actor, draft.workspaceId);
    final fields = taskDraftToFirestore(draft);
    if (fields.isEmpty) return;
    final reassigned = fields.containsKey('assigneeId');
    final assigneeId = draft.assigneeId;
    if (reassigned &&
        assigneeId != null &&
        draft.original?.taskStatus == TaskStatus.rejected) {
      // The draft moves the worker only while a task is `assigned`. A returned
      // task given to somebody else is their work from now on, too.
      fields['workerId'] = assigneeId;
    }
    final edited = fields.keys.any(
      (key) => key != 'assigneeId' && key != 'workerId',
    );
    await _change(
      taskId,
      fields,
      operation: 'task.edit',
      actor: actor,
      activity: [
        if (reassigned) TaskActivityType.reassigned,
        if (edited) TaskActivityType.edited,
      ],
    );
  }

  /// Sets or, with null, removes the due date. With an [actor] the change is
  /// recorded in the task's history.
  Future<void> setDueDate(String taskId, DateTime? dueAt, {TaskActor? actor}) =>
      _change(
        taskId,
        {'dueAt': timestampOrNull(dueAt)},
        operation: 'task.setDueDate',
        actor: actor,
        activity: const [TaskActivityType.edited],
      );

  /// Replaces the checklist. Throws an [InvalidChecklistException] when it
  /// breaks a limit.
  Future<void> setChecklist(String taskId, List<ChecklistItem> items) async {
    final problem = validateChecklist(items);
    if (problem != null) throw InvalidChecklistException(problem);
    await _change(taskId, {
      'checklist': [for (final item in items) item.toJson()],
    }, operation: 'task.setChecklist');
  }

  /// Ticks or unticks one item, leaving the others as they are on the server.
  /// Does nothing when the item was removed meanwhile.
  ///
  /// A transaction, so two people ticking at once both succeed. It needs a
  /// connection and throws a `NeedsConnectionException` without one.
  Future<void> toggleChecklistItem(String taskId, String itemId, bool done) =>
      requireServer(
        () => _firestore.runTransaction((transaction) async {
          final ref = _tasks.doc(taskId);
          final data = (await transaction.get(ref)).data();
          final items = ChecklistItem.listFromJson(data?['checklist']);
          if (!items.any((i) => i.id == itemId && i.done != done)) return;
          transaction.update(ref, {
            'checklist': [
              for (final item in items)
                (item.id == itemId ? item.copyWith(done: done) : item).toJson(),
            ],
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }),
        operation: 'task.toggleChecklistItem',
      );

  // ------------------------------------------------------- review transitions

  // Status updates write individual `meta.<field>` paths, never the whole
  // `meta` map: replacing the map from a possibly stale TaskModel would wipe
  // fields someone else wrote meanwhile.

  /// Fields changed when the worker submits a task to [reviewerId]. The rules
  /// require `workerId` to be the caller, which it already is unless the task
  /// was handed to them after a rejection.
  static Map<String, dynamic> submitUpdate({
    required String workerId,
    required String reviewerId,
    required String reviewerRoleId,
    required DateTime now,
  }) => {
    'status': TaskStatus.submittedForReview.value,
    'assigneeId': reviewerId,
    'workerId': workerId,
    'meta.lastSubmittedAt': _isoUtc(now),
    'meta.reviewerRoleId': reviewerRoleId,
    'meta.rejectionReason': FieldValue.delete(),
  };

  /// Fields changed when the worker completes a task nobody reviews.
  static Map<String, dynamic> completeUpdate({required DateTime now}) => {
    'status': TaskStatus.completed.value,
    'meta.completedAt': _isoUtc(now),
    'meta.rejectionReason': FieldValue.delete(),
  };

  /// Fields changed when [approverId] approves a task.
  static Map<String, dynamic> approveUpdate({
    required String approverId,
    required DateTime now,
  }) => {...completeUpdate(now: now), 'meta.approvedBy': approverId};

  /// Fields changed when an approval is taken back.
  static Map<String, dynamic> undoApprovalUpdate() => {
    'status': TaskStatus.submittedForReview.value,
    'meta.approvedBy': FieldValue.delete(),
    'meta.completedAt': FieldValue.delete(),
  };

  /// Fields changed when a task is rejected and returned to [returnTo], or to
  /// nobody when it is null.
  static Map<String, dynamic> rejectUpdate({
    required String? returnTo,
    required String reason,
    required DateTime now,
  }) => {
    'status': TaskStatus.rejected.value,
    'assigneeId': returnTo,
    'meta.rejectedAt': _isoUtc(now),
    'meta.rejectionReason': reason.trim(),
  };

  /// Fields changed when a task is given to [assigneeId] to start over.
  static Map<String, dynamic> reassignUpdate({
    required String assigneeId,
    required DateTime now,
  }) => {
    'status': TaskStatus.assigned.value,
    'assigneeId': assigneeId,
    'workerId': assigneeId,
    'meta.reassignedAt': _isoUtc(now),
    'meta.rejectionReason': FieldValue.delete(),
    'meta.approvedBy': FieldValue.delete(),
  };

  /// [actor] hands in their work to [reviewerId].
  Future<void> submitTaskForReview({
    required TaskModel task,
    required String reviewerId,
    required TaskActor actor,
    String reviewerRoleId = '',
    AppLocalizations? l10n,
  }) async {
    checkActorWorkspace(actor, task.workspaceId);
    await _change(
      task.id,
      submitUpdate(
        workerId: actor.uid,
        reviewerId: reviewerId,
        reviewerRoleId: reviewerRoleId,
        now: DateTime.now(),
      ),
      operation: 'task.submit',
      actor: actor,
      activity: const [TaskActivityType.submitted],
    );
    final t = _l10n(l10n);
    unawaited(
      _notifications.notifyAboutTask(
        actor: actor,
        recipients: [reviewerId],
        title: t.notifTaskSubmittedTitle,
        body: t.notifTaskSubmittedBody(task.title),
        type: NotificationType.taskSubmitted,
        taskId: task.id,
        params: {'taskTitle': task.title},
      ),
    );
  }

  /// [actor] finishes their own work, which nobody reviews. The history shows
  /// it as an approval written by the worker themself.
  Future<void> completeTask({
    required TaskModel task,
    required TaskActor actor,
    AppLocalizations? l10n,
  }) async {
    checkActorWorkspace(actor, task.workspaceId);
    await _change(
      task.id,
      completeUpdate(now: DateTime.now()),
      operation: 'task.complete',
      actor: actor,
      activity: const [TaskActivityType.approved],
    );
    _notifyCompleted(task, actor, l10n);
  }

  /// [actor] approves somebody's work. Keep the result to undo it.
  Future<TaskApproval> approveTask({
    required TaskModel task,
    required TaskActor actor,
    AppLocalizations? l10n,
  }) async {
    checkActorWorkspace(actor, task.workspaceId);
    final now = DateTime.now();
    await _change(
      task.id,
      approveUpdate(approverId: actor.uid, now: now),
      operation: 'task.approve',
      actor: actor,
      activity: const [TaskActivityType.approved],
    );
    _notifyCompleted(task, actor, l10n);
    return TaskApproval(taskId: task.id, completedAt: _isoUtc(now));
  }

  void _notifyCompleted(
    TaskModel task,
    TaskActor actor,
    AppLocalizations? l10n,
  ) {
    final t = _l10n(l10n);
    unawaited(
      _notifications.notifyAboutTask(
        actor: actor,
        recipients: [task.workerId, task.creatorId],
        title: t.notifTaskApprovedTitle,
        body: t.notifTaskApprovedBody(task.title),
        type: NotificationType.taskApproved,
        taskId: task.id,
        params: {'taskTitle': task.title},
      ),
    );
  }

  /// Takes [approval] back, returning the task to the approver's review
  /// queue. Returns false, changing nothing, when the task has moved on since.
  /// The rules allow it to the approver only, for ten minutes.
  Future<bool> undoApproval(TaskApproval approval) async {
    // From the cache when possible: it knows an approval that is still on its
    // way to the server. The rules have the last word on a stale copy.
    final doc = await getDocCacheThenServer(_tasks.doc(approval.taskId));
    final data = doc.data();
    final meta = data?['meta'];
    if (data?['status'] != TaskStatus.completed.value ||
        meta is! Map ||
        meta['completedAt'] != approval.completedAt) {
      return false;
    }
    await _change(
      approval.taskId,
      undoApprovalUpdate(),
      operation: 'task.undoApproval',
    );
    return true;
  }

  /// [actor] rejects the work and returns it to its worker, or to nobody when
  /// the worker has left. The creator is told in that case, so that somebody
  /// can reassign the task.
  Future<void> rejectTask({
    required TaskModel task,
    required String reason,
    required TaskActor actor,
    AppLocalizations? l10n,
  }) async {
    checkActorWorkspace(actor, task.workspaceId);
    final workerId = task.workerId;
    final returnTo = actor.memberIds.contains(workerId) ? workerId : null;
    // The rules' limit for the reason stored on the task.
    final trimmedReason = shorten(reason.trim(), 5000);
    await _change(
      task.id,
      rejectUpdate(
        returnTo: returnTo,
        reason: trimmedReason,
        now: DateTime.now(),
      ),
      operation: 'task.reject',
      actor: actor,
      activity: const [TaskActivityType.rejected],
      activityBody: trimmedReason,
    );
    final t = _l10n(l10n);
    // The task keeps the whole reason; the notification copy is capped so it
    // stays within the rules' notification size limits.
    final noteReason = shorten(trimmedReason, 500);
    unawaited(
      _notifications.notifyAboutTask(
        actor: actor,
        recipients: [returnTo ?? task.creatorId],
        title: t.notifTaskRejectedTitle,
        body: noteReason.isEmpty
            ? t.notifTaskRejectedBody(task.title)
            : t.notifTaskRejectedBodyWithReason(task.title, noteReason),
        type: NotificationType.taskRejected,
        taskId: task.id,
        params: {
          'taskTitle': task.title,
          if (noteReason.isNotEmpty) 'reason': noteReason,
        },
      ),
    );
  }

  /// Gives the task to [newAssigneeId] as new work, reopening it if needed.
  Future<void> reassignTask({
    required TaskModel task,
    required String newAssigneeId,
    required TaskActor actor,
  }) async {
    checkActorWorkspace(actor, task.workspaceId);
    await _change(
      task.id,
      reassignUpdate(assigneeId: newAssigneeId, now: DateTime.now()),
      operation: 'task.reassign',
      actor: actor,
      activity: const [TaskActivityType.reassigned],
    );
  }

  Future<void> deleteTask(String taskId) async {
    await awaitLocalCommit(
      _tasks.doc(taskId).delete(),
      operation: 'task.delete',
    );
  }
}
