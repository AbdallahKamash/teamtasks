import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/services/due_date.dart';
import 'package:teamtasks/domain/services/task_query.dart';
import 'package:teamtasks/domain/services/task_sort.dart';
import 'package:teamtasks/router/app_routes.dart';

/// How the Tasks screen of one workspace is filtered, sorted and searched.
///
/// Each tab keeps its own filters and order. The search is shared, so that a
/// task can be looked for in one tab after another. Which tab is open is not
/// here: the route says so.
@immutable
class TasksListControls {
  const TasksListControls({
    this.filters = const {},
    this.sorts = const {},
    this.searchOpen = false,
    this.searchInput = '',
    this.searchText = '',
  });

  final Map<TasksTab, TaskQuery> filters;
  final Map<TasksTab, TaskSort> sorts;
  final bool searchOpen;

  /// What is in the search field.
  final String searchInput;

  /// What is searched for; follows [searchInput] once typing pauses.
  final String searchText;

  /// Filters and search together.
  TaskQuery queryOf(TasksTab tab) =>
      (filters[tab] ?? const TaskQuery()).copyWith(text: searchText);

  /// Finished tasks load newest first, so in any other order every page would
  /// reshuffle the ones before it.
  TaskSort sortOf(TasksTab tab) =>
      sorts[tab] ?? (tab == TasksTab.done ? TaskSort.newest : TaskSort.dueDate);

  TasksListControls copyWith({
    Map<TasksTab, TaskQuery>? filters,
    Map<TasksTab, TaskSort>? sorts,
    bool? searchOpen,
    String? searchInput,
    String? searchText,
  }) => TasksListControls(
    filters: filters ?? this.filters,
    sorts: sorts ?? this.sorts,
    searchOpen: searchOpen ?? this.searchOpen,
    searchInput: searchInput ?? this.searchInput,
    searchText: searchText ?? this.searchText,
  );
}

/// By workspace id.
final tasksListControlsProvider = NotifierProvider.autoDispose
    .family<TasksListController, TasksListControls, String>(
      TasksListController.new,
    );

class TasksListController extends Notifier<TasksListControls> {
  TasksListController(this.workspaceId);

  static const searchDelay = Duration(milliseconds: 250);

  final String workspaceId;
  Timer? _debounce;

  @override
  TasksListControls build() {
    ref.onDispose(() => _debounce?.cancel());
    return const TasksListControls();
  }

  void setSort(TasksTab tab, TaskSort sort) =>
      state = state.copyWith(sorts: {...state.sorts, tab: sort});

  /// Replaces the filters of [tab]. The text of [query] is ignored, see
  /// [search].
  void setFilters(TasksTab tab, TaskQuery query) => state = state.copyWith(
    filters: {
      ...state.filters,
      tab: query.copyWith(text: ''),
    },
  );

  void openSearch() => state = state.copyWith(searchOpen: true);

  /// Hides the field and stops searching.
  void closeSearch() {
    clearSearch();
    state = state.copyWith(searchOpen: false);
  }

  /// Searches for [input] once typing pauses.
  void search(String input) {
    _debounce?.cancel();
    state = state.copyWith(searchInput: input);
    final text = input.trim();
    if (text.isEmpty) {
      state = state.copyWith(searchText: '');
    } else {
      _debounce = Timer(
        searchDelay,
        () => state = state.copyWith(searchText: text),
      );
    }
  }

  void clearSearch() {
    _debounce?.cancel();
    state = state.copyWith(searchInput: '', searchText: '');
  }

  /// Shows everything in [tab] again.
  void clear(TasksTab tab) {
    setFilters(tab, const TaskQuery());
    clearSearch();
  }
}

/// Tasks that are due in the same [window]. A task is in one group only.
typedef TaskDueGroup = ({DueWindow window, List<TaskModel> tasks});

/// What one tab shows.
@immutable
class TasksListView {
  const TasksListView({required this.tasks, required this.total, this.groups});

  /// Filtered and sorted.
  final List<TaskModel> tasks;

  /// How many there are without the filters.
  final int total;

  /// The same [tasks] by due window, when that is how they are sorted.
  final List<TaskDueGroup>? groups;

  // The groups follow from the tasks, except when time moves one of them on.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TasksListView &&
          other.total == total &&
          listEquals(other.tasks, tasks) &&
          _sameGroups(other.groups, groups);

