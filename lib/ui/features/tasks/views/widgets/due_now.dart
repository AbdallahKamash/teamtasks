import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/services/due_date.dart';

/// The current time, to describe the due date of [task] from. Rebuilds only
/// when there is something else to say about it, not every minute.
DateTime watchDueNow(WidgetRef ref, TaskModel task) {
  ref.watch(
    nowProvider.select(
      (now) => (
        DueDescriptor.of(
          task.dueAt,
          now,
          completed: task.taskStatus.isCompleted,
        ),
        // Dates of another year are written with it.
        now.toLocal().year,
      ),
    ),
  );
  return ref.read(nowProvider);
}
