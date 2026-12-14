import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/models/notification_model.dart';
import 'package:teamtasks/models/pending_assignment_model.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

part 'notifications_view_model.g.dart';

@immutable
class NotificationsUiState {
  const NotificationsUiState({
    this.busyAssignmentIds = const {},
    this.isMarkingAllRead = false,
  });

  final Set<String> busyAssignmentIds;
  final bool isMarkingAllRead;

  bool isAssignmentBusy(String id) => busyAssignmentIds.contains(id);

  NotificationsUiState copyWith({
    Set<String>? busyAssignmentIds,
    bool? isMarkingAllRead,
  }) {
    return NotificationsUiState(
      busyAssignmentIds: busyAssignmentIds ?? this.busyAssignmentIds,
      isMarkingAllRead: isMarkingAllRead ?? this.isMarkingAllRead,
    );
  }
}

@riverpod
class NotificationsViewModel extends _$NotificationsViewModel {
  @override
  NotificationsUiState build() => const NotificationsUiState();

  Future<void> markAsRead(AppNotificationModel notification) async {
    if (notification.isRead) return;
    try {
      await ref
          .read(notificationRepositoryProvider)
          .markAsRead(notification.id);
    } catch (e) {
      debugPrint('markAsRead error: $e');
    }
  }

  Future<void> markAllAsRead() async {
    if (state.isMarkingAllRead) return;
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    final l10n = ref.read(appLocalizationsProvider);
    state = state.copyWith(isMarkingAllRead: true);
    try {
      await ref.read(notificationRepositoryProvider).markAllAsRead(user.uid);
      Toast.success(l10n.notificationsAllReadToast);
    } catch (e) {
      debugPrint('markAllAsRead error: $e');
      Toast.error(
        l10n.notificationsUpdateErrorToast,
        message: describeAuthError(e, l10n).message,
      );
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isMarkingAllRead: false);
      }
    }
  }

  Future<bool> acceptAssignment(PendingAssignmentModel assignment) async {
    if (state.isAssignmentBusy(assignment.id)) return false;
    final user = ref.read(authStateProvider).value;
    if (user == null) return false;
    final userData = ref.read(currentUserDataProvider).value;

    final l10n = ref.read(appLocalizationsProvider);
    state = state.copyWith(
      busyAssignmentIds: {...state.busyAssignmentIds, assignment.id},
    );
    try {
      await ref
          .read(invitationRepositoryProvider)
          .acceptAssignment(
            assignment,
            user.uid,
            userData?.displayName ?? user.displayName,
            user.email,
            pfp: userData?.pfp ?? user.photoURL,
          );
      Toast.success(l10n.invitationAcceptedToast);
      return true;
    } catch (e) {
      debugPrint('acceptAssignment error: $e');
      Toast.error(
        l10n.invitationAcceptErrorToast,
        message: describeAuthError(e, l10n).message,
      );
      return false;
    } finally {
      if (ref.mounted) {
        final next = {...state.busyAssignmentIds}..remove(assignment.id);
        state = state.copyWith(busyAssignmentIds: next);
      }
    }
  }

  Future<bool> rejectAssignment(String assignmentId) async {
    if (state.isAssignmentBusy(assignmentId)) return false;

    final l10n = ref.read(appLocalizationsProvider);
    state = state.copyWith(
      busyAssignmentIds: {...state.busyAssignmentIds, assignmentId},
    );
    try {
      await ref
          .read(invitationRepositoryProvider)
          .rejectAssignment(assignmentId);
      Toast.info(l10n.invitationRejectedToast);
      return true;
    } catch (e) {
      debugPrint('rejectAssignment error: $e');
      Toast.error(
        l10n.invitationRejectErrorToast,
        message: describeAuthError(e, l10n).message,
      );
      return false;
    } finally {
      if (ref.mounted) {
        final next = {...state.busyAssignmentIds}..remove(assignmentId);
        state = state.copyWith(busyAssignmentIds: next);
      }
    }
  }
}
