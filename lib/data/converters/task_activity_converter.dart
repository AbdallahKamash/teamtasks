import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/data/converters/firestore_dates.dart';
import 'package:teamtasks/domain/models/json_readers.dart';
import 'package:teamtasks/domain/models/task_activity.dart';

/// Null when `taskId`, `workspaceId`, `authorId` or `type` is unusable. A
/// `type` this version does not know becomes [TaskActivityType.unknown].
TaskActivity? taskActivityFromFirestore(
  String id,
  Map<String, dynamic> data, {
  MalformedHandler? onMalformed,
}) {
  if (!hasRequiredStrings(
    data,
    const ['taskId', 'workspaceId', 'authorId', 'type'],
    collection: 'activity',
    id: id,
    onMalformed: onMalformed,
  )) {
    return null;
  }
  final fields = withDates(data);
  return TaskActivity(
    id: id,
    taskId: readString(fields['taskId']),
    workspaceId: readString(fields['workspaceId']),
    authorId: readString(fields['authorId']),
    authorName: readString(fields['authorName']),
    type: TaskActivityType.fromWire(readString(fields['type'])),
    body: readString(fields['body']),
    createdAt: readDate(fields['createdAt']),
  );
}

/// Throws an [ArgumentError] for [TaskActivityType.unknown], which exists only
/// for reading entries written by newer app versions.
Map<String, dynamic> taskActivityToFirestore(TaskActivity activity) {
  if (activity.type == TaskActivityType.unknown) {
    throw ArgumentError.value(activity.type, 'type', 'cannot be stored');
  }
  return {
    'id': activity.id,
    'taskId': activity.taskId,
    'workspaceId': activity.workspaceId,
    'authorId': activity.authorId,
    'authorName': activity.authorName,
    'type': activity.type.value,
    'body': activity.body,
    'createdAt': Timestamp.fromDate(activity.createdAt.toUtc()),
  };
}
