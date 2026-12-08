import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/services/local_cache_service.dart';
import 'package:teamtasks/models/task_model.dart';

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

@riverpod
Stream<List<TaskModel>> assignedTasks(Ref ref, String workspaceId) {
  _keepStreamCached(ref);
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  if (uid == null) return Stream.value(const []);
  final cache = ref.watch(localCacheServiceProvider);
  final live = ref
      .watch(taskRepositoryProvider)
      .watchAssignedTasks(workspaceId, uid);
  return LocalCacheService.staleWhileRevalidate<List<TaskModel>>(
    readCached: () => cache.readTasks(uid, 'assigned_$workspaceId'),
    writeCache: (data) => cache.saveTasks(uid, 'assigned_$workspaceId', data),
    live: live,
  );
}

@riverpod
Stream<List<TaskModel>> createdTasks(Ref ref, String workspaceId) {
  _keepStreamCached(ref);
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  if (uid == null) return Stream.value(const []);
  final cache = ref.watch(localCacheServiceProvider);
  final live = ref
      .watch(taskRepositoryProvider)
      .watchCreatedTasks(workspaceId, uid);
  return LocalCacheService.staleWhileRevalidate<List<TaskModel>>(
    readCached: () => cache.readTasks(uid, 'created_$workspaceId'),
    writeCache: (data) => cache.saveTasks(uid, 'created_$workspaceId', data),
    live: live,
  );
}

@riverpod
Stream<List<TaskModel>> taskHistory(Ref ref, String workspaceId) {
  _keepStreamCached(ref);
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  if (uid == null) return Stream.value(const []);
  final cache = ref.watch(localCacheServiceProvider);
  final live = ref
      .watch(taskRepositoryProvider)
      .watchTaskHistory(workspaceId, uid);
  return LocalCacheService.staleWhileRevalidate<List<TaskModel>>(
    readCached: () => cache.readTasks(uid, 'history_$workspaceId'),
    writeCache: (data) => cache.saveTasks(uid, 'history_$workspaceId', data),
    live: live,
  );
}

@riverpod
Stream<TaskModel?> taskById(Ref ref, String taskId) {
  _keepStreamCached(ref);
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  if (uid == null || taskId.isEmpty) return Stream.value(null);
  return ref.watch(taskRepositoryProvider).watchTask(taskId);
}
