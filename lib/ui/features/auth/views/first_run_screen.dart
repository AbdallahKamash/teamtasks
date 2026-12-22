import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/auth_transition.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_actions.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_layout.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_text.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/invitation_row.dart';

/// Where a signed-in user without a workspace starts. The router leaves it as
/// soon as there is one.
class FirstRunScreen extends ConsumerWidget {
  const FirstRunScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final name =
        firstNameOf(ref.watch(currentUserDataProvider).value?.displayName) ??
        firstNameOf(ref.watch(authStateProvider).value?.displayName);
    final pending = ref.watch(pendingAssignmentsProvider);
    final invitations = pending.value ?? const [];
    final invited = invitations.isNotEmpty;
    // An automatic retry in the background is still a failure; one the user
    // asked for is loading.
    final failed =
        !pending.hasValue &&
        pending.hasError &&
        (!pending.isLoading || pending.retrying);
    final loading = !pending.hasValue && !failed;

    return AuthLayout(
      title: name == null ? l10n.onbWelcome : l10n.onbWelcomeName(name),
      message: invited ? l10n.onbStartInvitedMessage : l10n.onbStartMessage,
      notice: failed
          ? TTBanner(
              tone: TTBannerTone.signal,
              message: l10n.onbInvitationsError,
              actionLabel: l10n.dsLayoutTryAgain,
              onAction: () => ref.invalidate(pendingAssignmentsProvider),
            )
          : null,
      children: [
        if (loading) ...[
          const TTSkeletonList(rows: 1, margin: 0),
          const SizedBox(height: AppSpace.x6),
        ],
        if (invited) ...[
          TTSectionHeader(
            title: l10n.onbInvitations,
            count: invitations.length,
            margin: 0,
          ),
          for (final invitation in invitations)
            InvitationRow(key: ValueKey(invitation.id), invitation: invitation),
          const SizedBox(height: AppSpace.x8),
        ],
        TTButton(
          label: l10n.onbCreateWorkspace,
          variant: invited
              ? TTButtonVariant.secondary
              : TTButtonVariant.primary,
          size: TTButtonSize.lg,
          expand: true,
          onPressed: () => context.push(AppRoutes.workspaceNew),
        ),
        const SizedBox(height: AppSpace.x4),
        AuthLink(
          label: l10n.logoutButton,
          onPressed: () =>
              unawaited(ref.read(authTransitionProvider).signOut()),
        ),
      ],
    );
  }
}
