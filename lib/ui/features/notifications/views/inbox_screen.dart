import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/notification_model.dart';
import 'package:teamtasks/domain/models/pending_assignment_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/utils/display_formatters.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/notifications/view_models/inbox_view_model.dart';
import 'package:teamtasks/ui/features/notifications/view_models/invitation_detail_view_model.dart';
import 'package:teamtasks/ui/features/notifications/view_models/notifications_view_model.dart';
import 'package:teamtasks/ui/features/notifications/views/widgets/inbox_invitation_row.dart';
import 'package:teamtasks/ui/features/notifications/views/widgets/inbox_notification_row.dart';
import 'package:teamtasks/ui/features/notifications/views/widgets/inbox_time.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/shell_screen.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/motion/live_rows.dart';

/// Invitations to answer and notifications to read, from all of the user's
/// workspaces.
class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  late final _notificationRows = LiveRows<AppNotificationModel>(
    idOf: (notification) => notification.id,
    onSettled: () => setState(() {}),
  );
  late final _invitationRows = LiveRows<PendingAssignmentModel>(
    idOf: (invitation) => invitation.id,
    onSettled: () => setState(() {}),
  );

  /// The invitations answered here. They go, or come back when the answer
  /// fails, without motion: the user knows why.
  final _answered = <String>{};

  InboxViewModel get _inbox => ref.read(inboxViewModelProvider.notifier);

  @override
  void dispose() {
    _notificationRows.dispose();
    _invitationRows.dispose();
    super.dispose();
  }

  void _showFailure(ActionResult result, {String? title}) {
    final feedback = result.feedback;
    if (!mounted || result.ok || feedback == null) return;
    final what = title ?? feedback.title;
    final why = feedback.message;
    TTSnackbar.error(context, why == null ? what : '$what. $why');
  }

  Future<void> _join(
    PendingAssignmentModel invitation,
    WorkspaceModel workspace,
  ) async {
    _answered.add(invitation.id);
    final result = await ref
        .read(invitationDetailViewModelProvider(invitation.id).notifier)
        .accept(invitation);
    if (!mounted) return;
    if (!result.ok) return _showFailure(result);
    final l10n = context.l10n;
    unawaited(AppHaptics.success());
    TTSnackbar.show(
      context,
      l10n.inbJoined(workspace.name.orPlaceholder(l10n.workspaceDefaultName)),
      tone: TTSnackTone.success,
      actionLabel: l10n.inbOpen,
      onAction: () => _openWorkspace(workspace.id),
    );
  }

  void _openWorkspace(String id) {
    if (!mounted) return;
    unawaited(ref.read(selectedWorkspaceIdProvider.notifier).select(id));
    context.go(AppRoutes.today);
  }

  Future<void> _decline(
    PendingAssignmentModel invitation,
    WorkspaceModel workspace,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showTTConfirm(
      context,
      title: l10n.declineInvitationTitle,
      message: l10n.declineInvitationMessage(
        workspace.name.orPlaceholder(l10n.workspaceDefaultName),
      ),
      confirmLabel: l10n.rejectLabel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final result = await _reject(invitation);
    if (!mounted) return;
    if (!result.ok) return _showFailure(result);
    TTSnackbar.show(context, l10n.invitationRejectedToast);
  }

  Future<void> _remove(PendingAssignmentModel invitation) async {
    final l10n = context.l10n;
    final result = await _reject(invitation);
    if (!mounted) return;
    if (!result.ok) return _showFailure(result, title: l10n.inbRemoveError);
    TTSnackbar.show(context, l10n.inbRemoved);
  }

  Future<ActionResult> _reject(PendingAssignmentModel invitation) {
    _answered.add(invitation.id);
    return ref
        .read(invitationDetailViewModelProvider(invitation.id).notifier)
        .reject(invitation.id);
  }

  void _open(AppNotificationModel notification) {
    // Navigate first: offline, the write waits for the server.
    if (notification.opensTask) {
      unawaited(
        context.push<void>(AppRoutes.taskDetail(notification.relatedId!)),
      );
    }
    unawaited(
      ref
          .read(notificationsViewModelProvider.notifier)
          .markAsRead(notification),
    );
  }

  Future<void> _markRead(AppNotificationModel notification) async =>
      _showFailure(
        await ref
            .read(notificationsViewModelProvider.notifier)
            .markAsRead(notification),
      );

  Future<void> _markAllRead() async => _showFailure(
    await ref.read(notificationsViewModelProvider.notifier).markAllAsRead(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(inboxViewModelProvider);
    final marking = ref.watch(
      notificationsViewModelProvider.select((s) => s.isMarkingAllRead),
    );
    final onMarkAll = state.hasUnreadNotifications && !marking
        ? () => unawaited(_markAllRead())
        : null;

    return ShellScreen(
      title: l10n.shellInbox,
      // It spans all of them.
      showWorkspaceSwitcher: false,
      subtitle: switch (state.waitingCount) {
        final count? => l10n.inbUnreadCount(count),
        null => null,
      },
      actions: [
        if (context.windowClass == WindowClass.compact)
          TTIconButton(
            icon: AppIcons.check,
            label: l10n.notificationsMarkAllRead,
            onPressed: onMarkAll,
          )
        else
          TTButton(
            label: l10n.notificationsMarkAllRead,
            variant: TTButtonVariant.ghost,
            icon: AppIcons.check,
            loading: marking,
            onPressed: onMarkAll,
          ),
      ],
      onRefresh: () => _inbox.refresh(),
      slivers: _slivers(l10n, state),
    );
  }

  List<Widget> _slivers(AppLocalizations l10n, InboxUiState state) {
    final invitations = state.invitations;
    final notifications = state.notifications;
    final invitationRows = _invitationRows.update(
      invitations.items,
      quiet: _answered.contains,
    );
    final notificationRows = _notificationRows.update(notifications.items);

    if (!state.hasContent && !state.isLoading) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: state.hasFailure
              ? _failure(l10n, state)
              : TTEmptyState(
                  fill: true,
                  icon: AppIcons.inbox,
                  title: l10n.inbEmpty,
                  message: l10n.inbEmptyMessage,
                ),
        ),
      ];
    }

    return [
      if (invitations.failed)
        _banner(l10n.inbInvitationsError, _inbox.retryInvitations),
      if (invitationRows.isNotEmpty)
        _invitations(l10n, invitationRows, count: invitations.items!.length),
      if (notifications.failed)
        _banner(l10n.inbNotificationsError, _inbox.retryNotifications),
      if (notifications.isLoading ||
          (invitations.isLoading && !notifications.hasItems))
        const _Column(sliver: SliverToBoxAdapter(child: TTSkeletonList())),
      if (notifications.hasItems)
        ..._notifications(
          l10n,
          notificationRows,
          count: notifications.items!.length,
          truncated: state.isTruncated,
        ),
    ];
  }

  /// Nothing to show, and at least one of the lists did not load.
  Widget _failure(AppLocalizations l10n, InboxUiState state) {
    final (message, retry) = switch ((
      state.invitations.failed,
      state.notifications.failed,
    )) {
      (true, false) => (l10n.inbInvitationsError, _inbox.retryInvitations),
      (false, true) => (l10n.inbNotificationsError, _inbox.retryNotifications),
      _ => (l10n.inbError, () => unawaited(_inbox.refresh())),
    };
    return TTErrorState(message: message, onRetry: retry, fill: true);
  }

  Widget _banner(String message, VoidCallback onRetry) => _Column(
    sliver: SliverToBoxAdapter(
      child: TTBanner(
        message: message,
        tone: TTBannerTone.caution,
        actionLabel: context.l10n.retryLabel,
        onAction: onRetry,
      ),
    ),
  );

  Widget _invitations(
    AppLocalizations l10n,
    List<PendingAssignmentModel> invitations, {
    required int count,
  }) {
    final now = ref.watch(nowProvider);
    return _Section(
      title: l10n.inbInvitations,
      count: count,
      ids: [for (final invitation in invitations) invitation.id],
      phaseOf: _invitationRows.phaseOf,
      itemBuilder: (_, i) {
        final invitation = invitations[i];
        return InboxInvitationRow(
          invitation: invitation,
          now: now,
          onJoin: (workspace) => _join(invitation, workspace),
          onDecline: (workspace) => _decline(invitation, workspace),
          onRemove: () => _remove(invitation),
          onRetry: () => _inbox.retryWorkspace(invitation.workspaceId),
        );
      },
    );
  }

  List<Widget> _notifications(
    AppLocalizations l10n,
    List<AppNotificationModel> notifications, {
    required int count,
    required bool truncated,
  }) {
    final now = ref.watch(nowProvider);
    final workspaces = ref.watch(workspacesProvider).value ?? const [];
    // With a single workspace its name says nothing.
    final names = workspaces.length < 2
        ? const <String, String>{}
        : {for (final w in workspaces) w.id: w.name};
    final today = <AppNotificationModel>[];
    final earlier = <AppNotificationModel>[];
    for (final notification in notifications) {
      (isInboxToday(notification.createdAt, now) ? today : earlier).add(
        notification,
      );
    }

    return [
      for (final (title, items) in [
        (l10n.shellToday, today),
        (l10n.inbEarlier, earlier),
      ])
        if (items.isNotEmpty)
          _Section(
            key: ValueKey(title),
            title: title,
            ids: [for (final item in items) item.id],
            phaseOf: _notificationRows.phaseOf,
            itemBuilder: (_, i) => InboxNotificationRow(
              notification: items[i],
              now: now,
              workspaceName: names[items[i].workspaceId],
              onOpen: () => _open(items[i]),
              onMarkRead: () => unawaited(_markRead(items[i])),
            ),
          ),
      if (truncated)
        _Column(
          sliver: SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: AppBreakpoints.margin(context),
              ),
              child: Text(
                l10n.inbLatest(count),
                style: context.type.caption.tabular,
              ),
            ),
          ),
        ),
    ];
  }
}

