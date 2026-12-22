import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// For an address that matches no route.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: TTEmptyState(
          icon: AppIcons.search,
          title: l10n.routeMissingDefault,
          actionLabel: l10n.shellNotFoundAction,
          onAction: () => context.go(AppRoutes.launch),
        ),
      ),
    );
  }
}
