// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workspace_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WorkspaceModel _$WorkspaceModelFromJson(Map<String, dynamic> json) =>
    _WorkspaceModel(
      id: const TolerantString().fromJson(json['id']),
      name: const TolerantString().fromJson(json['name']),
      color: const TolerantString().fromJson(json['color']),
      createdAt: const TolerantDate().fromJson(json['createdAt']),
      description: const TolerantNullableString().fromJson(json['description']),
      logoUrl: const TolerantNullableString().fromJson(json['logoUrl']),
      roles: const TolerantNullableStringMap().fromJson(json['roles']),
      scheme: const TolerantNullableStringMap().fromJson(json['scheme']),
    );

Map<String, dynamic> _$WorkspaceModelToJson(
  _WorkspaceModel instance,
) => <String, dynamic>{
  'id': const TolerantString().toJson(instance.id),
  'name': const TolerantString().toJson(instance.name),
  'color': const TolerantString().toJson(instance.color),
  'createdAt': const TolerantDate().toJson(instance.createdAt),
  'description': const TolerantNullableString().toJson(instance.description),
  'logoUrl': const TolerantNullableString().toJson(instance.logoUrl),
  'roles': const TolerantNullableStringMap().toJson(instance.roles),
  'scheme': const TolerantNullableStringMap().toJson(instance.scheme),
};
