import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:teamtasks/data/converters/firestore_dates.dart';
import 'package:teamtasks/data/converters/user_converter.dart';
import 'package:teamtasks/domain/models/notification_model.dart';
import 'package:teamtasks/domain/models/pending_assignment_model.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/user_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';

/// Turns Firestore documents into models. The document id is the source of
/// truth for the model's id (`id`, or `uid` for people), overriding any
/// stored copy of it.
///
/// These always return a model, filling whatever is missing or unreadable
/// with defaults.
extension FirestoreMappers on DocumentSnapshot<Map<String, dynamic>> {
  Map<String, dynamic> _json(String idKey) => {
    ...withDates(data() ?? const {}),
    idKey: id,
  };

  TaskModel toTask() => TaskModel.fromJson(_json('id'));

  WorkspaceModel toWorkspace() => WorkspaceModel.fromJson(_json('id'));

  AppNotificationModel toNotification() =>
      AppNotificationModel.fromJson(_json('id'));

  PendingAssignmentModel toInvite() =>
      PendingAssignmentModel.fromJson(_json('id'));

  WorkspaceMemberModel toMember() =>
      WorkspaceMemberModel.fromJson(_json('uid'));

  UserModel toUser() => userFromFirestore(id, data() ?? const {});
}
