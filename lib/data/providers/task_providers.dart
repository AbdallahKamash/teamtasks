import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/data/services/local_cache_service.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/services/task_grouping.dart';
import 'package:teamtasks/domain/services/task_sort.dart';

part 'task_providers.g.dart';

void _keepStreamCached(Ref ref) {
  final link = ref.keepAlive();
  Timer? timer;
  ref.onCancel(() {
    timer?.cancel();
    timer = Timer(const Duration(minutes: 5), link.close);
  });
  ref.onResume(() {
    timer?.cancel();
    timer = null;
  });
  ref.onDispose(() => timer?.cancel());
}

Stream<List<TaskModel>> _openTasks(
  Ref ref,
  String cacheScope,
  Stream<List<TaskModel>> Function(TaskRepository repository, String uid) watch,
) {
  _keepStreamCached(ref);
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  if (uid == null) return Stream.value(const []);
  final cache = ref.watch(localCacheServiceProvider);
  return LocalCacheService.staleWhileRevalidate<List<TaskModel>>(
    readCached: () => cache.readTasks(uid, cacheScope),
    writeCache: (data) => cache.saveTasks(uid, cacheScope, data),
    live: watch(
      ref.watch(taskRepositoryProvider),
      uid,
    ).map((tasks) => sortTasks(tasks, TaskSort.dueDate)),
  );
}

/// Open tasks the user has to act on or works on, by due date. Includes their
/// own work while somebody else reviews it.
@riverpod
Stream<List<TaskModel>> myOpenTasks(Ref ref, String workspaceId) => _openTasks(
  ref,
  'open_mine_$workspaceId',
  (repository, uid) => repository.watchMyOpenTasks(workspaceId, uid),
);

/// Open tasks the user created, by due date. Includes those they gave to
/// themself.
@riverpod
Stream<List<TaskModel>> assignedByMeOpenTasks(Ref ref, String workspaceId) =>
    _openTasks(
      ref,
      'open_created_$workspaceId',
      (repository, uid) => repository.watchCreatedOpenTasks(workspaceId, uid),
    );

