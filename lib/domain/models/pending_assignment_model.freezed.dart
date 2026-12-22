// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pending_assignment_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PendingAssignmentModel {

@TolerantString() String get id;@TolerantString() String get workspaceId;@TolerantString() String get inviterName;@TolerantString() String get inviterId;@TolerantString() String get roleId;@TolerantString() String get email;@TolerantDate() DateTime get createdAt;@TolerantNullableString() String? get inviteeId;
/// Create a copy of PendingAssignmentModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingAssignmentModelCopyWith<PendingAssignmentModel> get copyWith => _$PendingAssignmentModelCopyWithImpl<PendingAssignmentModel>(this as PendingAssignmentModel, _$identity);

  /// Serializes this PendingAssignmentModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PendingAssignmentModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingAssignmentModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.workspaceId, _this.workspaceId) || other.workspaceId == _this.workspaceId)&&(identical(other.inviterName, _this.inviterName) || other.inviterName == _this.inviterName)&&(identical(other.inviterId, _this.inviterId) || other.inviterId == _this.inviterId)&&(identical(other.roleId, _this.roleId) || other.roleId == _this.roleId)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.inviteeId, _this.inviteeId) || other.inviteeId == _this.inviteeId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PendingAssignmentModel;
  return Object.hash(runtimeType,_this.id,_this.workspaceId,_this.inviterName,_this.inviterId,_this.roleId,_this.email,_this.createdAt,_this.inviteeId);
}

@override
String toString() {
  final _this = this as PendingAssignmentModel;
  return 'PendingAssignmentModel(id: ${_this.id}, workspaceId: ${_this.workspaceId}, inviterName: ${_this.inviterName}, inviterId: ${_this.inviterId}, roleId: ${_this.roleId}, email: ${_this.email}, createdAt: ${_this.createdAt}, inviteeId: ${_this.inviteeId})';
}


}

