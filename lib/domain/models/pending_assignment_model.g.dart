// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pending_assignment_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PendingAssignmentModel _$PendingAssignmentModelFromJson(
  Map<String, dynamic> json,
) => _PendingAssignmentModel(
  id: const TolerantString().fromJson(json['id']),
  workspaceId: const TolerantString().fromJson(json['workspaceId']),
  inviterName: const TolerantString().fromJson(json['inviterName']),
  inviterId: const TolerantString().fromJson(json['inviterId']),
  roleId: const TolerantString().fromJson(json['roleId']),
  email: const TolerantString().fromJson(json['email']),
  createdAt: const TolerantDate().fromJson(json['createdAt']),
  inviteeId: const TolerantNullableString().fromJson(json['inviteeId']),
);

Map<String, dynamic> _$PendingAssignmentModelToJson(
  _PendingAssignmentModel instance,
) => <String, dynamic>{
  'id': const TolerantString().toJson(instance.id),
  'workspaceId': const TolerantString().toJson(instance.workspaceId),
  'inviterName': const TolerantString().toJson(instance.inviterName),
  'inviterId': const TolerantString().toJson(instance.inviterId),
  'roleId': const TolerantString().toJson(instance.roleId),
  'email': const TolerantString().toJson(instance.email),
  'createdAt': const TolerantDate().toJson(instance.createdAt),
  'inviteeId': const TolerantNullableString().toJson(instance.inviteeId),
};
