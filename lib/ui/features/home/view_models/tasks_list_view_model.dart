import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/models/task_model.dart';

part 'tasks_list_view_model.g.dart';

@immutable
class TasksListUiState {
  const TasksListUiState({
    this.searchQuery = '',
    this.priorityFilter,
    this.collapsedSections = const {},
  });

  final String searchQuery;
  final TaskPriority? priorityFilter;
  final Set<String> collapsedSections;

  bool isExpanded(String key) => !collapsedSections.contains(key);

  TasksListUiState copyWith({
    String? searchQuery,
    TaskPriority? priorityFilter,
    bool clearPriority = false,
    Set<String>? collapsedSections,
  }) {
    return TasksListUiState(
      searchQuery: searchQuery ?? this.searchQuery,
      priorityFilter: clearPriority
          ? null
          : (priorityFilter ?? this.priorityFilter),
      collapsedSections: collapsedSections ?? this.collapsedSections,
    );
  }
}

@riverpod
class TasksListViewModel extends _$TasksListViewModel {
  @override
  TasksListUiState build(String listKey) => const TasksListUiState();

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setPriorityFilter(TaskPriority? priority) {
    if (priority == null || priority == state.priorityFilter) {
      state = state.copyWith(clearPriority: true);
    } else {
      state = state.copyWith(priorityFilter: priority);
    }
  }

  void toggleSection(String sectionKey) {
    final next = {...state.collapsedSections};
    if (!next.add(sectionKey)) {
      next.remove(sectionKey);
    }
    state = state.copyWith(collapsedSections: next);
  }

  /// Includes both tasks where [currentUid] is the worker AND tasks submitted
  /// to [currentUid] for review.
  static List<TaskModel> filterMyTasks(
    List<TaskModel> tasks,
    String currentUid,
  ) {
    return tasks
        .where(
          (t) =>
              !t.taskStatus.isCompleted &&
              (t.workerId == currentUid ||
                  t.assigneeId == currentUid ||
                  t.workerId == null),
        )
        .toList();
  }

  static List<TaskModel> applyFilters(
    List<TaskModel> tasks, {
    required String query,
    required TaskPriority? priority,
  }) {
    final q = query.trim().toLowerCase();
    return tasks.where((t) {
      if (priority != null && t.priority != priority) return false;
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) ||
          t.description.toLowerCase().contains(q);
    }).toList();
  }
}
