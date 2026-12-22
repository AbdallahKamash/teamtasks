import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/data/converters/firestore_dates.dart';
import 'package:teamtasks/domain/models/notification_model.dart';

/// Null when `userId` is unusable.
AppNotificationModel? notificationFromFirestore(
  String id,
  Map<String, dynamic> data, {
  MalformedHandler? onMalformed,
}) {
  if (!hasRequiredStrings(
    data,
    const ['userId'],
    collection: 'notifications',
    id: id,
    onMalformed: onMalformed,
  )) {
    return null;
  }
  return AppNotificationModel.fromJson({...withDates(data), 'id': id});
}

/// The whole document. Only `isRead` ever changes afterwards.
Map<String, dynamic> notificationToFirestore(
  AppNotificationModel notification,
) => withTimestamps(notification.toJson());