  @override
  int get hashCode => Object.hash(total, Object.hashAll(tasks));

  static bool _sameGroups(List<TaskDueGroup>? a, List<TaskDueGroup>? b) {
    if (a == null || b == null) return a == b;
    return a.length == b.length &&
        a.indexed.every(
          (group) =>
              group.$2.window == b[group.$1].window &&
              group.$2.tasks.length == b[group.$1].tasks.length,
        );
  }
}

/// The tasks of one tab as the user filtered and sorted them. Has data as long
/// as there are tasks to show, also when loading them again fails.
final tasksListViewProvider = Provider.autoDispose
    .family<AsyncValue<TasksListView>, ({String workspaceId, TasksTab tab})>((
      ref,
      key,
    ) {
      final (:workspaceId, :tab) = key;
      final AsyncValue<Object?> source;
      final List<TaskModel>? all;
      // Read from the source itself: `whenData` forgets the previous value.
      switch (tab) {
        case TasksTab.mine:
          final tasks = ref.watch(myOpenTasksProvider(workspaceId));
          (source, all) = (tasks, tasks.value);
        case TasksTab.assigned:
          final tasks = ref.watch(assignedByMeOpenTasksProvider(workspaceId));
          (source, all) = (tasks, tasks.value);
        case TasksTab.done:
          final done = ref.watch(doneTasksProvider(workspaceId));
          (source, all) = (done, done.value?.items);
      }
      final (query, sort) = ref.watch(
        tasksListControlsProvider(
          workspaceId,
        ).select((c) => (c.queryOf(tab), c.sortOf(tab))),
      );
      final now = ref.watch(nowProvider);
      if (all == null) {
        // An automatic retry in the background still counts as failed.
        final error = source.error;
        return error != null && (!source.isLoading || source.retrying)
            ? AsyncError(error, source.stackTrace ?? StackTrace.empty)
            : const AsyncLoading();
      }
      final tasks = sortTasks(query.apply(all, now: now), sort);
      return AsyncData(
        TasksListView(
          tasks: tasks,
          total: all.length,
          groups: sort == TaskSort.dueDate && tab != TasksTab.done
              ? groupByDue(tasks, now: now)
              : null,
        ),
      );
    });

/// Splits open [tasks] by when they are due, in the order of [DueWindow] and
/// without empty groups. [DueWindow]s overlap; here the first that fits wins.
List<TaskDueGroup> groupByDue(
  Iterable<TaskModel> tasks, {
  required DateTime now,
}) {
  final groups = <DueWindow, List<TaskModel>>{};
  for (final task in tasks) {
    final dueAt = task.dueAt;
    final window = dueAt == null
        ? DueWindow.noDate
        : task.isOverdue(now)
        ? DueWindow.overdue
        : switch (calendarDaysBetween(now, dueAt)) {
            <= 0 => DueWindow.today,
            <= 6 => DueWindow.thisWeek,
            _ => DueWindow.later,
          };
    (groups[window] ??= []).add(task);
  }
  return [
    for (final window in DueWindow.values)
      if (groups[window] case final tasks?) (window: window, tasks: tasks),
  ];
}

/// How many tasks the open tabs have, and how many different ones that makes.
/// Null while unknown.
typedef TasksCounts = ({int? mine, int? assigned, int? open});

final tasksCountsProvider = Provider.autoDispose.family<TasksCounts, String>((
  ref,
  workspaceId,
) {
  final mine = ref.watch(myOpenTasksProvider(workspaceId)).value;
  final assigned = ref.watch(assignedByMeOpenTasksProvider(workspaceId)).value;
  return (
    mine: mine?.length,
    assigned: assigned?.length,
    open: mine == null || assigned == null
        ? null
        : {for (final task in mine.followedBy(assigned)) task.id}.length,
  );
});

/// How many finished tasks are loaded, and whether there are more. Null while
/// nothing is known. Watching it loads the first page, so do that only for a
/// user who has asked for finished tasks.
final doneCountProvider = Provider.autoDispose
    .family<({int loaded, bool hasMore})?, String>((ref, workspaceId) {
      final done = ref.watch(doneTasksProvider(workspaceId)).value;
      return done == null || (done.items.isEmpty && done.hasMore)
          ? null
          : (loaded: done.items.length, hasMore: done.hasMore);
    });
