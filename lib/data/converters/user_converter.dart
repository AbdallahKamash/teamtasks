import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/data/converters/firestore_dates.dart';
import 'package:teamtasks/domain/models/user_model.dart';

/// Never null: the document id is the only thing a profile cannot do without.
/// A profile edit on an account that had no document creates one holding just
/// the edited fields, so everything else falls back to a default.
///
/// [onMalformed] is accepted so this fits [DocumentParser]; it is not called.
UserModel userFromFirestore(
  String id,
  Map<String, dynamic> data, {
  MalformedHandler? onMalformed,
}) => UserModel.fromJson({
  ...withDates(data),
  'dob': dayFromTimestampOrNull(data['dob']),
  'uid': id,
});

/// The whole document, without `uid`: the document id is the uid, and the
/// security rules accept no other field.
Map<String, dynamic> userToFirestore(UserModel user) => {
  'email': user.email,
  'displayName': user.displayName,
  'pfp': user.pfp,
  'dob': dayToTimestampOrNull(user.dob),
  'createdAt': timestampOrNull(user.createdAt),
};
