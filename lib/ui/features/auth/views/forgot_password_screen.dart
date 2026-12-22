// STUB — replaced in Phase 12.
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: TTTopBar.small(title: 'Forgot password'),
      body: TTEmptyState(icon: AppIcons.lock, title: 'ForgotPasswordScreen'),
    );
  }
}
