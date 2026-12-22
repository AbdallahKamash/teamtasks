// STUB — replaced in Phase 16.
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

class TaskFormScreen extends StatelessWidget {
  const TaskFormScreen({super.key, this.taskId});

  /// Null to create one.
  final String? taskId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TTTopBar.small(title: 'Task form'),
      body: TTEmptyState(
        icon: AppIcons.edit,
        title: 'TaskFormScreen',
        message: taskId,
      ),
    );
  }
}
