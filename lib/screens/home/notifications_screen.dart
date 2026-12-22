import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/notification_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/network_status_service.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/notification_model.dart';
import 'package:teamtasks/models/pending_assignment_model.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/screens/legacy_feedback.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';
import 'package:teamtasks/ui/core/utils/display_formatters.dart';
import 'package:teamtasks/ui/core/widgets/app_avatar.dart';
import 'package:teamtasks/ui/core/widgets/app_back_button.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/core/widgets/app_skeleton.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/notifications/notification_text.dart';
import 'package:teamtasks/ui/features/notifications/view_models/invitation_detail_view_model.dart';
import 'package:teamtasks/ui/features/notifications/view_models/notifications_view_model.dart';
import 'package:teamtasks/ui/features/notifications/views/widgets/decline_invitation_dialog.dart';

Future<void> _report(Future<ActionResult> action) async =>
    showFeedbackToast((await action).feedback);

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    unawaited(AppHaptics.light());
    ref.invalidate(pendingAssignmentsProvider);
    ref.invalidate(appNotificationsProvider);
    await ref.read(networkStatusProvider.notifier).recheck();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    ref.watch(currentUserDataProvider);
    final pendingAsync = ref.watch(pendingAssignmentsProvider);
    final appAsync = ref.watch(appNotificationsProvider);
    final uiState = ref.watch(notificationsViewModelProvider);
    final hasUnread = (appAsync.value ?? const []).any((n) => !n.isRead);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.notificationsTitle),
        actions: [
          if (hasUnread)
            TextButton(
              onPressed: uiState.isMarkingAllRead
                  ? null
                  : () {
                      unawaited(AppHaptics.selection());
                      unawaited(
                        _report(
                          ref
                              .read(notificationsViewModelProvider.notifier)
                              .markAllAsRead(),
                        ),
                      );
                    },
              child: uiState.isMarkingAllRead
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.notificationsMarkAllRead),
            ),
        ],
      ),
      body: SafeArea(child: _buildList(context, ref, pendingAsync, appAsync)),
    );
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<PendingAssignmentModel>> pending,
    AsyncValue<List<AppNotificationModel>> app,
  ) {
    final l10n = context.l10n;
    final semantic = context.semanticColors;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final hasCachedData = pending.hasValue || app.hasValue;
    if (!hasCachedData && (pending.isLoading || app.isLoading)) {
      return const NotificationListSkeleton();
    }

    if (!hasCachedData && (pending.hasError || app.hasError)) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_rounded, size: 56, color: semantic.danger),
              const SizedBox(height: AppSpacing.md),
              Text(l10n.notificationsLoadError),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: () => _refresh(ref),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(l10n.retryLabel),
              ),
            ],
          ),
        ),
      );
    }

    final items = <Object>[...?pending.value, ...?app.value]
      ..sort((a, b) {
        final da = a is PendingAssignmentModel
            ? a.createdAt
            : (a as AppNotificationModel).createdAt;
        final db = b is PendingAssignmentModel
            ? b.createdAt
            : (b as AppNotificationModel).createdAt;
        return db.compareTo(da);
      });

    if (items.isEmpty) {
      return RefreshIndicator.adaptive(
        onRefresh: () => _refresh(ref),
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg + bottomInset,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - AppSpacing.lg * 2).clamp(
                  0.0,
                  double.infinity,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.notifications_off_outlined,
                      size: 64,
                      color: semantic.textMuted,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.notificationsEmpty,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: semantic.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: RefreshIndicator.adaptive(
          onRefresh: () => _refresh(ref),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md + bottomInset,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              if (item is PendingAssignmentModel) {
                return _InvitationNotificationCard(assignment: item);
              }
              return _AppNotificationCard(
                notification: item as AppNotificationModel,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AppNotificationCard extends ConsumerWidget {
  const _AppNotificationCard({required this.notification});

  final AppNotificationModel notification;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final (icon, color) = notification.notificationType.visual(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final unread = !notification.isRead;
    final relatedTaskId = notification.relatedId;
    final canOpenTask = relatedTaskId != null && relatedTaskId.isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      color: unread ? scheme.primaryContainer.withValues(alpha: 0.22) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        side: BorderSide(
          color: unread
              ? scheme.primary.withValues(alpha: 0.45)
              : semantic.borderSubtle,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        onTap: () {
          unawaited(AppHaptics.selection());
          // Navigate first: a Firestore write only completes when the server
          // acknowledges it, so awaiting it would block the tap offline.
          if (canOpenTask) {
            unawaited(
              ref
                  .read(routerProvider)
                  .push(AppRoutes.taskDetail(relatedTaskId)),
            );
          }
          unawaited(
            ref
                .read(notificationsViewModelProvider.notifier)
                .markAsRead(notification),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification
                                .localizedTitle(l10n)
                                .orPlaceholder(l10n.notificationDefaultTitle),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: unread
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        if (unread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: scheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      notification
                          .localizedBody(l10n)
                          .orPlaceholder(l10n.notificationDefaultBody),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: semantic.textMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Text(
                          DisplayFormatters.formatRelative(
                            notification.createdAt,
                            l10n: l10n,
                          ),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: semantic.textMuted,
                          ),
                        ),
                        if (canOpenTask) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            l10n.notificationViewTask,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InvitationNotificationCard extends ConsumerWidget {
  const _InvitationNotificationCard({required this.assignment});

  final PendingAssignmentModel assignment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspaceAsync = ref.watch(
      workspaceByIdProvider(assignment.workspaceId),
    );
    final provider = invitationDetailViewModelProvider(assignment.id);
    final isBusy = ref.watch(provider);
    final vm = ref.read(provider.notifier);

    return workspaceAsync.when(
      data: (workspace) {
        if (workspace == null) return const SizedBox.shrink();

        final roleTitle =
            workspace.roles?[assignment.roleId] ?? assignment.roleId;
        final wsColor = ColorUtils.parseHexColor(workspace.color);
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final l10n = context.l10n;
        final semantic = context.semanticColors;

        return Card(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            onTap: isBusy
                ? null
                : () => ref
                      .read(routerProvider)
                      .push(
                        AppRoutes.invitationDetail(assignment.id),
                        extra: assignment,
                      ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AppAvatar(
                        name: workspace.name,
                        imageUrl: workspace.logoUrl,
                        radius: 24,
                        backgroundColor: wsColor,
                        foregroundColor: Colors.white,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              assignment.inviterName.orPlaceholder(
                                l10n.defaultUserName,
                              ),
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              l10n.notificationInviteFrom(
                                workspace.name.orPlaceholder(
                                  l10n.workspaceDefaultName,
                                ),
                              ),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: semantic.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    child: Text(
                      l10n.notificationRoleBadge(roleTitle),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final acceptBtn = AppPrimaryButton(
                        label: l10n.acceptLabel,
                        isLoading: isBusy,
                        onPressed: () {
                          unawaited(AppHaptics.medium());
                          unawaited(_report(vm.accept(assignment)));
                        },
                      );
                      final rejectBtn = AppDangerButton(
                        label: l10n.rejectLabel,
                        isLoading: isBusy,
                        onPressed: () async {
                          final confirmed = await confirmDeclineInvitation(
                            context,
                            workspaceName: workspace.name,
                          );
                          if (!confirmed) return;
                          unawaited(AppHaptics.medium());
                          unawaited(_report(vm.reject(assignment.id)));
                        },
                      );
                      if (constraints.maxWidth < 300) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            acceptBtn,
                            const SizedBox(height: AppSpacing.xs),
                            rejectBtn,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: acceptBtn),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(child: rejectBtn),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
      loading: () => const Card(
        margin: EdgeInsets.only(bottom: AppSpacing.sm),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              AppSkeletonBox(width: 48, height: 48, isCircle: true),
              SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSkeletonBox(width: 140, height: 14),
                    SizedBox(height: 8),
                    AppSkeletonBox(height: 11),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}
