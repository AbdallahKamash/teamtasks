// STUB — replaced in Phase 14.
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/shell_screen.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key, this.tab = TasksTab.mine});

  /// Changes while the screen is open, when a link picks another tab.
  final TasksTab tab;

  @override
  Widget build(BuildContext context) {
    return ShellScreen(
      title: context.l10n.shellTasks,
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: TTEmptyState(
            fill: true,
            icon: AppIcons.tasks,
            title: 'TasksScreen',
            message: tab.name,
          ),
        ),
      ],
    );
  }
}
