// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserModel _$UserModelFromJson(Map<String, dynamic> json) => _UserModel(
  uid: const TolerantString().fromJson(json['uid']),
  email: const TolerantString().fromJson(json['email']),
  displayName: const TolerantString().fromJson(json['displayName']),
  pfp: const TolerantNullableString().fromJson(json['pfp']),
  dob: const TolerantNullableDate().fromJson(json['dob']),
  createdAt: const TolerantNullableDate().fromJson(json['createdAt']),
);

Map<String, dynamic> _$UserModelToJson(_UserModel instance) =>
    <String, dynamic>{
      'uid': const TolerantString().toJson(instance.uid),
      'email': const TolerantString().toJson(instance.email),
      'displayName': const TolerantString().toJson(instance.displayName),
      'pfp': const TolerantNullableString().toJson(instance.pfp),
      'dob': const TolerantNullableDate().toJson(instance.dob),
      'createdAt': const TolerantNullableDate().toJson(instance.createdAt),
    };
