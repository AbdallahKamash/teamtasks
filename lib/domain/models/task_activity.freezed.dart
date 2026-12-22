// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_activity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TaskActivity {

 String get id; String get taskId; String get workspaceId; String get authorId; String get authorName; TaskActivityType get type;/// Comment text or rejection reason; empty for other entries.
 String get body; DateTime get createdAt;
/// Create a copy of TaskActivity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskActivityCopyWith<TaskActivity> get copyWith => _$TaskActivityCopyWithImpl<TaskActivity>(this as TaskActivity, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TaskActivity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskActivity&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.workspaceId, _this.workspaceId) || other.workspaceId == _this.workspaceId)&&(identical(other.authorId, _this.authorId) || other.authorId == _this.authorId)&&(identical(other.authorName, _this.authorName) || other.authorName == _this.authorName)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as TaskActivity;
  return Object.hash(runtimeType,_this.id,_this.taskId,_this.workspaceId,_this.authorId,_this.authorName,_this.type,_this.body,_this.createdAt);
}

@override
String toString() {
  final _this = this as TaskActivity;
  return 'TaskActivity(id: ${_this.id}, taskId: ${_this.taskId}, workspaceId: ${_this.workspaceId}, authorId: ${_this.authorId}, authorName: ${_this.authorName}, type: ${_this.type}, body: ${_this.body}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $TaskActivityCopyWith<$Res>  {
  factory $TaskActivityCopyWith(TaskActivity value, $Res Function(TaskActivity) _then) = _$TaskActivityCopyWithImpl;
@useResult
$Res call({
 String id, String taskId, String workspaceId, String authorId, String authorName, TaskActivityType type, String body, DateTime createdAt
});




}
/// @nodoc
class _$TaskActivityCopyWithImpl<$Res>
    implements $TaskActivityCopyWith<$Res> {
  _$TaskActivityCopyWithImpl(this._self, this._then);

  final TaskActivity _self;
  final $Res Function(TaskActivity) _then;

/// Create a copy of TaskActivity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? taskId = null,Object? workspaceId = null,Object? authorId = null,Object? authorName = null,Object? type = null,Object? body = null,Object? createdAt = null,}) {
  return _then(TaskActivity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,workspaceId: null == workspaceId ? _self.workspaceId : workspaceId // ignore: cast_nullable_to_non_nullable
as String,authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TaskActivityType,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskActivity].
extension TaskActivityPatterns on TaskActivity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskActivity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskActivity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskActivity value)  $default,){
final _that = this;
switch (_that) {
case _TaskActivity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskActivity value)?  $default,){
final _that = this;
switch (_that) {
case _TaskActivity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String taskId,  String workspaceId,  String authorId,  String authorName,  TaskActivityType type,  String body,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskActivity() when $default != null:
return $default(_that.id,_that.taskId,_that.workspaceId,_that.authorId,_that.authorName,_that.type,_that.body,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String taskId,  String workspaceId,  String authorId,  String authorName,  TaskActivityType type,  String body,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _TaskActivity():
return $default(_that.id,_that.taskId,_that.workspaceId,_that.authorId,_that.authorName,_that.type,_that.body,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String taskId,  String workspaceId,  String authorId,  String authorName,  TaskActivityType type,  String body,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _TaskActivity() when $default != null:
return $default(_that.id,_that.taskId,_that.workspaceId,_that.authorId,_that.authorName,_that.type,_that.body,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _TaskActivity implements TaskActivity {
  const _TaskActivity({required this.id, required this.taskId, required this.workspaceId, required this.authorId, required this.authorName, required this.type, required this.body, required this.createdAt});
  

@override final  String id;
@override final  String taskId;
@override final  String workspaceId;
@override final  String authorId;
@override final  String authorName;
@override final  TaskActivityType type;
/// Comment text or rejection reason; empty for other entries.
@override final  String body;
@override final  DateTime createdAt;

/// Create a copy of TaskActivity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskActivityCopyWith<_TaskActivity> get copyWith => __$TaskActivityCopyWithImpl<_TaskActivity>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskActivity&&(identical(other.id, id) || other.id == id)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.workspaceId, workspaceId) || other.workspaceId == workspaceId)&&(identical(other.authorId, authorId) || other.authorId == authorId)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.type, type) || other.type == type)&&(identical(other.body, body) || other.body == body)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,taskId,workspaceId,authorId,authorName,type,body,createdAt);
}

@override
String toString() {
    return 'TaskActivity(id: $id, taskId: $taskId, workspaceId: $workspaceId, authorId: $authorId, authorName: $authorName, type: $type, body: $body, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$TaskActivityCopyWith<$Res> implements $TaskActivityCopyWith<$Res> {
  factory _$TaskActivityCopyWith(_TaskActivity value, $Res Function(_TaskActivity) _then) = __$TaskActivityCopyWithImpl;
@override @useResult
$Res call({
 String id, String taskId, String workspaceId, String authorId, String authorName, TaskActivityType type, String body, DateTime createdAt
});




}
/// @nodoc
class __$TaskActivityCopyWithImpl<$Res>
    implements _$TaskActivityCopyWith<$Res> {
  __$TaskActivityCopyWithImpl(this._self, this._then);

  final _TaskActivity _self;
  final $Res Function(_TaskActivity) _then;

/// Create a copy of TaskActivity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? taskId = null,Object? workspaceId = null,Object? authorId = null,Object? authorName = null,Object? type = null,Object? body = null,Object? createdAt = null,}) {
  return _then(_TaskActivity(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,workspaceId: null == workspaceId ? _self.workspaceId : workspaceId // ignore: cast_nullable_to_non_nullable
as String,authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TaskActivityType,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
