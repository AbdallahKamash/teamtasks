// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workspace_member_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkspaceMemberModel _$WorkspaceMemberModelFromJson(
  Map<String, dynamic> json,
) => _WorkspaceMemberModel(
  uid: const TolerantString().fromJson(json['uid']),
  email: const TolerantString().fromJson(json['email']),
  displayName: const TolerantString().fromJson(json['displayName']),
  roleId: const TolerantNullableString().fromJson(json['roleId']),
  pfp: const TolerantNullableString().fromJson(json['pfp']),
  joinedAt: const TolerantDate().fromJson(json['joinedAt']),
);

Map<String, dynamic> _$WorkspaceMemberModelToJson(
  _WorkspaceMemberModel instance,
) => <String, dynamic>{
  'uid': const TolerantString().toJson(instance.uid),
  'email': const TolerantString().toJson(instance.email),
  'displayName': const TolerantString().toJson(instance.displayName),
  'roleId': const TolerantNullableString().toJson(instance.roleId),
  'pfp': const TolerantNullableString().toJson(instance.pfp),
  'joinedAt': const TolerantDate().toJson(instance.joinedAt),
};
