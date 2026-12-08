import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/components/app_dialog.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/utils/display_formatters.dart';
import 'package:teamtasks/ui/core/widgets/app_avatar.dart';
import 'package:teamtasks/ui/core/widgets/app_back_button.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_view_model.dart';

class TaskDetailScreen extends ConsumerStatefulWidget {
  const TaskDetailScreen({super.key, required this.task});

  final TaskModel task;

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  final _reasonCtrl = TextEditingController();

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  DateTime? _parseMetaDate(Map<String, dynamic>? meta, String key) {
    final raw = meta?[key];
    if (raw is! String || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  String _memberName(List<WorkspaceMemberModel> members, String? uid) {
    if (uid == null || uid.isEmpty) return 'غير محدد';
    final match = members.where((m) => m.uid == uid).firstOrNull;
    if (match != null) {
      return match.displayName.orPlaceholder('عضو غير متاح');
    }
    return 'عضو غير متاح';
  }

  @override
  Widget build(BuildContext context) {
    final task = ref.watch(taskByIdProvider(widget.task.id)).value ?? widget.task;
    final currentUser = ref.watch(authStateProvider).value;
    final workspace = ref.watch(selectedWorkspaceProvider);
    final members = workspace == null
        ? const <WorkspaceMemberModel>[]
        : (ref.watch(workspaceMembersProvider(workspace.id)).value ??
            const <WorkspaceMemberModel>[]);
    final uiState = ref.watch(taskDetailViewModelProvider(task.id));
    final vm = ref.read(taskDetailViewModelProvider(task.id).notifier);

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final statusColor = task.taskStatus.color(context);
    final priorityColor = task.priority.color(context);
    final rejectionReason = TaskDetailViewModel.rejectionReasonOf(task);
    final canSubmit = TaskDetailViewModel.canCurrentUserSubmit(
      task,
      currentUser?.uid,
    );
    final canReview = TaskDetailViewModel.canCurrentUserReview(
      task,
      currentUser?.uid,
    );

    final submittedAt = _parseMetaDate(task.meta, 'lastSubmittedAt');
    final completedAt = _parseMetaDate(task.meta, 'completedAt');
    final rejectedAt = _parseMetaDate(task.meta, 'rejectedAt');

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(
          task.title.orPlaceholder('تفاصيل المهمة'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [_buildActions(task, uiState.isBusy)],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md + MediaQuery.viewPaddingOf(context).bottom,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (rejectionReason != null) ...[
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: semantic.danger.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        border: Border.all(
                          color: semantic.danger.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.report_problem_rounded,
                            color: semantic.danger,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'سبب الرفض',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: semantic.danger,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  rejectionReason,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _TagPill(
                                label: task.priority.label,
                                color: priorityColor,
                              ),
                              _TagPill(
                                label: task.taskStatus.label,
                                color: statusColor,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'التفاصيل',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: semantic.textMuted,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          SelectableText(
                            task.description.trim().isEmpty
                                ? 'لا يوجد وصف إضافي لهذه المهمة.'
                                : task.description,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.6,
                            ),
                          ),
                          Divider(
                            height: AppSpacing.lg,
                            color: semantic.borderSubtle,
                          ),
                          Wrap(
                            spacing: AppSpacing.lg,
                            runSpacing: AppSpacing.sm,
                            children: [
                              _MetaItem(
                                icon: Icons.person_outline_rounded,
                                label: 'المنشئ',
                                value: _memberName(members, task.creatorId),
                              ),
                              _MetaItem(
                                icon: Icons.assignment_ind_outlined,
                                label: 'المسند إليه حالياً',
                                value: _memberName(members, task.assigneeId),
                              ),
                              _MetaItem(
                                icon: Icons.calendar_today_rounded,
                                label: 'تاريخ الإنشاء',
                                value: DisplayFormatters.formatDateTime(
                                  task.createdAt,
                                ),
                              ),
                              if (submittedAt != null)
                                _MetaItem(
                                  icon: Icons.upload_file_rounded,
                                  label: 'آخر تسليم',
                                  value: DisplayFormatters.formatDateTime(
                                    submittedAt,
                                  ),
                                ),
                              if (rejectedAt != null)
                                _MetaItem(
                                  icon: Icons.cancel_outlined,
                                  label: 'تاريخ الرفض',
                                  value: DisplayFormatters.formatDateTime(
                                    rejectedAt,
                                  ),
                                ),
                              if (completedAt != null)
                                _MetaItem(
                                  icon: Icons.task_alt_rounded,
                                  label: 'تاريخ الاكتمال',
                                  value: DisplayFormatters.formatDateTime(
                                    completedAt,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (canSubmit) ...[
                    const SizedBox(height: AppSpacing.md),
                    AppPrimaryButton(
                      label: task.taskStatus == TaskStatus.rejected
                          ? 'إعادة إرسال للمراجعة'
                          : 'وضع علامة كمنتهية (أرسل للمراجعة)',
                      icon: Icons.send_rounded,
                      isLoading: uiState.isBusy,
                      onPressed: () async {
                        FocusManager.instance.primaryFocus?.unfocus();
                        final ok = await vm.submitForReviewOrComplete(task);
                        if (ok) {
                          AppHaptics.medium();
                          if (context.mounted) {
                            ref.read(routerProvider).pop();
                          }
                        }
                      },
                    ),
                  ],
                  if (canReview) ...[
                    const SizedBox(height: AppSpacing.md),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'قرار المراجع',
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            TextField(
                              controller: _reasonCtrl,
                              maxLines: 4,
                              enabled: !uiState.isBusy,
                              decoration: const InputDecoration(
                                labelText: 'ملاحظات (عند الرفض)',
                                alignLabelWithHint: true,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final approveBtn = FilledButton.icon(
                                  onPressed: uiState.isBusy
                                      ? null
                                      : () async {
                                          FocusManager.instance.primaryFocus
                                              ?.unfocus();
                                          final ok = await vm.approveTask(task);
                                          if (ok) {
                                            AppHaptics.medium();
                                            if (context.mounted) {
                                              ref.read(routerProvider).pop();
                                            }
                                          }
                                        },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: semantic.success,
                                    foregroundColor: Colors.white,
                                  ),
                                  icon: const Icon(Icons.check_rounded, size: 20),
                                  label: const Text('موافقة'),
                                );
                                final rejectBtn = AppDangerButton(
                                  label: 'رفض',
                                  icon: Icons.close_rounded,
                                  isLoading: uiState.isBusy,
                                  onPressed: () async {
                                    FocusManager.instance.primaryFocus
                                        ?.unfocus();
                                    final ok = await vm.rejectTask(
                                      task,
                                      _reasonCtrl.text,
                                    );
                                    if (ok) {
                                      AppHaptics.medium();
                                      if (context.mounted) {
                                        ref.read(routerProvider).pop();
                                      }
                                    }
                                  },
                                );
                                if (constraints.maxWidth < 340) {
                                  return Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      approveBtn,
                                      const SizedBox(height: AppSpacing.xs),
                                      rejectBtn,
                                    ],
                                  );
                                }
                                return Row(
                                  children: [
                                    Expanded(child: approveBtn),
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
                  ],
                  if (!canSubmit &&
                      !canReview &&
                      task.taskStatus.isPendingReview) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest.withValues(
                          alpha: 0.5,
                        ),
                        borderRadius: BorderRadius.circular(AppRadii.md),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.hourglass_top_rounded,
                            color: semantic.warning,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          const Expanded(
                            child: Text('هذه المهمة بانتظار قرار المراجع.'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActions(TaskModel task, bool isBusy) {
    final permsAsync = ref.watch(currentUserPermissionsProvider);
    final semantic = context.semanticColors;

    return permsAsync.when(
      data: (perms) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (perms.tasks.edit)
              IconButton(
                tooltip: 'تعديل المهمة',
                icon: Icon(Icons.edit_rounded, color: semantic.info),
                onPressed: isBusy
                    ? null
                    : () => ref
                        .read(routerProvider)
                        .push(AppRoutes.editTask(task.id), extra: task),
              ),
            if (task.taskStatus.isCompleted && perms.tasks.add)
              IconButton(
                tooltip: 'إعادة إسناد المهمة',
                icon: Icon(Icons.redo_rounded, color: semantic.success),
                onPressed: isBusy ? null : () => _showReassignDialog(task),
              ),
            if (perms.tasks.delete)
              IconButton(
                tooltip: 'حذف المهمة',
                icon: Icon(Icons.delete_rounded, color: semantic.danger),
                onPressed: isBusy ? null : () => _confirmDelete(task),
              ),
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }

  void _confirmDelete(TaskModel task) {
    FocusManager.instance.primaryFocus?.unfocus();
    final danger = context.semanticColors.danger;
    showAppDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف المهمة'),
        content: const Text(
          'هل أنت متأكد من حذف هذه المهمة؟ لا يمكن التراجع عن هذا الإجراء.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              final ok = await ref
                  .read(taskDetailViewModelProvider(task.id).notifier)
                  .deleteTask(task.id);
              if (ok) {
                AppHaptics.medium();
                if (mounted) {
                  ref.read(routerProvider).pop();
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: danger),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  Future<void> _showReassignDialog(TaskModel task) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final workspace = ref.read(selectedWorkspaceProvider);
    if (workspace == null) return;

    try {
      final vm = ref.read(taskDetailViewModelProvider(task.id).notifier);
      final eligibleMembers = await vm.loadEligibleReassignMembers(workspace);
      if (!mounted) return;

      if (eligibleMembers.isEmpty) {
        Toast.warning(
          'لا يوجد أعضاء متاحون',
          message: 'لا توجد أشخاص يمكنك إسناد المهام إليهم.',
        );
        return;
      }

      final defaultIndex = eligibleMembers.indexWhere(
        (m) => m.uid == task.assigneeId,
      );
      String selectedUid = defaultIndex >= 0
          ? eligibleMembers[defaultIndex].uid
          : eligibleMembers.first.uid;

      showAppDialog(
        context: context,
        builder: (dialogContext) {
          var isSubmitting = false;
          return StatefulBuilder(
            builder: (dialogContext, setDialogState) => AlertDialog(
              title: const Text('إعادة إسناد المهمة'),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: RadioGroup<String>(
                    groupValue: selectedUid,
                    onChanged: (value) {
                      if (isSubmitting || value == null) return;
                      setDialogState(() => selectedUid = value);
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'اختر الشخص الذي تريد إعادة إسناد المهمة إليه:',
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ...eligibleMembers.map((member) {
                          final roleName =
                              workspace.roles?[member.roleId] ?? 'بدون مسمى';
                          final isSelected = selectedUid == member.uid;
                          final scheme = Theme.of(dialogContext).colorScheme;

                          return Container(
                            margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected
                                    ? scheme.primary
                                    : scheme.outlineVariant,
                                width: isSelected ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(AppRadii.sm),
                              color: isSelected
                                  ? scheme.primaryContainer.withValues(
                                      alpha: 0.35,
                                    )
                                  : null,
                            ),
                            child: RadioListTile<String>(
                              value: member.uid,
                              secondary: AppAvatar(
                                name: member.displayName,
                                imageUrl: member.pfp,
                                radius: 18,
                              ),
                              title: Text(
                                member.displayName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(roleName),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('إلغاء'),
                ),
                FilledButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          setDialogState(() => isSubmitting = true);
                          final ok = await vm.reassignTask(
                            task: task,
                            newAssigneeId: selectedUid,
                          );
                          if (!dialogContext.mounted) return;
                          if (ok) {
                            AppHaptics.medium();
                            Navigator.of(dialogContext).pop();
                            if (mounted) ref.read(routerProvider).pop();
                          } else {
                            setDialogState(() => isSubmitting = false);
                          }
                        },
                  child: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('إسناد'),
                ),
              ],
            ),
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      debugPrint('reassign dialog load error: $e');
      Toast.error('تعذّر تحميل الأعضاء', message: describeAuthError(e).message);
    }
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: semantic.textMuted),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: semantic.textMuted,
              ),
            ),
            Text(value, style: theme.textTheme.bodySmall),
          ],
        ),
      ],
    );
  }
}
