import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/tasks/view_models/tasks_list_view_model.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/list/tasks_list_labels.dart';

/// The part of the Tasks screen under the tabs and filters: the rows of [tab],
/// or why there are none.
class TasksListBody extends StatelessWidget {
  const TasksListBody({
    super.key,
    required this.tab,
    required this.view,
    required this.done,
    required this.rowBuilder,
    required this.onRetry,
    required this.onLoadMore,
    required this.onClearFilters,
    required this.onAddTask,
  });

  final TasksTab tab;
  final AsyncValue<TasksListView> view;

  /// Where paging stands. Null on the other tabs.
  final DoneTasksState? done;
  final Widget Function(TaskModel task) rowBuilder;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;
  final VoidCallback onClearFilters;

  /// Null when the user may not add tasks.
  final VoidCallback? onAddTask;

  /// An automatic retry in the background still counts as failed.
  bool get _failed => view.hasError && (!view.isLoading || view.retrying);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = view.value;
    if (data == null) {
      return _failed
          ? SliverFillRemaining(
              hasScrollBody: false,
              child: TTErrorState(
                fill: true,
                message: l10n.tasksLoadError,
                onRetry: onRetry,
              ),
            )
          : const SliverToBoxAdapter(child: TTSkeletonList(rows: 8));
    }

    final morePages = done?.hasMore ?? false;
    if (data.tasks.isEmpty && !morePages) {
      final unfiltered = data.total == 0;
      final onAdd = unfiltered ? onAddTask : null;
      return SliverFillRemaining(
        hasScrollBody: false,
        child: TTEmptyState(
          fill: true,
          icon: unfiltered ? AppIcons.tasks : AppIcons.search,
          title: !unfiltered
              ? l10n.tslNoMatch
              : switch (tab) {
                  TasksTab.mine => l10n.tslEmptyMine,
                  TasksTab.assigned => l10n.tslEmptyAssigned,
                  TasksTab.done => l10n.tslEmptyDone,
                },
          actionLabel: !unfiltered
              ? l10n.tslClearFilters
              : onAdd == null
              ? null
              : l10n.addTaskTitle,
          onAction: unfiltered ? onAdd : onClearFilters,
        ),
      );
    }

    return SliverMainAxisGroup(
      slivers: [
        if (data.groups case final groups?)
          for (final (:window, :tasks) in groups)
            SliverMainAxisGroup(
              key: ValueKey(window),
              slivers: [
                TTStickySectionHeader(
                  title: window.label(l10n),
                  count: tasks.length,
                ),
                _rows(tasks),
              ],
            )
        else
          _rows(data.tasks),
        if (morePages)
          SliverToBoxAdapter(
            child: done?.loadMoreError == null
                ? const _LoadingMore()
                : _LoadMoreFailed(onRetry: onLoadMore),
          ),
      ],
    );
  }

  Widget _rows(List<TaskModel> tasks) {
    Map<String, int>? indexes;
    return SliverList.builder(
      itemCount: tasks.length,
      itemBuilder: (_, i) =>
          KeyedSubtree(key: ValueKey(tasks[i].id), child: rowBuilder(tasks[i])),
      findChildIndexCallback: (key) => (indexes ??= {
        for (final (i, task) in tasks.indexed) task.id: i,
      })[(key as ValueKey<String>).value],
    );
  }
}

class _LoadingMore extends StatelessWidget {
  const _LoadingMore();

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: context.l10n.tslLoadingMore,
    excludeSemantics: true,
    child: const TTSkeletonList(rows: 1),
  );
}

class _LoadMoreFailed extends StatelessWidget {
  const _LoadMoreFailed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(
      horizontal: AppBreakpoints.margin(context),
      vertical: AppSpace.x2,
    ),
    child: Row(
      spacing: AppSpace.x3,
      children: [
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              context.l10n.tslLoadMoreError,
              style: context.type.label,
            ),
          ),
        ),
        TTButton(
          label: context.l10n.retryLabel,
          variant: TTButtonVariant.secondary,
          size: TTButtonSize.sm,
          onPressed: onRetry,
        ),
      ],
    ),
  );
}
