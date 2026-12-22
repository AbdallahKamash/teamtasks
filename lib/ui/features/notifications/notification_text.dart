import 'package:teamtasks/domain/models/notification_model.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/l10n/app_localizations.dart';

/// Notification text in the reader's language.
///
/// Task notifications carry `params` (the task title, and a reason for
/// rejections), so their text is built here from the reader's own
/// localizations instead of the sender's. Notifications without params
/// (written by older app versions) and other kinds keep their stored text.
extension NotificationText on AppNotificationModel {
  String localizedTitle(AppLocalizations l10n) {
    if (params?['taskTitle'] == null) return title;
    return switch (notificationType) {
      NotificationType.taskAssigned => l10n.notifTaskAssignedTitle,
      NotificationType.taskSubmitted => l10n.notifTaskSubmittedTitle,
      NotificationType.taskApproved => l10n.notifTaskApprovedTitle,
      NotificationType.taskRejected => l10n.notifTaskRejectedTitle,
      NotificationType.info => title,
    };
  }

  String localizedBody(AppLocalizations l10n) {
    final taskTitle = params?['taskTitle'];
    if (taskTitle == null) return body;
    final reason = params?['reason'];
    return switch (notificationType) {
      NotificationType.taskAssigned => l10n.notifTaskAssignedBody(taskTitle),
      NotificationType.taskSubmitted => l10n.notifTaskSubmittedBody(taskTitle),
      NotificationType.taskApproved => l10n.notifTaskApprovedBody(taskTitle),
      NotificationType.taskRejected =>
        reason == null || reason.isEmpty
            ? l10n.notifTaskRejectedBody(taskTitle)
            : l10n.notifTaskRejectedBodyWithReason(taskTitle, reason),
      NotificationType.info => body,
    };
  }
}
