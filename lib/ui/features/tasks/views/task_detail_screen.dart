// STUB — replaced in Phase 15.
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TTTopBar.small(title: 'Task'),
      body: TTEmptyState(
        icon: AppIcons.tasks,
        title: 'TaskDetailScreen',
        message: taskId,
      ),
    );
  }
}
