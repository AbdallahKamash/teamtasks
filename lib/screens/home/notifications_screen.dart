import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/notification_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/models/notification_model.dart';
import 'package:teamtasks/models/pending_assignment_model.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';
import 'package:teamtasks/ui/core/widgets/app_avatar.dart';
import 'package:teamtasks/ui/core/widgets/app_back_button.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/features/notifications/view_models/notifications_view_model.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(currentUserDataProvider);
    final pendingAsync = ref.watch(pendingAssignmentsProvider);
    final appAsync = ref.watch(appNotificationsProvider);
    final uiState = ref.watch(notificationsViewModelProvider);
    final hasUnread = (appAsync.value ?? const []).any((n) => !n.isRead);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('التنبيهات'),
        actions: [
          if (hasUnread)
            TextButton(
              onPressed: uiState.isMarkingAllRead
                  ? null
                  : () => ref
                      .read(notificationsViewModelProvider.notifier)
                      .markAllAsRead(),
              child: uiState.isMarkingAllRead
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('تحديد الكل كمقروء'),
            ),
        ],
      ),
      body: SafeArea(
        child: _buildList(context, ref, pendingAsync, appAsync),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<PendingAssignmentModel>> pending,
    AsyncValue<List<AppNotificationModel>> app,
  ) {
    final semantic = context.semanticColors;
    final hasCachedData = pending.hasValue || app.hasValue;
    if (!hasCachedData && (pending.isLoading || app.isLoading)) {
      return const Center(child: CircularProgressIndicator());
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
              const Text('تعذّر تحميل التنبيهات حالياً'),
              const SizedBox(height: AppSpacing.sm),
              TextButton.icon(
                onPressed: () {
                  ref.invalidate(pendingAssignmentsProvider);
                  ref.invalidate(appNotificationsProvider);
                },
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    final items = <Object>[
      ...?pending.value,
      ...?app.value,
    ]..sort((a, b) {
        final da = a is PendingAssignmentModel
            ? a.createdAt
            : (a as AppNotificationModel).createdAt;
        final db = b is PendingAssignmentModel
            ? b.createdAt
            : (b as AppNotificationModel).createdAt;
        return db.compareTo(da);
      });

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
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
                'لا يوجد تنبيهات حالياً',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: semantic.textMuted,
                    ),
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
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
    );
  }
}

class _AppNotificationCard extends ConsumerWidget {
  const _AppNotificationCard({required this.notification});

  final AppNotificationModel notification;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (icon, color) = notification.notificationType.visual(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final unread = !notification.isRead;
    final relatedTaskId = notification.relatedId;
    final canOpenTask = relatedTaskId != null && relatedTaskId.isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      color: unread
          ? scheme.primaryContainer.withValues(alpha: 0.22)
          : null,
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
        onTap: () async {
          await ref
              .read(notificationsViewModelProvider.notifier)
              .markAsRead(notification);
          if (canOpenTask && context.mounted) {
            ref.read(routerProvider).push(AppRoutes.taskDetail(relatedTaskId));
          }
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
                            notification.title,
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
                      notification.body,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: semantic.textMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Text(
                          _timeAgo(notification.createdAt),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: semantic.textMuted,
                          ),
                        ),
                        if (canOpenTask) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'عرض المهمة',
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

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 0) return 'منذ ${diff.inDays} يوم';
    if (diff.inHours > 0) return 'منذ ${diff.inHours} ساعة';
    if (diff.inMinutes > 0) return 'منذ ${diff.inMinutes} دقيقة';
    return 'الآن';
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
    final uiState = ref.watch(notificationsViewModelProvider);
    final isBusy = uiState.isAssignmentBusy(assignment.id);
    final vm = ref.read(notificationsViewModelProvider.notifier);

    return workspaceAsync.when(
      data: (workspace) {
        if (workspace == null) return const SizedBox.shrink();

        final roleTitle =
            workspace.roles?[assignment.roleId] ?? assignment.roleId;
        final wsColor = ColorUtils.parseHexColor(workspace.color);
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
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
                              assignment.inviterName,
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              'يرغب في إضافتك إلى ${workspace.name}',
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
                      'الدور: $roleTitle',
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
                        label: 'قبول',
                        isLoading: isBusy,
                        onPressed: () => vm.acceptAssignment(assignment),
                      );
                      final rejectBtn = AppDangerButton(
                        label: 'رفض',
                        isLoading: isBusy,
                        onPressed: () => vm.rejectAssignment(assignment.id),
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
      loading: () => const SizedBox(
        height: 100,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}
