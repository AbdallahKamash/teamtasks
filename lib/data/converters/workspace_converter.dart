import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/data/converters/firestore_dates.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';

/// Null when `name` is unusable.
WorkspaceModel? workspaceFromFirestore(
  String id,
  Map<String, dynamic> data, {
  MalformedHandler? onMalformed,
}) {
  if (!hasRequiredStrings(
    data,
    const ['name'],
    collection: 'workspaces',
    id: id,
    onMalformed: onMalformed,
  )) {
    return null;
  }
  return WorkspaceModel.fromJson({...withDates(data), 'id': id});
}

/// The whole document, for **new** workspaces only. `rolePermissions` is not
/// part of the model and is added by the repository.
Map<String, dynamic> workspaceToFirestore(WorkspaceModel workspace) => {
  ...workspace.toJson(),
  'createdAt': timestampOrNull(workspace.createdAt),
};
