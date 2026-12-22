import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/data/converters/task_activity_converter.dart';
import 'package:teamtasks/data/services/firestore_write.dart';
import 'package:teamtasks/domain/models/task_activity.dart';
import 'package:teamtasks/domain/models/task_model.dart';

/// The person performing a task action, in the workspace the task belongs to.
///
/// Get one from `WorkspaceContext.actor`, so members and permissions always
/// come from the task's own workspace and never from the selected one.
class TaskActor {
  const TaskActor({
    required this.uid,
    required this.name,
    required this.workspaceId,
    required this.memberIds,
  });

  final String uid;
  final String name;
  final String workspaceId;

  /// Everyone currently in the workspace. People who left are not notified
  /// and get no tasks back.
  final Set<String> memberIds;
}

/// Thrown when an action on a task is attempted with an actor from another
/// workspace.
void checkActorWorkspace(TaskActor actor, String workspaceId) {
  if (actor.workspaceId == workspaceId) return;
  throw ArgumentError.value(
    actor.workspaceId,
    'actor.workspaceId',
    'must be the workspace of the task ($workspaceId)',
  );
}

enum CommentProblem { empty, tooLong }

/// A comment that cannot be stored.
class InvalidCommentException implements Exception {
  const InvalidCommentException(this.problem);

  final CommentProblem problem;

  @override
  String toString() => 'InvalidCommentException(${problem.name})';
}

/// Comments and status history, stored in `tasks/{taskId}/activity`.
class ActivityRepository {
  ActivityRepository(this._firestore);

  final FirebaseFirestore _firestore;

  static const int defaultLimit = 200;

  /// The security rules refuse a longer author name.
  static const int _maxAuthorNameLength = 80;

  static CollectionReference<Map<String, dynamic>> _entriesOf(
    FirebaseFirestore firestore,
    String taskId,
  ) => firestore.collection('tasks').doc(taskId).collection('activity');

  /// The latest [limit] entries of a task, oldest first.
  Stream<List<TaskActivity>> watch(String taskId, {int limit = defaultLimit}) =>
      _entriesOf(_firestore, taskId)
          .orderBy('createdAt')
          // From the end, so a long history hides its oldest entries and not
          // the comment somebody just wrote.
          .limitToLast(limit)
          .snapshots()
          .map((snap) => mapDocs(snap.docs, taskActivityFromFirestore))
          .distinctByValue();

  /// Adds [body] as a comment. Throws an [InvalidCommentException] when it is
  /// blank or longer than [TaskActivity.maxBodyLength].
  Future<void> addComment(
    TaskModel task,
    String body, {
    required TaskActor actor,
  }) async {
    checkActorWorkspace(actor, task.workspaceId);
    final text = body.trim();
    if (text.isEmpty) throw const InvalidCommentException(CommentProblem.empty);
    if (text.length > TaskActivity.maxBodyLength) {
      throw const InvalidCommentException(CommentProblem.tooLong);
    }
    final batch = _firestore.batch();
    record(
      _firestore,
      batch,
      taskId: task.id,
      actor: actor,
      type: TaskActivityType.comment,
      body: text,
    );
    await awaitLocalCommit(batch.commit(), operation: 'comment.add');
  }

  /// Deletes a comment. The rules allow it to the comment's author only.
  Future<void> deleteComment(String taskId, String activityId) async {
    await awaitLocalCommit(
      _entriesOf(_firestore, taskId).doc(activityId).delete(),
      operation: 'comment.delete',
    );
  }

  /// Adds an entry to [batch], so it lands together with the change it
  /// describes. An overlong [body] is shortened to what the rules accept.
  static void record(
    FirebaseFirestore firestore,
    WriteBatch batch, {
    required String taskId,
    required TaskActor actor,
    required TaskActivityType type,
    String body = '',
  }) {
    final ref = _entriesOf(firestore, taskId).doc();
    batch.set(
      ref,
      taskActivityToFirestore(
        TaskActivity(
          id: ref.id,
          taskId: taskId,
          workspaceId: actor.workspaceId,
          authorId: actor.uid,
          authorName: shorten(actor.name, _maxAuthorNameLength),
          type: type,
          body: shorten(body, TaskActivity.maxBodyLength),
          createdAt: DateTime.now(),
        ),
      ),
    );
  }
}

/// [text] cut to at most [maxLength] characters, ending in an ellipsis when
/// something was cut. Never splits a surrogate pair such as an emoji.
String shorten(String text, int maxLength) {
  if (text.length <= maxLength) return text;
  var end = maxLength - 1;
  final last = text.codeUnitAt(end - 1);
  if (last >= 0xD800 && last <= 0xDBFF) end--;
  return '${text.substring(0, end)}…';
}
