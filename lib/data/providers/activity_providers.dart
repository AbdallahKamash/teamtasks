import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/repositories/activity_repository.dart';
import 'package:teamtasks/domain/models/task_activity.dart';

part 'activity_providers.g.dart';

@Riverpod(keepAlive: true)
ActivityRepository activityRepository(Ref ref) =>
    ActivityRepository(ref.watch(fbFirestoreProvider));

/// Comments and history of a task, oldest first.
@riverpod
Stream<List<TaskActivity>> taskActivity(Ref ref, String taskId) {
  final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
  if (uid == null || taskId.isEmpty) return Stream.value(const []);
  return ref.watch(activityRepositoryProvider).watch(taskId);
}
