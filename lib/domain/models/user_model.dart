import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:teamtasks/domain/models/json_readers.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
abstract class UserModel with _$UserModel {
  const factory UserModel({
    @TolerantString() required String uid,
    @TolerantString() required String email,
    @TolerantString() required String displayName,
    @TolerantNullableString() String? pfp,
    @TolerantNullableDate() DateTime? dob,
    @TolerantNullableDate() DateTime? createdAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);
}
