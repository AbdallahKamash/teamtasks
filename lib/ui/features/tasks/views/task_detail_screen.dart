import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/detail/task_detail_view.dart';

/// The page where one task is read, discussed, submitted, reviewed and
/// approved.
class TaskDetailScreen extends ConsumerWidget {
  const TaskDetailScreen({
    super.key,
    required this.taskId,
    this.embedded = false,
    this.onClose,
  });

  final String taskId;

  /// Rendered in a pane beside the task list: no back button, never pops.
  final bool embedded;

  /// Called by the close button when [embedded].
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) => TaskDetailView(
    // Another task is another page: nothing typed carries over.
    key: ValueKey(taskId),
    taskId: taskId,
    embedded: embedded,
    onClose: onClose,
  );
}
