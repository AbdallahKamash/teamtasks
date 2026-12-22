import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/data/services/firestore_timeouts.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/services/task_query.dart';
import 'package:teamtasks/domain/services/task_sort.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_menu.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_tabs.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/shell/view_models/shell_view_model.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/shell_screen.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_view_model.dart';
import 'package:teamtasks/ui/features/tasks/view_models/tasks_list_view_model.dart';
import 'package:teamtasks/ui/features/tasks/views/quick_add_sheet.dart';
import 'package:teamtasks/ui/features/tasks/views/task_detail_screen.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/list/tasks_active_filters.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/list/tasks_filter_sheet.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/list/tasks_list_body.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/list/tasks_list_labels.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/list/tasks_list_row.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/list/tasks_search_field.dart';

/// Every task of the selected workspace that concerns the user.
///
/// With enough room the selected task is shown beside the list and named by
/// `?task=` in the location. Otherwise a task opens as a page of its own.
class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key, this.tab = TasksTab.mine});

  /// Changes while the screen is open, when a link picks another tab.
  final TasksTab tab;

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  static const double _listWidth = 400;
  static const double _minListWidth = 320;
  static const double _minDetailWidth = 360;

  final _scroll = ScrollController();

  /// Tasks with an action under way.
  final _busy = <String>{};

  /// A selection that no longer counts although the location still names it:
  /// the task was deleted, or belongs to the workspace shown before. The
  /// location stays as it is because the user may be elsewhere by now.
  String? _dismissed;

  TasksTab get _tab => widget.tab;

  @override
  void didUpdateWidget(TasksScreen old) {
    super.didUpdateWidget(old);
    if (old.tab == widget.tab) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // Navigation.

  void _select(String taskId) {
    setState(() => _dismissed = null);
    context.go(
      Uri(
        path: AppRoutes.tasks,
        queryParameters: {'tab': _tab.name, 'task': taskId},
      ).toString(),
    );
  }

  void _closeDetail() => context.go(AppRoutes.tasksTab(_tab));

  // Actions on a task. They report from this screen: the row may be gone by
  // the time an action ends.

  void _onAction(TaskModel task, TaskRowAction action, {required bool split}) {
    if (!mounted) return;
    switch (action) {
      case TaskRowAction.open when split:
        _select(task.id);
      case TaskRowAction.open:
        unawaited(context.push<void>(AppRoutes.taskDetail(task.id)));
      case TaskRowAction.edit:
        unawaited(context.push<void>(AppRoutes.taskEdit(task.id)));
      case TaskRowAction.submit:
        unawaited(_submit(task));
      case TaskRowAction.delete:
        unawaited(_delete(task));
    }
  }

  Future<void> _submit(TaskModel task) async {
    final l10n = context.l10n;
    final completes =
        ref
            .read(workspaceContextProvider(task.workspaceId))
            .value
            ?.completesDirectly ??
        false;
    await _run(
      task,
      (viewModel) => viewModel.submit(task),
      success: completes ? l10n.taskCompletedToast : l10n.taskSubmittedToast,
    );
  }

  Future<void> _delete(TaskModel task) async {
    final l10n = context.l10n;
    final confirmed = await showTTConfirm(
      context,
      title: l10n.tslDeleteTitle,
      message: l10n.tslDeleteMessage(task.title),
      confirmLabel: l10n.deleteLabel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final deleted = await _run(
      task,
      (viewModel) => viewModel.deleteTask(task),
      success: l10n.taskDeletedToast,
    );
    if (deleted && mounted) setState(() => _dismissed = task.id);
  }

  /// The view model itself tells the user about a failure.
  Future<bool> _run(
    TaskModel task,
    Future<bool> Function(TaskDetailViewModel viewModel) action, {
    required String success,
  }) async {
    if (!_busy.add(task.id)) return false;
    final provider = taskDetailViewModelProvider(task.id);
    // Keeps the view model alive until the action ends.
    final subscription = ref.listenManual(provider, (_, _) {});
    try {
      final done = await action(ref.read(provider.notifier));
      if (done && mounted) TTSnackbar.success(context, success);
      return done;
    } on NoReviewerAvailable {
      if (mounted) TTSnackbar.error(context, context.l10n.tslNoReviewer);
      return false;
    } finally {
      subscription.close();
      _busy.remove(task.id);
    }
  }

  // Loading.

  void _retry(String workspaceId) => ref.invalidate(switch (_tab) {
    TasksTab.mine => myOpenTasksProvider(workspaceId),
    TasksTab.assigned => assignedByMeOpenTasksProvider(workspaceId),
    TasksTab.done => doneTasksProvider(workspaceId),
  });

  Future<void> _refresh(String workspaceId) async {
    try {
      final Future<Object?> loaded = switch (_tab) {
        TasksTab.mine => ref.refresh(myOpenTasksProvider(workspaceId).future),
        TasksTab.assigned => ref.refresh(
          assignedByMeOpenTasksProvider(workspaceId).future,
        ),
        TasksTab.done => ref.refresh(doneTasksProvider(workspaceId).future),
      };
      await loaded.withReadTimeout();
    } on Object {
      if (!mounted) return;
      final view = ref.read(
        tasksListViewProvider((workspaceId: workspaceId, tab: _tab)),
      );
      // Without tasks to show, the list itself says so.
      if (view.hasValue) {
        TTSnackbar.error(context, context.l10n.tasksLoadError);
      }
    }
  }

  void _loadMore(String workspaceId) =>
      unawaited(ref.read(doneTasksProvider(workspaceId).notifier).loadMore());

  /// Loads more finished tasks when less than a screen of them is left below,
  /// which includes a filtered list too short to scroll. After an error only
  /// the user tries again.
  void _fillPage(String workspaceId) {
    if (!mounted || _tab != TasksTab.done || !_scroll.hasClients) return;
    final done = ref.read(doneTasksProvider(workspaceId)).value;
    if (done == null ||
        !done.hasMore ||
        done.isLoadingMore ||
        done.loadMoreError != null) {
      return;
    }
    final position = _scroll.position;
    if (!position.hasContentDimensions) return;
    if (position.extentAfter < position.viewportDimension) {
      _loadMore(workspaceId);
    }
  }

  // Filters.

  Future<void> _openFilters(
    String workspaceId,
    WorkspaceContext? workspace,
  ) async {
    final tab = _tab;
    final controls = tasksListControlsProvider(workspaceId);
    final query = await showTasksFilterSheet(
      context,
      tab: tab,
      query: ref.read(controls).queryOf(tab),
      members: workspace?.members ?? const [],
      uid: workspace?.uid,
    );
    if (query != null && mounted) {
      ref.read(controls.notifier).setFilters(tab, query);
    }
  }

  @override
  Widget build(BuildContext context) {
    final workspaceId = ref.watch(
      workspaceSelectionProvider.select(
        (s) => s is WorkspaceSelected ? s.workspace.id : null,
      ),
    );
    final selectedId = GoRouterState.of(context).uri.queryParameters['task'];
    ref.listen(
      workspaceSelectionProvider.select(
        (s) => s is WorkspaceSelected ? s.workspace.id : null,
      ),
      (previous, _) {
        if (previous != null) setState(() => _dismissed = selectedId);
      },
    );
    if (workspaceId == null) {
      // Only for a moment: the shell opens this screen with a workspace.
      return ShellScreen(
        title: context.l10n.shellTasks,
        slivers: const [SliverToBoxAdapter(child: TTSkeletonList())],
      );
    }

    final wide = switch (context.windowClass) {
      WindowClass.compact || WindowClass.medium => false,
      WindowClass.expanded || WindowClass.large => true,
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        // The sidebar can leave an expanded window too little for two panes.
        final width = constraints.maxWidth;
        final split = wide && width >= _minListWidth + _minDetailWidth;
        final taskId = split && selectedId != _dismissed ? selectedId : null;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: split
                  ? math.min(_listWidth, width - _minDetailWidth)
                  : width,
              child: FocusTraversalGroup(
                child: _TasksPane(
                  workspaceId: workspaceId,
                  tab: _tab,
                  selectedId: taskId,
                  controller: _scroll,
                  onAction: (task, action) =>
                      _onAction(task, action, split: split),
                  onOpenFilters: (workspace) =>
                      unawaited(_openFilters(workspaceId, workspace)),
                  onRefresh: () => _refresh(workspaceId),
                  onRetry: () => _retry(workspaceId),
                  onLoadMore: () => _loadMore(workspaceId),
                  onLaidOut: () => _fillPage(workspaceId),
                ),
              ),
            ),
            if (split) ...[
              VerticalDivider(
                width: 1,
                thickness: 1,
                color: context.colors.line,
              ),
              Expanded(
                child: FocusTraversalGroup(
                  child: taskId == null
                      ? SafeArea(
                          child: TTEmptyState(
                            icon: AppIcons.tasks,
                            title: context.l10n.tslSelectTask,
                            message: context.l10n.tslSelectTaskHint,
                          ),
                        )
                      : TaskDetailScreen(
                          key: ValueKey(taskId),
                          taskId: taskId,
                          embedded: true,
                          onClose: _closeDetail,
                        ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// The list with its title, tabs and filters.
class _TasksPane extends ConsumerWidget {
  const _TasksPane({
    required this.workspaceId,
    required this.tab,
    required this.selectedId,
    required this.controller,
    required this.onAction,
    required this.onOpenFilters,
    required this.onRefresh,
    required this.onRetry,
    required this.onLoadMore,
    required this.onLaidOut,
  });

  final String workspaceId;
  final TasksTab tab;
  final String? selectedId;
  final ScrollController controller;
  final void Function(TaskModel task, TaskRowAction action) onAction;
  final ValueChanged<WorkspaceContext?> onOpenFilters;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;

  /// Called whenever the end of the list may have moved or come nearer.
  final VoidCallback onLaidOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controlsProvider = tasksListControlsProvider(workspaceId);
    final controls = ref.watch(controlsProvider);
    final filters = ref.read(controlsProvider.notifier);
    final query = controls.queryOf(tab);
    final sort = controls.sortOf(tab);
    final counts = ref.watch(tasksCountsProvider(workspaceId));
    final workspace = ref.watch(workspaceContextProvider(workspaceId)).value;
    final view = ref.watch(
      tasksListViewProvider((workspaceId: workspaceId, tab: tab)),
    );
    final done = tab == TasksTab.done
        ? ref.watch(doneTasksProvider(workspaceId)).value
        : null;
    final now = ref.watch(nowProvider);
    final canAdd = ref.watch(canAddTasksProvider);

    if (tab == TasksTab.done) {
      // A page without a match leaves the list as long as it was, so its
      // metrics alone do not tell that there is still room.
      WidgetsBinding.instance.addPostFrameCallback((_) => onLaidOut());
    }

    return NotificationListener<ScrollUpdateNotification>(
      onNotification: (notification) {
        if (notification.metrics.axis == Axis.vertical) onLaidOut();
        return false;
      },
      child: ShellScreen(
        title: l10n.shellTasks,
        subtitle: switch (counts.open) {
          null => null,
          final open => l10n.tslOpenCount(open),
        },
        controller: controller,
        onRefresh: onRefresh,
        actions: [
          TTIconButton(
            icon: AppIcons.search,
            label: controls.searchOpen
                ? l10n.tslCloseSearch
                : l10n.dsInputSearch,
            selected: controls.searchOpen,
            onPressed: controls.searchOpen
                ? filters.closeSearch
                : filters.openSearch,
          ),
          TTIconButton(
            icon: AppIcons.filter,
            label: query.activeFilterCount == 0
                ? l10n.filterLabel
                : l10n.filterActiveLabel,
            selected: query.activeFilterCount > 0,
            onPressed: () => onOpenFilters(workspace),
          ),
          TTMenuButton<TaskSort>(
            icon: AppIcons.sort,
            label: l10n.tslSortButton(sort.label(l10n)),
            title: l10n.tslSortTitle,
            items: [
              for (final option in TaskSort.values)
                TTMenuItem(
                  value: option,
                  label: option.label(l10n),
                  icon: option == sort ? AppIcons.check : null,
                ),
            ],
            onSelected: (sort) => filters.setSort(tab, sort),
          ),
        ],
        slivers: [
          SliverToBoxAdapter(
            child: TTTabs(
              labels: [l10n.tslTabMine, l10n.tslTabAssigned, l10n.tslTabDone],
              counts: [counts.mine, counts.assigned, counts.done],
              index: tab.index,
              onChanged: (index) =>
                  context.go(AppRoutes.tasksTab(TasksTab.values[index])),
            ),
          ),
          if (controls.searchOpen)
            SliverToBoxAdapter(
              key: const ValueKey('search'),
              child: TasksSearchField(
                key: ValueKey(workspaceId),
                text: controls.searchInput,
                onChanged: filters.search,
                onClear: filters.clearSearch,
                onClose: filters.closeSearch,
              ),
            ),
          if (!query.isEmpty)
            SliverToBoxAdapter(
              key: const ValueKey('filters'),
              child: TasksActiveFilters(
                query: query,
                assigneeName: workspace
                    ?.memberById(query.assigneeId)
                    ?.displayName,
                // Unknown until the last page has been searched.
                resultCount: done?.hasMore ?? false
                    ? null
                    : view.value?.tasks.length,
                onChanged: (next) => _applyChips(filters, query, next),
                onClear: () => filters.clear(tab),
              ),
            ),
          TasksListBody(
            tab: tab,
            view: view,
            done: done,
            onRetry: onRetry,
            onLoadMore: onLoadMore,
            onClearFilters: () => filters.clear(tab),
            onAddTask: canAdd
                ? () => unawaited(
                    showQuickAddSheet(context, workspaceId: workspaceId),
                  )
                : null,
            rowBuilder: (task) => TasksListRow(
              task: task,
              now: now,
              tab: tab,
              workspace: workspace,
              selected: task.id == selectedId,
              onAction: (action) => onAction(task, action),
            ),
          ),
        ],
      ),
    );
  }

  void _applyChips(
    TasksListController controller,
    TaskQuery before,
    TaskQuery after,
  ) {
    if (before.text != after.text) controller.clearSearch();
    controller.setFilters(tab, after);
  }
}
