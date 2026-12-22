import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:teamtasks/domain/models/json_readers.dart';

part 'pending_assignment_model.freezed.dart';
part 'pending_assignment_model.g.dart';

@freezed
abstract class PendingAssignmentModel with _$PendingAssignmentModel {
  const factory PendingAssignmentModel({
    @TolerantString() required String id,
    @TolerantString() required String workspaceId,
    @TolerantString() required String inviterName,
    @TolerantString() required String inviterId,
    @TolerantString() required String roleId,
    @TolerantString() required String email,
    @TolerantDate() required DateTime createdAt,
    @TolerantNullableString() String? inviteeId,
  }) = _PendingAssignmentModel;

  factory PendingAssignmentModel.fromJson(Map<String, dynamic> json) =>
      _$PendingAssignmentModelFromJson(json);
}
