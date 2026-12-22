// STUB — replaced in Phase 19.
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

class RolesScreen extends StatelessWidget {
  const RolesScreen({super.key, required this.workspaceId});

  final String workspaceId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const TTTopBar.small(title: 'Roles'),
      body: TTEmptyState(
        icon: AppIcons.role,
        title: 'RolesScreen',
        message: workspaceId,
      ),
    );
  }
}
