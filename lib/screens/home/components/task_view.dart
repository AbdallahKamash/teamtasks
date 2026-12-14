import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/network_status_service.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/utils/display_formatters.dart';
import 'package:teamtasks/ui/core/widgets/app_avatar.dart';
import 'package:teamtasks/ui/core/widgets/app_skeleton.dart';
import 'package:teamtasks/ui/features/home/view_models/tasks_list_view_model.dart';

/// Triggers haptic feedback, re-checks network status, and invalidates
/// workspace task and member streams cleanly without blocking offline UI.
Future<void> triggerTaskRefresh(
  WidgetRef ref,
  String workspaceId,
  VoidCallback invalidateTasks,
) async {
  unawaited(AppHaptics.light());
  invalidateTasks();
  ref.invalidate(workspaceMembersProvider(workspaceId));
  await ref.read(networkStatusProvider.notifier).recheck();
}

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
    this.onRefresh,
    this.onRetry,
    this.scrollController,
  });

  final String listKey;
  final AsyncValue<List<TaskModel>> tasks;
  final String title;
  final String workspaceName;
  final String emptyMessage;
  final IconData emptyIcon;
  final List<TaskModel> Function(List<TaskModel>)? filter;
  final bool highlightPendingReview;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onRetry;
  final ScrollController? scrollController;

  @override
  ConsumerState<TaskView> createState() => _TaskViewState();
}