/// @nodoc
abstract mixin class $PendingAssignmentModelCopyWith<$Res>  {
  factory $PendingAssignmentModelCopyWith(PendingAssignmentModel value, $Res Function(PendingAssignmentModel) _then) = _$PendingAssignmentModelCopyWithImpl;
@useResult
$Res call({
@TolerantString() String id,@TolerantString() String workspaceId,@TolerantString() String inviterName,@TolerantString() String inviterId,@TolerantString() String roleId,@TolerantString() String email,@TolerantDate() DateTime createdAt,@TolerantNullableString() String? inviteeId
});




}
/// @nodoc
class _$PendingAssignmentModelCopyWithImpl<$Res>
    implements $PendingAssignmentModelCopyWith<$Res> {
  _$PendingAssignmentModelCopyWithImpl(this._self, this._then);

  final PendingAssignmentModel _self;
  final $Res Function(PendingAssignmentModel) _then;

/// Create a copy of PendingAssignmentModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? workspaceId = null,Object? inviterName = null,Object? inviterId = null,Object? roleId = null,Object? email = null,Object? createdAt = null,Object? inviteeId = freezed,}) {
  return _then(PendingAssignmentModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,workspaceId: null == workspaceId ? _self.workspaceId : workspaceId // ignore: cast_nullable_to_non_nullable
as String,inviterName: null == inviterName ? _self.inviterName : inviterName // ignore: cast_nullable_to_non_nullable
as String,inviterId: null == inviterId ? _self.inviterId : inviterId // ignore: cast_nullable_to_non_nullable
as String,roleId: null == roleId ? _self.roleId : roleId // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,inviteeId: freezed == inviteeId ? _self.inviteeId : inviteeId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PendingAssignmentModel].
extension PendingAssignmentModelPatterns on PendingAssignmentModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PendingAssignmentModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PendingAssignmentModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PendingAssignmentModel value)  $default,){
final _that = this;
switch (_that) {
case _PendingAssignmentModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PendingAssignmentModel value)?  $default,){
final _that = this;
switch (_that) {
case _PendingAssignmentModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@TolerantString()  String id, @TolerantString()  String workspaceId, @TolerantString()  String inviterName, @TolerantString()  String inviterId, @TolerantString()  String roleId, @TolerantString()  String email, @TolerantDate()  DateTime createdAt, @TolerantNullableString()  String? inviteeId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PendingAssignmentModel() when $default != null:
return $default(_that.id,_that.workspaceId,_that.inviterName,_that.inviterId,_that.roleId,_that.email,_that.createdAt,_that.inviteeId);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@TolerantString()  String id, @TolerantString()  String workspaceId, @TolerantString()  String inviterName, @TolerantString()  String inviterId, @TolerantString()  String roleId, @TolerantString()  String email, @TolerantDate()  DateTime createdAt, @TolerantNullableString()  String? inviteeId)  $default,) {final _that = this;
switch (_that) {
case _PendingAssignmentModel():
return $default(_that.id,_that.workspaceId,_that.inviterName,_that.inviterId,_that.roleId,_that.email,_that.createdAt,_that.inviteeId);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@TolerantString()  String id, @TolerantString()  String workspaceId, @TolerantString()  String inviterName, @TolerantString()  String inviterId, @TolerantString()  String roleId, @TolerantString()  String email, @TolerantDate()  DateTime createdAt, @TolerantNullableString()  String? inviteeId)?  $default,) {final _that = this;
switch (_that) {
case _PendingAssignmentModel() when $default != null:
return $default(_that.id,_that.workspaceId,_that.inviterName,_that.inviterId,_that.roleId,_that.email,_that.createdAt,_that.inviteeId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PendingAssignmentModel implements PendingAssignmentModel {
  const _PendingAssignmentModel({@TolerantString() required this.id, @TolerantString() required this.workspaceId, @TolerantString() required this.inviterName, @TolerantString() required this.inviterId, @TolerantString() required this.roleId, @TolerantString() required this.email, @TolerantDate() required this.createdAt, @TolerantNullableString() this.inviteeId});
  factory _PendingAssignmentModel.fromJson(Map<String, dynamic> json) => _$PendingAssignmentModelFromJson(json);

@override@TolerantString() final  String id;
@override@TolerantString() final  String workspaceId;
@override@TolerantString() final  String inviterName;
@override@TolerantString() final  String inviterId;
@override@TolerantString() final  String roleId;
@override@TolerantString() final  String email;
@override@TolerantDate() final  DateTime createdAt;
@override@TolerantNullableString() final  String? inviteeId;

/// Create a copy of PendingAssignmentModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingAssignmentModelCopyWith<_PendingAssignmentModel> get copyWith => __$PendingAssignmentModelCopyWithImpl<_PendingAssignmentModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PendingAssignmentModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingAssignmentModel&&(identical(other.id, id) || other.id == id)&&(identical(other.workspaceId, workspaceId) || other.workspaceId == workspaceId)&&(identical(other.inviterName, inviterName) || other.inviterName == inviterName)&&(identical(other.inviterId, inviterId) || other.inviterId == inviterId)&&(identical(other.roleId, roleId) || other.roleId == roleId)&&(identical(other.email, email) || other.email == email)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.inviteeId, inviteeId) || other.inviteeId == inviteeId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,workspaceId,inviterName,inviterId,roleId,email,createdAt,inviteeId);
}

@override
String toString() {
    return 'PendingAssignmentModel(id: $id, workspaceId: $workspaceId, inviterName: $inviterName, inviterId: $inviterId, roleId: $roleId, email: $email, createdAt: $createdAt, inviteeId: $inviteeId)';
}


}

/// @nodoc
abstract mixin class _$PendingAssignmentModelCopyWith<$Res> implements $PendingAssignmentModelCopyWith<$Res> {
  factory _$PendingAssignmentModelCopyWith(_PendingAssignmentModel value, $Res Function(_PendingAssignmentModel) _then) = __$PendingAssignmentModelCopyWithImpl;
@override @useResult
$Res call({
@TolerantString() String id,@TolerantString() String workspaceId,@TolerantString() String inviterName,@TolerantString() String inviterId,@TolerantString() String roleId,@TolerantString() String email,@TolerantDate() DateTime createdAt,@TolerantNullableString() String? inviteeId
});




}
/// @nodoc
class __$PendingAssignmentModelCopyWithImpl<$Res>
    implements _$PendingAssignmentModelCopyWith<$Res> {
  __$PendingAssignmentModelCopyWithImpl(this._self, this._then);

  final _PendingAssignmentModel _self;
  final $Res Function(_PendingAssignmentModel) _then;

/// Create a copy of PendingAssignmentModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? workspaceId = null,Object? inviterName = null,Object? inviterId = null,Object? roleId = null,Object? email = null,Object? createdAt = null,Object? inviteeId = freezed,}) {
  return _then(_PendingAssignmentModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,workspaceId: null == workspaceId ? _self.workspaceId : workspaceId // ignore: cast_nullable_to_non_nullable
as String,inviterName: null == inviterName ? _self.inviterName : inviterName // ignore: cast_nullable_to_non_nullable
as String,inviterId: null == inviterId ? _self.inviterId : inviterId // ignore: cast_nullable_to_non_nullable
as String,roleId: null == roleId ? _self.roleId : roleId // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,inviteeId: freezed == inviteeId ? _self.inviteeId : inviteeId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
