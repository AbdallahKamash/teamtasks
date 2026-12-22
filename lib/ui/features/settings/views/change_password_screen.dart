// STUB — replaced in Phase 20.
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: TTTopBar.small(title: 'Change password'),
      body: TTEmptyState(icon: AppIcons.lock, title: 'ChangePasswordScreen'),
    );
  }
}