class _TaskViewState extends ConsumerState<TaskView> {
  late final TextEditingController _searchCtrl = TextEditingController();
  final GlobalKey _allChipKey = GlobalKey();
  late final Map<TaskPriority, GlobalKey> _priorityChipKeys = {
    for (final p in TaskPriority.values) p: GlobalKey(),
  };

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _scrollChipIntoView(GlobalKey key, bool reduceMotion) {
    final chipCtx = key.currentContext;
    if (chipCtx == null) return;
    Scrollable.ensureVisible(
      chipCtx,
      duration: reduceMotion ? Duration.zero : AppDurations.fast,
      curve: Curves.easeOutCubic,
      alignment: 0.3,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
              textInputAction: TextInputAction.search,
              onChanged: vm.setSearchQuery,
              decoration: InputDecoration(
                hintText: l10n.tasksSearchHint,
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: semantic.textMuted,
                ),
                suffixIcon: ui.searchQuery.isNotEmpty
                    ? IconButton(
                        tooltip: l10n.searchClearTooltip,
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
            child: Builder(
              builder: (context) {
                final reduce = MediaQuery.disableAnimationsOf(context);
                final textDir = Directionality.of(context);
                return ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (bounds) => const LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: [
                      Colors.white,
                      Colors.white,
                      Colors.transparent,
                    ],
                    stops: [0.0, 0.92, 1.0],
                  ).createShader(bounds, textDirection: textDir),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                            key: _allChipKey,
                            label: Text(l10n.allLabel),
                            selected: ui.priorityFilter == null,
                            onSelected: (_) {
                              unawaited(AppHaptics.selection());
                              vm.setPriorityFilter(null);
                              _scrollChipIntoView(_allChipKey, reduce);
                            },
                          ),
                        ),
                        for (final p in TaskPriority.values)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: ChoiceChip(
                              key: _priorityChipKeys[p],
                              label: Text(p.localizedLabel(l10n)),
                              selected: ui.priorityFilter == p,
                              onSelected: (_) {
                                unawaited(AppHaptics.selection());
                                vm.setPriorityFilter(p);
                                _scrollChipIntoView(_priorityChipKeys[p]!, reduce);
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                final reduce = MediaQuery.disableAnimationsOf(context);
                final value = widget.tasks.value;
                final Widget content;
                if (value == null) {
                  if (widget.tasks.hasError) {
                    content = _buildEmptyState(
                      context,
                      key: const ValueKey('error'),
                      message: l10n.tasksLoadError,
                      icon: Icons.cloud_off_rounded,
                      showRetry: true,
                    );
                  } else {
                    content = const TaskListSkeleton(key: ValueKey('loading'));
                  }
                } else {
                  final baseTasks = widget.filter != null
                      ? widget.filter!(value)
                      : value;
                  if (baseTasks.isEmpty) {
                    content = _buildEmptyState(
                      context,
                      key: const ValueKey('empty'),
                      message: widget.emptyMessage,
                      icon: widget.emptyIcon,
                    );
                  } else {
                    final filtered = TasksListViewModel.applyFilters(
                      baseTasks,
                      query: ui.searchQuery,
                      priority: ui.priorityFilter,
                    );
                    if (filtered.isEmpty) {
                      content = _buildEmptyState(
                        context,
                        key: const ValueKey('no_match'),
                        message: l10n.tasksNoFilterMatches,
                        icon: Icons.filter_list_off_rounded,
                      );
                    } else {
                      content = KeyedSubtree(
                        key: const ValueKey('list'),
                        child: _buildGroupedList(context, filtered, ui, vm),
                      );
                    }
                  }
                }

                return AnimatedSwitcher(
                  duration: reduce ? Duration.zero : AppDurations.fast,
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: content,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context, {
    Key? key,
    required String message,
    required IconData icon,
    bool showRetry = false,
  }) {
    final l10n = context.l10n;
    final semantic = context.semanticColors;
    final retryHandler = widget.onRetry ??
        (widget.onRefresh != null ? () => widget.onRefresh!() : null);

    final body = LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          controller: widget.scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg + MediaQuery.viewPaddingOf(context).bottom,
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
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 64,
                    color: semantic.textMuted.withValues(alpha: 0.45),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: semantic.textMuted,
                        ),
                  ),
                  if (showRetry && retryHandler != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    OutlinedButton.icon(
                      onPressed: retryHandler,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(l10n.retryLabel),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );

    if (widget.onRefresh == null) {
      return KeyedSubtree(key: key, child: body);
    }

    return RefreshIndicator.adaptive(
      key: key,
      onRefresh: widget.onRefresh!,
      child: body,
    );
  }

  Widget _buildGroupedList(
    BuildContext context,
    List<TaskModel> tasks,
    TasksListUiState ui,
    TasksListViewModel vm,
  ) {
    final l10n = context.l10n;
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
        final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

        final list = ListView(
          controller: widget.scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            88 + bottomInset,
          ),
          children: [
            if (awaitingMyReview.isNotEmpty)
              _buildSection(
                context,
                title: l10n.sectionAwaitingReview,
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
                title: l10n.sectionInProgress,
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
                title: l10n.sectionPendingReview,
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
                title: l10n.sectionRejected,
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
                title: l10n.sectionCompleted,
                tasks: completed,
                dotColor: semantic.success,
                columns: columns,
                maxWidth: constraints.maxWidth - AppSpacing.md * 2,
                isExpanded: ui.isExpanded('completed'),
                onToggle: () => vm.toggleSection('completed'),
              ),
          ],
        );

        if (widget.onRefresh == null) return list;
        return RefreshIndicator.adaptive(
          onRefresh: widget.onRefresh!,
          child: list,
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

    final l10n = context.l10n;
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
        onTap: () {
          unawaited(AppHaptics.light());
          unawaited(context.push(AppRoutes.taskDetail(task.id), extra: task));
        },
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
                      task.title.orPlaceholder(l10n.untitledTask),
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
                      priority.localizedLabel(l10n),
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
                height: 22,
                child: membersAsync.when(
                  data: (members) {
                    final assignee = members
                        .where((m) => m.uid == task.assigneeId)
                        .firstOrNull;
                    if (assignee == null) return const SizedBox.shrink();
                    final roleName =
                        workspace?.roles?[assignee.roleId].orPlaceholder(
                          l10n.noRole,
                        ) ??
                        l10n.noRole;
                    return Row(
                      children: [
                        AppAvatar(
                          name: assignee.displayName,
                          imageUrl: assignee.pfp,
                          radius: 10,
                          backgroundColor: scheme.primaryContainer,
                          foregroundColor: scheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${assignee.displayName.orPlaceholder(l10n.memberFallback)} · $roleName',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: scheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                ),
              ),
              if (task.description.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  task.description.orPlaceholder(),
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
                      status.localizedLabel(l10n),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                  Text(
                    DisplayFormatters.formatDateTime(task.createdAt),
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
