// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TaskModel {

 String get id; String get workspaceId; String get title; String get description;/// Wire value of a [TaskPriority].
 String get type;/// Who has to act next: the worker, or the reviewer during review.
 String? get assigneeId;/// Who does the work. Unlike [assigneeId] it survives a review.
 String? get workerId; String get creatorId;/// Wire value of a [TaskStatus].
 String get status;/// When the task was created. Null when the stored value is missing or
/// unreadable, rather than pretending it was created now.
 DateTime? get createdAt;/// Review history: rejection reason, submission and completion times.
 Map<String, dynamic>? get meta;/// When the work is due. Null for tasks without a due date.
 DateTime? get dueAt; List<ChecklistItem> get checklist;/// Last write. Null for tasks saved by app versions that did not track it.
 DateTime? get updatedAt;
/// Create a copy of TaskModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskModelCopyWith<TaskModel> get copyWith => _$TaskModelCopyWithImpl<TaskModel>(this as TaskModel, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TaskModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.workspaceId, _this.workspaceId) || other.workspaceId == _this.workspaceId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.assigneeId, _this.assigneeId) || other.assigneeId == _this.assigneeId)&&(identical(other.workerId, _this.workerId) || other.workerId == _this.workerId)&&(identical(other.creatorId, _this.creatorId) || other.creatorId == _this.creatorId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.meta, _this.meta)&&(identical(other.dueAt, _this.dueAt) || other.dueAt == _this.dueAt)&&const DeepCollectionEquality().equals(other.checklist, _this.checklist)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}


@override
int get hashCode {
  final _this = this as TaskModel;
  return Object.hash(runtimeType,_this.id,_this.workspaceId,_this.title,_this.description,_this.type,_this.assigneeId,_this.workerId,_this.creatorId,_this.status,_this.createdAt,const DeepCollectionEquality().hash(_this.meta),_this.dueAt,const DeepCollectionEquality().hash(_this.checklist),_this.updatedAt);
}

