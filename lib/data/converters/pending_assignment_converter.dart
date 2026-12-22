import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/data/converters/firestore_dates.dart';
import 'package:teamtasks/domain/models/pending_assignment_model.dart';

/// Null when `workspaceId`, `email` or `roleId` is unusable: without them the
/// invitation cannot be accepted.
PendingAssignmentModel? pendingAssignmentFromFirestore(
  String id,
  Map<String, dynamic> data, {
  MalformedHandler? onMalformed,
}) {
  if (!hasRequiredStrings(
    data,
    const ['workspaceId', 'email', 'roleId'],
    collection: 'pending_assignments',
    id: id,
    onMalformed: onMalformed,
  )) {
    return null;
  }
  return PendingAssignmentModel.fromJson({...withDates(data), 'id': id});
}

/// The whole document. Invitations are created once and never updated.
Map<String, dynamic> pendingAssignmentToFirestore(
  PendingAssignmentModel invitation,
) => {
  ...invitation.toJson(),
  'createdAt': timestampOrNull(invitation.createdAt),
};
