// STUB — replaced in Phase 18.
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

class WorkspaceFormScreen extends StatelessWidget {
  const WorkspaceFormScreen({super.key, this.workspaceId});

  /// Null to create one.
  final String? workspaceId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TTTopBar.small(title: 'Workspace form'),
      body: TTEmptyState(
        icon: AppIcons.workspace,
        title: 'WorkspaceFormScreen',
        message: workspaceId,
      ),
    );
  }
}
