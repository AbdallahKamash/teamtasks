import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/data/converters/firestore_dates.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';

/// Null when `workspaceId`, `title`, `creatorId` or `status` is unusable.
TaskModel? taskFromFirestore(
  String id,
  Map<String, dynamic> data, {
  MalformedHandler? onMalformed,
}) {
  const collection = 'tasks';
  if (!hasRequiredStrings(
    data,
    const ['workspaceId', 'title', 'creatorId', 'status'],
    collection: collection,
    id: id,
    onMalformed: onMalformed,
  )) {
    return null;
  }
  // TaskStatus.fromValue reads an unknown status as "assigned", which would
  // show a task in a state it is not in.
  if (!TaskStatus.values.any((status) => status.value == data['status'])) {
    (onMalformed ?? logMalformed)(collection, id, 'unknown "status"');
    return null;
  }
  return TaskModel.fromJson({...withDates(data), 'id': id});
}

/// The whole document, for **new** tasks only. Writing it over an existing
/// task would change the stored format of `createdAt`, which the security
/// rules refuse, and overwrite other people's changes.
Map<String, dynamic> taskToFirestore(TaskModel task) => {
  ...task.toJson(),
  'createdAt': timestampOrNull(task.createdAt),
  'dueAt': timestampOrNull(task.dueAt),
  'updatedAt': timestampOrNull(task.updatedAt),
};
