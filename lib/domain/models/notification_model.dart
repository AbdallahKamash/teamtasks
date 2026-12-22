import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:teamtasks/domain/models/json_readers.dart';
import 'package:teamtasks/domain/models/task_enums.dart';

part 'notification_model.freezed.dart';

@freezed
abstract class AppNotificationModel with _$AppNotificationModel {
  factory AppNotificationModel({
    required String id,
    required String userId,
    required String workspaceId,
    required String title,
    required String body,

    /// Wire value of a [NotificationType].
    required String type,
    String? relatedId,
    required DateTime createdAt,
    @Default(false) bool isRead,

    /// Values filled into the reader's own language at display time (for
    /// example `taskTitle`, `reason`). Null for notifications written by older
    /// app versions, which only have the finished [title] and [body].
    Map<String, String>? params,
  }) = _AppNotificationModel;

  AppNotificationModel._();

  /// Tolerant: missing or wrongly typed fields fall back to defaults.
  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    return AppNotificationModel(
      id: readString(json['id']),
      userId: readString(json['userId']),
      workspaceId: readString(json['workspaceId']),
      title: readString(json['title']),
      body: readString(json['body']),
      type: readString(json['type'], fallback: NotificationType.info.value),
      relatedId: readStringOrNull(json['relatedId']),
      createdAt: readDate(json['createdAt']),
      isRead: json['isRead'] == true,
      params: readStringMapOrNull(json['params']),
    );
  }

  NotificationType get notificationType => NotificationType.fromValue(type);

  /// The stored fields. [createdAt] stays a [DateTime], which Firestore saves
  /// as a timestamp; the notifications query orders by it, so it must never
  /// become a string.
  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'workspaceId': workspaceId,
    'title': title,
    'body': body,
    'type': type,
    'relatedId': relatedId,
    'createdAt': createdAt,
    'isRead': isRead,
    // Omitted when absent: the rules reject a null params field.
    if (params != null) 'params': params,
  };
}
