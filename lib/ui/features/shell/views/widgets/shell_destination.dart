import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_redirect.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/features/shell/view_models/shell_view_model.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/shell_screen.dart';

extension ShellTabLabel on ShellTab {
  String label(AppLocalizations l10n) => switch (this) {
    ShellTab.today => l10n.shellToday,
    ShellTab.tasks => l10n.shellTasks,
    ShellTab.inbox => l10n.shellInbox,
    ShellTab.workspace => l10n.shellWorkspace,
  };
}

/// Which destination a widget is part of.
class ShellTabScope extends InheritedWidget {
  const ShellTabScope({super.key, required this.tab, required super.child});

  final ShellTab tab;

  static ShellTab? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellTabScope>()?.tab;

  @override
  bool updateShouldNotify(ShellTabScope oldWidget) => oldWidget.tab != tab;
}

/// Wraps the screen of [tab]. The screen is built once the user's workspaces
/// have loaded, so it can count on a selected one; until then this shows that
/// they are loading or did not load.
///
/// The inbox opens right away: invitations need no workspace.
class ShellDestination extends ConsumerWidget {
  const ShellDestination({super.key, required this.tab, required this.child});

  final ShellTab tab;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = tab == ShellTab.inbox
        ? WorkspaceAccess.ready
        : ref.watch(workspaceAccessProvider);
    return ShellTabScope(
      tab: tab,
      child: switch (access) {
        WorkspaceAccess.ready => child,
        WorkspaceAccess.failed => ShellScreen(
          title: tab.label(context.l10n),
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: TTErrorState(
                fill: true,
                message: context.l10n.shellWorkspacesError,
                onRetry: () => retryWorkspaces(ref),
              ),
            ),
          ],
        ),
        // With no workspace the router is about to leave for /start.
        WorkspaceAccess.loading || WorkspaceAccess.none => ShellScreen(
          title: tab.label(context.l10n),
          slivers: const [SliverToBoxAdapter(child: TTSkeletonList())],
        ),
      },
    );
  }
}
