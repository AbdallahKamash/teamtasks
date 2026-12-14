import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:teamtasks/domain/models/task_enums.dart';

class AppNotificationModel {
  final String id;
  final String userId;
  final String workspaceId;
  final String title;
  final String body;
  final String
  type; // task_assigned, task_submitted, task_approved, task_rejected
  final String? relatedId;
  final DateTime createdAt;
  final bool isRead;

  /// Values filled into the reader's own language at display time (for
  /// example `taskTitle`, `reason`). Null for notifications written by older
  /// app versions, which only have the finished [title] and [body].
  final Map<String, String>? params;

  AppNotificationModel({
    required this.id,
    required this.userId,
    required this.workspaceId,
    required this.title,
    required this.body,
    required this.type,
    this.relatedId,
    required this.createdAt,
    this.isRead = false,
    this.params,
  });

  NotificationType get notificationType => NotificationType.fromValue(type);

  static DateTime _parseDateTime(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
    if (raw != null) {
      final parsed = DateTime.tryParse(raw.toString());
      if (parsed != null) return parsed;
    }
    return DateTime.now();
  }

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    return AppNotificationModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      workspaceId: json['workspaceId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      type: json['type'] as String? ?? NotificationType.info.value,
      relatedId: json['relatedId'] as String?,
      createdAt: _parseDateTime(json['createdAt']),
      isRead: json['isRead'] as bool? ?? false,
      params: _parseParams(json['params']),
    );
  }

  static Map<String, String>? _parseParams(Object? raw) {
    if (raw is! Map) return null;
    return {
      for (final entry in raw.entries)
        if (entry.key is String && entry.value is String)
          entry.key as String: entry.value as String,
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'workspaceId': workspaceId,
      'title': title,
      'body': body,
      'type': type,
      'relatedId': relatedId,
      'createdAt': Timestamp.fromDate(createdAt),
      'isRead': isRead,
      // Omitted when absent: the rules reject a null params field.
      if (params != null) 'params': params,
    };
  }

  AppNotificationModel copyWith({
    String? id,
    String? userId,
    String? workspaceId,
    String? title,
    String? body,
    String? type,
    String? relatedId,
    DateTime? createdAt,
    bool? isRead,
    Map<String, String>? params,
  }) {
    return AppNotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      workspaceId: workspaceId ?? this.workspaceId,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      relatedId: relatedId ?? this.relatedId,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      params: params ?? this.params,
    );
  }
}
