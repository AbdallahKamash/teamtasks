// STUB — replaced in Phase 17.
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/shell_screen.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ShellScreen(
      title: context.l10n.shellInbox,
      slivers: const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: TTEmptyState(
            fill: true,
            icon: AppIcons.inbox,
            title: 'InboxScreen',
          ),
        ),
      ],
    );
  }
}