/// A sticky header and its rows.
class _Section extends StatelessWidget {
  const _Section({
    super.key,
    required this.title,
    required this.ids,
    required this.phaseOf,
    required this.itemBuilder,
    this.count,
  });

  final String title;
  final int? count;

  /// One per row, in order.
  final List<String> ids;
  final LiveRowPhase Function(String id) phaseOf;
  final IndexedWidgetBuilder itemBuilder;

  @override
  Widget build(BuildContext context) {
    final indexes = {for (final (i, id) in ids.indexed) id: i};
    return _Column(
      sliver: SliverMainAxisGroup(
        slivers: [
          TTStickySectionHeader(title: title, count: count),
          SliverList.builder(
            itemCount: ids.length,
            // A new row at the top must not take over the state of the others.
            findChildIndexCallback: (key) =>
                indexes[(key as ValueKey<String>).value],
            itemBuilder: (context, i) => LiveRow(
              key: ValueKey(ids[i]),
              phase: phaseOf(ids[i]),
              child: itemBuilder(context, i),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpace.x6)),
        ],
      ),
    );
  }
}

/// Caps [sliver] at the reading width from the start edge, in line with the
/// title of the screen.
class _Column extends StatelessWidget {
  const _Column({required this.sliver});

  final Widget sliver;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final spare =
          constraints.crossAxisExtent - AppBreakpoints.readingMaxWidth;
      return SliverPadding(
        padding: EdgeInsetsDirectional.only(end: spare > 0 ? spare : 0),
        sliver: sliver,
      );
    },
  );
}
