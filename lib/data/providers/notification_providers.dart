import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/models/notification_model.dart';

part 'notification_providers.g.dart';

@riverpod
Stream<List<AppNotificationModel>> appNotifications(Ref ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(const []);
  return ref.watch(notificationRepositoryProvider).watchNotifications(user.uid);
}

@riverpod
int unreadNotificationsCount(Ref ref) {
  final pendingCount = ref.watch(pendingAssignmentsProvider).value?.length ?? 0;
  final unreadAppCount =
      ref
          .watch(appNotificationsProvider)
          .value
          ?.where((n) => !n.isRead)
          .length ??
      0;
  return pendingCount + unreadAppCount;
}
