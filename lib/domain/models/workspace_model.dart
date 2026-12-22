import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:teamtasks/domain/models/json_readers.dart';

part 'workspace_model.freezed.dart';
part 'workspace_model.g.dart';

@freezed
abstract class WorkspaceModel with _$WorkspaceModel {
  const factory WorkspaceModel({
    @TolerantString() required String id,
    @TolerantString() required String name,
    @TolerantString() required String color,
    @TolerantDate() required DateTime createdAt,
    @TolerantNullableString() String? description,
    @TolerantNullableString() String? logoUrl,
    @TolerantNullableStringMap() Map<String, String>? roles,
    @TolerantNullableStringMap() Map<String, String>? scheme,
  }) = _WorkspaceModel;

  factory WorkspaceModel.fromJson(Map<String, dynamic> json) =>
      _$WorkspaceModelFromJson(json);
}