/// The completed tasks loaded so far.
@immutable
class DoneTasksState {
  const DoneTasksState({
    this.items = const [],
    this.hasMore = false,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  /// Newest first.
  final List<TaskModel> items;

  /// Whether [DoneTasks.loadMore] may find older tasks.
  final bool hasMore;
  final bool isLoadingMore;

  /// Why the last [DoneTasks.loadMore] failed. The items stay, and calling it
  /// again retries.
  final Object? loadMoreError;
}

/// Completed tasks the user worked on, reviewed or created, newest first. The
/// first page is live; older pages load on request.
@riverpod
class DoneTasks extends _$DoneTasks {
  /// The live first page. Null until it arrives.
  DoneTasksPage? _first;

  /// What follows [_first], and the page to continue from.
  List<TaskModel> _older = const [];
  DoneTasksPage? _last;

  /// Identifies the current [build], so a page requested before a refresh or
  /// a sign-out is dropped.
  Object _session = Object();
  String? _uid;

  @override
  Stream<DoneTasksState> build(String workspaceId) {
    _keepStreamCached(ref);
    _first = null;
    _older = const [];
    _last = null;
    _session = Object();
    final uid = _uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
    if (uid == null) return Stream.value(const DoneTasksState());

    final cache = ref.watch(localCacheServiceProvider);
    final scope = 'done_$workspaceId';
    return LocalCacheService.staleWhileRevalidate<DoneTasksState>(
      readCached: () => switch (cache.readTasks(uid, scope)) {
        final tasks? => DoneTasksState(items: tasks),
        null => null,
      },
      writeCache: (data) => cache.saveTasks(uid, scope, data.items),
      live: ref
          .watch(taskRepositoryProvider)
          .watchDoneTasks(workspaceId, uid)
          .map(_onFirstPage),
    );
  }

  DoneTasksState _onFirstPage(DoneTasksPage page) {
    // Tasks pushed off the first page by newer ones move to [_older]: they
    // follow the new page's last task in what was shown before. When that task
    // was not shown there is no telling what lies between, so start over.
    final shown = [...?_first?.tasks, ..._older];
    final lastId = page.tasks.lastOrNull?.id;
    final index = page.hasMore
        ? shown.indexWhere((task) => task.id == lastId)
        : -1;
    _older = index < 0 ? const [] : shown.sublist(index + 1);
    if (_older.isEmpty) _last = page;
    _first = page;
    return _snapshot(
      isLoadingMore: state.value?.isLoadingMore ?? false,
      error: state.value?.loadMoreError,
    );
  }

  DoneTasksState _snapshot({bool isLoadingMore = false, Object? error}) =>
      DoneTasksState(
        items: [...?_first?.tasks, ..._older],
        hasMore: _last?.hasMore ?? false,
        isLoadingMore: isLoadingMore,
        loadMoreError: error,
      );

  /// Loads the next page. Does nothing while one is loading or when there are
  /// no more. A failure ends up in [DoneTasksState.loadMoreError].
  Future<void> loadMore() async {
    final uid = _uid;
    final last = _last;
    if (uid == null || last == null || !last.hasMore) return;
    if (state.value?.isLoadingMore ?? true) return;

    final session = _session;
    state = AsyncData(_snapshot(isLoadingMore: true));
    try {
      final page = await ref
          .read(taskRepositoryProvider)
          .fetchDoneTasksAfter(last, workspaceId, uid);
      if (!ref.mounted || session != _session) return;
      final known = {
        for (final task in [...?_first?.tasks, ..._older]) task.id,
      };
      _older = [
        ..._older,
        for (final task in page.tasks)
          if (!known.contains(task.id)) task,
      ];
      _last = page;
      state = AsyncData(_snapshot());
    } on Object catch (error) {
      if (!ref.mounted || session != _session) return;
      state = AsyncData(_snapshot(error: error));
    }
  }
}

/// [myOpenTasksProvider], except that it keeps the tasks last read when reading
/// them again fails. The error is then only in the source.
final _keptOpenTasksProvider = NotifierProvider.autoDispose
    .family<_KeptOpenTasks, AsyncValue<List<TaskModel>>, String>(
      _KeptOpenTasks.new,
    );

class _KeptOpenTasks extends Notifier<AsyncValue<List<TaskModel>>> {
  _KeptOpenTasks(this.workspaceId);

  final String workspaceId;

  /// Not the previous value inside an [AsyncError]: that may be another user's,
  /// or the empty list from while nobody was signed in.
  ({String? uid, AsyncData<List<TaskModel>> tasks})? _last;

  @override
  AsyncValue<List<TaskModel>> build() {
    final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
    final tasks = ref.watch(myOpenTasksProvider(workspaceId));
    if (tasks is AsyncData<List<TaskModel>>) {
      _last = (uid: uid, tasks: tasks);
      return tasks;
    }
    final last = _last;
    return last != null && last.uid == uid ? last.tasks : tasks;
  }
}

/// The sections of the Today screen. Follows [myOpenTasksProvider], and
/// regroups by itself when a task becomes overdue and at midnight. Has data as
/// long as there are tasks to show, also when loading them again fails.
@riverpod
AsyncValue<TodayGroups> todayGroups(Ref ref, String workspaceId) {
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  final tasks = ref.watch(_keptOpenTasksProvider(workspaceId));
  final now = ref.watch(clockProvider)();

  var next = DateTime(now.year, now.month, now.day + 1);
  for (final task in tasks.value ?? const <TaskModel>[]) {
    final dueAt = task.dueAt;
    if (dueAt != null && dueAt.isAfter(now) && dueAt.isBefore(next)) {
      next = dueAt;
    }
  }
  // A second later, because a task is overdue only after its due moment.
  final timer = Timer(
    next.difference(now) + const Duration(seconds: 1),
    ref.invalidateSelf,
  );
  ref.onDispose(timer.cancel);

  return tasks.whenData(
    (tasks) => uid == null
        ? const TodayGroups()
        : groupForToday(tasks, now: now, uid: uid),
  );
}

/// One task, live. Null once it is deleted, or when the user may not see it.
@riverpod
Stream<TaskModel?> task(Ref ref, String taskId) {
  _keepStreamCached(ref);
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  if (uid == null || taskId.isEmpty) return Stream.value(null);
  return ref.watch(taskRepositoryProvider).watchTask(taskId);
}

/// The former name of [taskProvider], for the screens that still use it.
final taskByIdProvider = taskProvider;
