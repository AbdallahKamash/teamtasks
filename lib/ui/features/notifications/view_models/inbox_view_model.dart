import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:teamtasks/data/providers/notification_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/notification_repository.dart';
import 'package:teamtasks/data/services/firestore_timeouts.dart';
import 'package:teamtasks/domain/models/notification_model.dart';
import 'package:teamtasks/domain/models/pending_assignment_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';

/// One of the two lists of the inbox, which load and fail on their own.
@immutable
class InboxPart<T> {
  const InboxPart({this.items, this.failed = false});

  factory InboxPart.of(AsyncValue<List<T>> value) =>
      InboxPart(items: value.value, failed: _failed(value));

  /// Null until the list has loaded once. Kept when loading it again fails.
  final List<T>? items;

  /// Whether the last attempt failed. False while a retry the user asked for
  /// runs.
  final bool failed;

  bool get isLoading => items == null && !failed;
  bool get hasItems => items?.isNotEmpty ?? false;
}

/// An automatic retry in the background still counts as failed.
bool _failed(AsyncValue<Object?> value) =>
    value.hasError && (!value.isLoading || value.retrying);

@immutable
class InboxUiState {
  const InboxUiState({
    required this.invitations,
    required this.notifications,
    this.waiting = 0,
  });

  /// Newest first.
  final InboxPart<PendingAssignmentModel> invitations;

  /// Newest first.
  final InboxPart<AppNotificationModel> notifications;

  /// Invitations and unread notifications, as counted on the Inbox tab.
  final int waiting;

  bool get hasContent => invitations.hasItems || notifications.hasItems;
  bool get isLoading => invitations.isLoading || notifications.isLoading;
  bool get hasFailure => invitations.failed || notifications.failed;

  /// Null while a missing part could make it wrong.
  int? get waitingCount => isLoading || hasFailure ? null : waiting;

  bool get hasUnreadNotifications =>
      notifications.items?.any((n) => !n.isRead) ?? false;

  /// Whether older notifications were probably left out.
  bool get isTruncated =>
      (notifications.items?.length ?? 0) >= NotificationRepository.defaultLimit;
}

final inboxViewModelProvider =
    NotifierProvider.autoDispose<InboxViewModel, InboxUiState>(
      InboxViewModel.new,
    );

/// What waits for the user, across all their workspaces.
class InboxViewModel extends Notifier<InboxUiState> {
  @override
  InboxUiState build() {
    final invitations = InboxPart.of(ref.watch(pendingAssignmentsProvider));
    return InboxUiState(
      invitations: InboxPart(
        items: invitations.items?.toList()
          ?..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
        failed: invitations.failed,
      ),
      notifications: InboxPart.of(ref.watch(appNotificationsProvider)),
      waiting: ref.watch(unreadNotificationsCountProvider),
    );
  }

  void retryInvitations() => ref.invalidate(pendingAssignmentsProvider);

  void retryNotifications() => ref.invalidate(appNotificationsProvider);

  void retryWorkspace(String workspaceId) =>
      ref.invalidate(workspaceByIdProvider(workspaceId));

  /// Loads everything again. The state says what failed.
  Future<void> refresh() async {
    ref.invalidate(workspaceByIdProvider);
    await Future.wait([
      _settled(ref.refresh(pendingAssignmentsProvider.future)),
      _settled(ref.refresh(appNotificationsProvider.future)),
    ]);
  }

  static Future<void> _settled(Future<Object?> load) async {
    try {
      await load.withReadTimeout();
    } on Object catch (e) {
      debugPrint('Refreshing the inbox failed: $e');
    }
  }
}

/// What is known about the workspace of an invitation.
sealed class InvitedWorkspace {
  const InvitedWorkspace();

  factory InvitedWorkspace.of(AsyncValue<WorkspaceModel?> loaded) {
    if (loaded.value case final workspace?) return InvitationOpen(workspace);
    if (loaded.hasError) {
      final gone = _isGone(loaded.error!);
      // A refusal is asked about once more with a fresh token.
      if (loaded.isLoading && (gone || !loaded.retrying)) {
        return const InvitationLoading();
      }
      return gone ? const InvitationInvalid() : const InvitationUnavailable();
    }
    return loaded.isLoading
        ? const InvitationLoading()
        : const InvitationInvalid();
  }

  /// Whether [error] says that the workspace is out of reach for good, rather
  /// than that the connection failed.
  static bool _isGone(Object error) => switch (error) {
    FirebaseException(:final code) => const {
      'permission-denied',
      'not-found',
      'invalid-argument',
    }.contains(code),
    _ => error is Error,
  };
}

class InvitationLoading extends InvitedWorkspace {
  const InvitationLoading();
}

/// Can be answered.
class InvitationOpen extends InvitedWorkspace {
  const InvitationOpen(this.workspace);

  final WorkspaceModel workspace;
}

/// The workspace is gone or closed to the user: nothing left to join.
class InvitationInvalid extends InvitedWorkspace {
  const InvitationInvalid();
}

/// The workspace could not be loaded this time.
class InvitationUnavailable extends InvitedWorkspace {
  const InvitationUnavailable();
}
