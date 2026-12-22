import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:teamtasks/domain/models/json_readers.dart';

part 'workspace_member_model.freezed.dart';
part 'workspace_member_model.g.dart';

@freezed
abstract class WorkspaceMemberModel with _$WorkspaceMemberModel {
  const factory WorkspaceMemberModel({
    @TolerantString() required String uid,
    @TolerantString() required String email,
    @TolerantString() required String displayName,
    @TolerantNullableString() String? roleId,
    @TolerantNullableString() String? pfp,
    @TolerantDate() required DateTime joinedAt,
  }) = _WorkspaceMemberModel;

  factory WorkspaceMemberModel.fromJson(Map<String, dynamic> json) =>
      _$WorkspaceMemberModelFromJson(json);
}
