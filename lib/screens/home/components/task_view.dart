import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/features/home/view_models/tasks_list_view_model.dart';

class TaskView extends ConsumerStatefulWidget {
  const TaskView({
    super.key,
    required this.listKey,
    required this.tasks,
    required this.title,
    required this.workspaceName,
    required this.emptyMessage,
    required this.emptyIcon,
    this.filter,
    this.highlightPendingReview = false,
  });

  final String listKey;
  final AsyncValue<List<TaskModel>> tasks;
  final String title;
  final String workspaceName;
  final String emptyMessage;
  final IconData emptyIcon;
  final List<TaskModel> Function(List<TaskModel>)? filter;
  final bool highlightPendingReview;

  @override
  ConsumerState<TaskView> createState() => _TaskViewState();
}

class _TaskViewState extends ConsumerState<TaskView> {
  late final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(tasksListViewModelProvider(widget.listKey));
    final vm = ref.read(tasksListViewModelProvider(widget.listKey).notifier);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    widget.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: TextField(
              controller: _searchCtrl,
              onChanged: vm.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'ابحث في المهام...',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: semantic.textMuted,
                ),
                suffixIcon: ui.searchQuery.isNotEmpty
                    ? IconButton(
                        tooltip: 'مسح البحث',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          vm.setSearchQuery('');
                        },
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: const Text('الكل'),
                    selected: ui.priorityFilter == null,
                    onSelected: (_) => vm.setPriorityFilter(null),
                  ),
                ),
                for (final p in TaskPriority.values)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(p.label),
                      selected: ui.priorityFilter == p,
                      onSelected: (_) => vm.setPriorityFilter(p),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                final value = widget.tasks.value;
                if (value == null) {
                  if (widget.tasks.hasError) {
                    return _buildEmptyState(
                      context,
                      'تعذّر تحميل المهام',
                      Icons.cloud_off_rounded,
                    );
                  }
                  return const Center(child: CircularProgressIndicator());
                }

                final baseTasks =
                    widget.filter != null ? widget.filter!(value) : value;
                if (baseTasks.isEmpty) {
                  return _buildEmptyState(
                    context,
                    widget.emptyMessage,
                    widget.emptyIcon,
                  );
                }

                final filtered = TasksListViewModel.applyFilters(
                  baseTasks,
                  query: ui.searchQuery,
                  priority: ui.priorityFilter,
                );
                if (filtered.isEmpty) {
                  return _buildEmptyState(
                    context,
                    'لا توجد مهام مطابقة للبحث أو التصفية',
                    Icons.filter_list_off_rounded,
                  );
                }

                return _buildGroupedList(context, filtered, ui, vm);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String message, IconData icon) {
    final semantic = context.semanticColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: semantic.textMuted.withValues(alpha: 0.45)),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: semantic.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupedList(
    BuildContext context,
    List<TaskModel> tasks,
    TasksListUiState ui,
    TasksListViewModel vm,
  ) {
    final currentUid = ref.watch(authStateProvider).value?.uid;
    final semantic = context.semanticColors;

    final awaitingMyReview = widget.highlightPendingReview && currentUid != null
        ? tasks
              .where(
                (t) =>
                    t.taskStatus.isPendingReview && t.assigneeId == currentUid,
              )
              .toList()
        : const <TaskModel>[];

    final awaitingIds = awaitingMyReview.map((t) => t.id).toSet();

    final worked = tasks
        .where(
          (t) =>
              !awaitingIds.contains(t.id) &&
              (t.taskStatus == TaskStatus.assigned ||
                  t.taskStatus == TaskStatus.underReview),
        )
        .toList();
    final pending = tasks
        .where(
          (t) =>
              !awaitingIds.contains(t.id) &&
              t.taskStatus == TaskStatus.submittedForReview,
        )
        .toList();
    final rejected = tasks
        .where(
          (t) =>
              !awaitingIds.contains(t.id) &&
              t.taskStatus == TaskStatus.rejected,
        )
        .toList();
    final completed = tasks
        .where(
          (t) =>
              !awaitingIds.contains(t.id) &&
              t.taskStatus == TaskStatus.completed,
        )
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1080
            ? 3
            : (constraints.maxWidth >= 700 ? 2 : 1);

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            88,
          ),
          children: [
            if (awaitingMyReview.isNotEmpty)
              _buildSection(
                context,
                title: 'بانتظار مراجعتك',
                tasks: awaitingMyReview,
                dotColor: Theme.of(context).colorScheme.primary,
                columns: columns,
                maxWidth: constraints.maxWidth - AppSpacing.md * 2,
                isExpanded: ui.isExpanded('awaiting_review'),
                onToggle: () => vm.toggleSection('awaiting_review'),
              ),
            if (worked.isNotEmpty)
              _buildSection(
                context,
                title: 'جاري العمل',
                tasks: worked,
                dotColor: semantic.info,
                columns: columns,
                maxWidth: constraints.maxWidth - AppSpacing.md * 2,
                isExpanded: ui.isExpanded('worked'),
                onToggle: () => vm.toggleSection('worked'),
              ),
            if (pending.isNotEmpty)
              _buildSection(
                context,
                title: 'قيد المراجعة',
                tasks: pending,
                dotColor: semantic.warning,
                columns: columns,
                maxWidth: constraints.maxWidth - AppSpacing.md * 2,
                isExpanded: ui.isExpanded('pending'),
                onToggle: () => vm.toggleSection('pending'),
              ),
            if (rejected.isNotEmpty)
              _buildSection(
                context,
                title: 'مرفوضة',
                tasks: rejected,
                dotColor: semantic.danger,
                columns: columns,
                maxWidth: constraints.maxWidth - AppSpacing.md * 2,
                isExpanded: ui.isExpanded('rejected'),
                onToggle: () => vm.toggleSection('rejected'),
              ),
            if (completed.isNotEmpty)
              _buildSection(
                context,
                title: 'مكتملة',
                tasks: completed,
                dotColor: semantic.success,
                columns: columns,
                maxWidth: constraints.maxWidth - AppSpacing.md * 2,
                isExpanded: ui.isExpanded('completed'),
                onToggle: () => vm.toggleSection('completed'),
              ),
          ],
        );
      },
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<TaskModel> tasks,
    required Color dotColor,
    required int columns,
    required double maxWidth,
    required bool isExpanded,
    required VoidCallback onToggle,
  }) {
    final semantic = context.semanticColors;
    final reduce = MediaQuery.disableAnimationsOf(context);
    const spacing = AppSpacing.sm;
    final itemWidth = columns <= 1
        ? maxWidth
        : ((maxWidth - spacing * (columns - 1)) / columns).clamp(
            200.0,
            double.infinity,
          );

    final sectionBody = isExpanded
        ? Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: columns == 1
                ? Column(
                    children: [
                      for (final t in tasks)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.sm,
                          ),
                          child: TaskItem(task: t),
                        ),
                    ],
                  )
                : Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final t in tasks)
                        SizedBox(
                          width: itemWidth,
                          child: TaskItem(task: t),
                        ),
                    ],
                  ),
          )
        : const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(AppRadii.sm),
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.sm,
              horizontal: AppSpacing.xxs,
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  '(${tasks.length})',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: semantic.textMuted),
                ),
                const Spacer(),
                Icon(
                  isExpanded
                      ? Icons.expand_more_rounded
                      : Icons.chevron_left_rounded,
                  size: 20,
                  color: semantic.textMuted,
                ),
              ],
            ),
          ),
        ),
        if (reduce)
          sectionBody
        else
          AnimatedSize(
            duration: AppDurations.medium,
            curve: Curves.easeOutCubic,
            child: sectionBody,
          ),
      ],
    );
  }
}

class TaskItem extends ConsumerWidget {
  const TaskItem({super.key, required this.task});

  final TaskModel task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspace = ref.watch(selectedWorkspaceProvider);
    final membersAsync = workspace != null
        ? ref.watch(workspaceMembersProvider(workspace.id))
        : const AsyncValue<List<WorkspaceMemberModel>>.loading();

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final priority = task.priority;
    final status = task.taskStatus;
    final priorityColor = priority.color(context);
    final statusColor = status.color(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.taskDetail(task.id), extra: task),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: priorityColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Text(
                      priority.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: priorityColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 18,
                child: membersAsync.when(
                  data: (members) {
                    final assignee = members
                        .where((m) => m.uid == task.assigneeId)
                        .firstOrNull;
                    if (assignee == null) return const SizedBox.shrink();
                    final roleName =
                        workspace?.roles?[assignee.roleId] ?? 'بدون دور';
                    return Text(
                      '${assignee.displayName} - $roleName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                ),
              ),
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  task.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: semantic.textMuted,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Text(
                      status.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                  Text(
                    intl.DateFormat('yyyy/MM/dd HH:mm').format(task.createdAt),
                    style: TextStyle(
                      fontSize: 11,
                      color: semantic.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
