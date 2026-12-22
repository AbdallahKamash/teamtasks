import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/data/converters/firestore_dates.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';

/// Never null: skipping a member would take away their role, and with it
/// their permissions, over a missing name. Unusable fields fall back to
/// defaults instead.
///
/// [onMalformed] is accepted so this fits [DocumentParser]; it is not called.
WorkspaceMemberModel workspaceMemberFromFirestore(
  String id,
  Map<String, dynamic> data, {
  MalformedHandler? onMalformed,
}) => WorkspaceMemberModel.fromJson({...withDates(data), 'uid': id});

/// The whole document, for **new** members only.
Map<String, dynamic> workspaceMemberToFirestore(WorkspaceMemberModel member) =>
    {...member.toJson(), 'joinedAt': timestampOrNull(member.joinedAt)};
