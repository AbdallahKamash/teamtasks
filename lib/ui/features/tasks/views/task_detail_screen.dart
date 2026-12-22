import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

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
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: embedded ? null : const TTTopBar.small(title: 'Task'),
      body: TTEmptyState(
        icon: AppIcons.tasks,
        title: 'TaskDetailScreen',
        message: taskId,
      ),
    );
  }
}
