import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/models/task_model.dart';

part 'task_providers.g.dart';

@riverpod
Stream<List<TaskModel>> assignedTasks(Ref ref, String workspaceId) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(const []);
  return ref
      .watch(taskRepositoryProvider)
      .watchAssignedTasks(workspaceId, user.uid);
}

@riverpod
Stream<List<TaskModel>> createdTasks(Ref ref, String workspaceId) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(const []);
  return ref
      .watch(taskRepositoryProvider)
      .watchCreatedTasks(workspaceId, user.uid);
}

@riverpod
Stream<List<TaskModel>> taskHistory(Ref ref, String workspaceId) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(const []);
  return ref
      .watch(taskRepositoryProvider)
      .watchTaskHistory(workspaceId, user.uid);
}

@riverpod
Stream<TaskModel?> taskById(Ref ref, String taskId) {
  final user = ref.watch(authStateProvider).value;
  if (user == null || taskId.isEmpty) return Stream.value(null);
  return ref.watch(taskRepositoryProvider).watchTask(taskId);
}
