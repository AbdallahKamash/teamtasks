import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:teamtasks/models/notification_model.dart';
import 'package:teamtasks/models/pending_assignment_model.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/models/user_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/models/workspace_model.dart';

/// Turns Firestore documents into models. The document id is the source of
/// truth for the model's id (`id`, or `uid` for people), overriding any
/// stored copy of it.
extension FirestoreMappers on DocumentSnapshot<Map<String, dynamic>> {
  Map<String, dynamic> _json(String idKey) => {...?data(), idKey: id};

  TaskModel toTask() => TaskModel.fromJson(_json('id'));

  WorkspaceModel toWorkspace() => WorkspaceModel.fromJson(_json('id'));

  AppNotificationModel toNotification() =>
      AppNotificationModel.fromJson(_json('id'));

  PendingAssignmentModel toInvite() =>
      PendingAssignmentModel.fromJson(_json('id'));

  WorkspaceMemberModel toMember() =>
      WorkspaceMemberModel.fromJson(_json('uid'));

  UserModel toUser() => UserModel.fromJson(_json('uid'));
}
