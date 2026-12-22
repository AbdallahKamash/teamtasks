import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/notification_model.dart';

part 'notification_providers.g.dart';

@Riverpod(keepAlive: true)
Stream<List<AppNotificationModel>> appNotifications(Ref ref) {
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  if (uid == null) return Stream.value(const []);
  return ref.watch(notificationRepositoryProvider).watchNotifications(uid);
}

@Riverpod(keepAlive: true)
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