@override
String toString() {
  final _this = this as TaskModel;
  return 'TaskModel(id: ${_this.id}, workspaceId: ${_this.workspaceId}, title: ${_this.title}, description: ${_this.description}, type: ${_this.type}, assigneeId: ${_this.assigneeId}, workerId: ${_this.workerId}, creatorId: ${_this.creatorId}, status: ${_this.status}, createdAt: ${_this.createdAt}, meta: ${_this.meta}, dueAt: ${_this.dueAt}, checklist: ${_this.checklist}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $TaskModelCopyWith<$Res>  {
  factory $TaskModelCopyWith(TaskModel value, $Res Function(TaskModel) _then) = _$TaskModelCopyWithImpl;
@useResult
$Res call({
 String id, String workspaceId, String title, String description, String type, String? assigneeId, String? workerId, String creatorId, String status, DateTime? createdAt, Map<String, dynamic>? meta, DateTime? dueAt, List<ChecklistItem> checklist, DateTime? updatedAt
});




}
/// @nodoc
class _$TaskModelCopyWithImpl<$Res>
    implements $TaskModelCopyWith<$Res> {
  _$TaskModelCopyWithImpl(this._self, this._then);

  final TaskModel _self;
  final $Res Function(TaskModel) _then;

/// Create a copy of TaskModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? workspaceId = null,Object? title = null,Object? description = null,Object? type = null,Object? assigneeId = freezed,Object? workerId = freezed,Object? creatorId = null,Object? status = null,Object? createdAt = freezed,Object? meta = freezed,Object? dueAt = freezed,Object? checklist = null,Object? updatedAt = freezed,}) {
  return _then(TaskModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,workspaceId: null == workspaceId ? _self.workspaceId : workspaceId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,assigneeId: freezed == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as String?,workerId: freezed == workerId ? _self.workerId : workerId // ignore: cast_nullable_to_non_nullable
as String?,creatorId: null == creatorId ? _self.creatorId : creatorId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,meta: freezed == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,dueAt: freezed == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,checklist: null == checklist ? _self.checklist : checklist // ignore: cast_nullable_to_non_nullable
as List<ChecklistItem>,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskModel].
extension TaskModelPatterns on TaskModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskModel value)  $default,){
final _that = this;
switch (_that) {
case _TaskModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskModel value)?  $default,){
final _that = this;
switch (_that) {
case _TaskModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String workspaceId,  String title,  String description,  String type,  String? assigneeId,  String? workerId,  String creatorId,  String status,  DateTime? createdAt,  Map<String, dynamic>? meta,  DateTime? dueAt,  List<ChecklistItem> checklist,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskModel() when $default != null:
return $default(_that.id,_that.workspaceId,_that.title,_that.description,_that.type,_that.assigneeId,_that.workerId,_that.creatorId,_that.status,_that.createdAt,_that.meta,_that.dueAt,_that.checklist,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String workspaceId,  String title,  String description,  String type,  String? assigneeId,  String? workerId,  String creatorId,  String status,  DateTime? createdAt,  Map<String, dynamic>? meta,  DateTime? dueAt,  List<ChecklistItem> checklist,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _TaskModel():
return $default(_that.id,_that.workspaceId,_that.title,_that.description,_that.type,_that.assigneeId,_that.workerId,_that.creatorId,_that.status,_that.createdAt,_that.meta,_that.dueAt,_that.checklist,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String workspaceId,  String title,  String description,  String type,  String? assigneeId,  String? workerId,  String creatorId,  String status,  DateTime? createdAt,  Map<String, dynamic>? meta,  DateTime? dueAt,  List<ChecklistItem> checklist,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _TaskModel() when $default != null:
return $default(_that.id,_that.workspaceId,_that.title,_that.description,_that.type,_that.assigneeId,_that.workerId,_that.creatorId,_that.status,_that.createdAt,_that.meta,_that.dueAt,_that.checklist,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _TaskModel extends TaskModel {
   _TaskModel({required this.id, required this.workspaceId, required this.title, required this.description, required this.type, required this.assigneeId, required this.workerId, required this.creatorId, required this.status, required this.createdAt,  Map<String, dynamic>? meta, this.dueAt,  List<ChecklistItem> checklist = const <ChecklistItem>[], this.updatedAt}): _meta = meta,_checklist = checklist,super._();
  

@override final  String id;
@override final  String workspaceId;
@override final  String title;
@override final  String description;
/// Wire value of a [TaskPriority].
@override final  String type;
/// Who has to act next: the worker, or the reviewer during review.
@override final  String? assigneeId;
/// Who does the work. Unlike [assigneeId] it survives a review.
@override final  String? workerId;
@override final  String creatorId;
/// Wire value of a [TaskStatus].
@override final  String status;
/// When the task was created. Null when the stored value is missing or
/// unreadable, rather than pretending it was created now.
@override final  DateTime? createdAt;
/// Review history: rejection reason, submission and completion times.
 final  Map<String, dynamic>? _meta;
/// Review history: rejection reason, submission and completion times.
@override Map<String, dynamic>? get meta {
  final value = _meta;
  if (value == null) return null;
  if (_meta is EqualUnmodifiableMapView) return _meta;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

/// When the work is due. Null for tasks without a due date.
@override final  DateTime? dueAt;
 final  List<ChecklistItem> _checklist;
@override@JsonKey() List<ChecklistItem> get checklist {
  if (_checklist is EqualUnmodifiableListView) return _checklist;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_checklist);
}

/// Last write. Null for tasks saved by app versions that did not track it.
@override final  DateTime? updatedAt;

/// Create a copy of TaskModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskModelCopyWith<_TaskModel> get copyWith => __$TaskModelCopyWithImpl<_TaskModel>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskModel&&(identical(other.id, id) || other.id == id)&&(identical(other.workspaceId, workspaceId) || other.workspaceId == workspaceId)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.type, type) || other.type == type)&&(identical(other.assigneeId, assigneeId) || other.assigneeId == assigneeId)&&(identical(other.workerId, workerId) || other.workerId == workerId)&&(identical(other.creatorId, creatorId) || other.creatorId == creatorId)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other.meta, _meta)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&const DeepCollectionEquality().equals(other.checklist, _checklist)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,workspaceId,title,description,type,assigneeId,workerId,creatorId,status,createdAt,const DeepCollectionEquality().hash(_meta),dueAt,const DeepCollectionEquality().hash(_checklist),updatedAt);
}

@override
String toString() {
    return 'TaskModel(id: $id, workspaceId: $workspaceId, title: $title, description: $description, type: $type, assigneeId: $assigneeId, workerId: $workerId, creatorId: $creatorId, status: $status, createdAt: $createdAt, meta: $meta, dueAt: $dueAt, checklist: $checklist, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$TaskModelCopyWith<$Res> implements $TaskModelCopyWith<$Res> {
  factory _$TaskModelCopyWith(_TaskModel value, $Res Function(_TaskModel) _then) = __$TaskModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String workspaceId, String title, String description, String type, String? assigneeId, String? workerId, String creatorId, String status, DateTime? createdAt, Map<String, dynamic>? meta, DateTime? dueAt, List<ChecklistItem> checklist, DateTime? updatedAt
});




}
/// @nodoc
class __$TaskModelCopyWithImpl<$Res>
    implements _$TaskModelCopyWith<$Res> {
  __$TaskModelCopyWithImpl(this._self, this._then);

  final _TaskModel _self;
  final $Res Function(_TaskModel) _then;

/// Create a copy of TaskModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? workspaceId = null,Object? title = null,Object? description = null,Object? type = null,Object? assigneeId = freezed,Object? workerId = freezed,Object? creatorId = null,Object? status = null,Object? createdAt = freezed,Object? meta = freezed,Object? dueAt = freezed,Object? checklist = null,Object? updatedAt = freezed,}) {
  return _then(_TaskModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,workspaceId: null == workspaceId ? _self.workspaceId : workspaceId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,assigneeId: freezed == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as String?,workerId: freezed == workerId ? _self.workerId : workerId // ignore: cast_nullable_to_non_nullable
as String?,creatorId: null == creatorId ? _self.creatorId : creatorId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,meta: freezed == meta ? _self._meta : meta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,dueAt: freezed == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,checklist: null == checklist ? _self._checklist : checklist // ignore: cast_nullable_to_non_nullable
as List<ChecklistItem>,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
