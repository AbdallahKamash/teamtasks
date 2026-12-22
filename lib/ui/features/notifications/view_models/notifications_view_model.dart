import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/domain/models/notification_model.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

part 'notifications_view_model.g.dart';

@immutable
class NotificationsUiState {
  const NotificationsUiState({this.isMarkingAllRead = false});

  final bool isMarkingAllRead;
}

/// Read state of notifications. Answering an invitation is
/// `InvitationDetailViewModel`'s job.
@riverpod
class NotificationsViewModel extends _$NotificationsViewModel {
  @override
  NotificationsUiState build() => const NotificationsUiState();

  /// The failure is worth telling only when marking was the whole point, not
  /// when it came with opening the notification.
  Future<ActionResult> markAsRead(AppNotificationModel notification) async {
    if (notification.isRead) return const ActionResult.ignored();
    final repo = ref.read(notificationRepositoryProvider);
    final l10n = ref.read(appLocalizationsProvider);
    try {
      await repo.markAsRead(notification.id);
      return const ActionResult.success();
    } catch (e) {
      debugPrint('markAsRead error: $e');
      return ActionResult.failure(
        ActionFeedback(
          FeedbackTone.error,
          l10n.notificationsUpdateErrorToast,
          describeAuthError(e, l10n).message,
        ),
      );
    }
  }

  Future<ActionResult> markAllAsRead() async {
    if (state.isMarkingAllRead) return const ActionResult.ignored();
    final user = ref.read(authStateProvider).value;
    if (user == null) return const ActionResult.ignored();

    final l10n = ref.read(appLocalizationsProvider);
    state = const NotificationsUiState(isMarkingAllRead: true);
    try {
      await ref.read(notificationRepositoryProvider).markAllAsRead(user.uid);
      return ActionResult.success(
        feedback: ActionFeedback(
          FeedbackTone.success,
          l10n.notificationsAllReadToast,
        ),
      );
    } catch (e) {
      debugPrint('markAllAsRead error: $e');
      return ActionResult.failure(
        ActionFeedback(
          FeedbackTone.error,
          l10n.notificationsUpdateErrorToast,
          describeAuthError(e, l10n).message,
        ),
      );
    } finally {
      if (ref.mounted) state = const NotificationsUiState();
    }
  }
}
