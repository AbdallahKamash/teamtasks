import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/invitation_providers.dart';
import 'package:teamtasks/domain/models/pending_assignment_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_page.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/display_formatters.dart';
import 'package:teamtasks/ui/features/workspace/view_models/workspace_users_view_model.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/motion/live_rows.dart';

/// A sliver of the invitations nobody has answered yet. Loads, fails and retries on its own,
/// so the members above stay in view. Takes no room when there are none.
class PendingInvitations extends ConsumerStatefulWidget {
  const PendingInvitations({
    super.key,
    required this.workspaceId,
    required this.roles,
    required this.canRevoke,
  });

  final String workspaceId;

  /// Role id to name.
  final Map<String, String> roles;
  final bool canRevoke;

  @override
  ConsumerState<PendingInvitations> createState() => _PendingInvitationsState();
}

class _PendingInvitationsState extends ConsumerState<PendingInvitations> {
  final _revoking = <String>{};

  /// What the user took back: it goes without motion.
  final _revoked = <String>{};
  late final _live = LiveRows<PendingAssignmentModel>(
    idOf: (invitation) => invitation.id,
    onSettled: () => setState(() {}),
  );

  @override
  void dispose() {
    _live.dispose();
    super.dispose();
  }

  Future<void> _revoke(PendingAssignmentModel invitation) async {
    final l10n = context.l10n;
    final confirmed = await showTTConfirm(
      context,
      title: l10n.pplRevokeTitle,
      message: l10n.pplRevokeMessage(isolateLtr(invitation.email)),
      confirmLabel: l10n.pplRevoke,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    _revoked.add(invitation.id);
    setState(() => _revoking.add(invitation.id));
    final result = await ref
        .read(workspaceUsersViewModelProvider(widget.workspaceId).notifier)
        .revokeInvitation(invitation.id);
    if (!result.ok) _revoked.remove(invitation.id);
    if (!mounted) return;
    setState(() => _revoking.remove(invitation.id));
    showActionFeedback(context, result.feedback);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = sentInvitationsProvider(widget.workspaceId);
    final invitations = ref.watch(provider);
    final me = ref.watch(authStateProvider.select((user) => user.value?.uid));
    final sent = invitations.value;
    final list = _live.update(
      sent,
      scope: widget.workspaceId,
      quiet: (id) =>
          _revoked.contains(id) ||
          (sent ?? const []).any((i) => i.id == id && i.inviterId == me),
    );
    if (sent != null && list.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: _page(
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.x8),
              child: TTSectionHeader(
                title: l10n.pplPendingTitle,
                count: sent?.length,
              ),
            ),
          ),
        ),
        if (sent != null)
          SliverList.builder(
            itemCount: list.length,
            findChildIndexCallback: (key) {
              final id = (key as ValueKey<String>).value;
              final index = list.indexWhere((item) => item.id == id);
              return index < 0 ? null : index;
            },
            itemBuilder: (_, index) => _page(
              key: ValueKey(list[index].id),
              LiveRow(
                phase: _live.phaseOf(list[index].id),
                child: _row(list[index]),
              ),
            ),
          )
        else
          SliverToBoxAdapter(
            child: _page(
              invitations.hasError
                  ? TTListRow(
                      title: Text(l10n.pplPendingError),
                      trailing: TTButton(
                        label: l10n.dsLayoutTryAgain,
                        variant: TTButtonVariant.secondary,
                        size: TTButtonSize.sm,
                        onPressed: () => ref.invalidate(provider),
                      ),
                    )
                  : const TTSkeletonList(rows: 1, leading: false),
            ),
          ),
      ],
    );
  }

  Widget _page(Widget child, {Key? key}) =>
      TTPage(key: key, padded: false, reading: true, child: child);

  Widget _row(PendingAssignmentModel invitation) {
    final l10n = context.l10n;
    final email = isolateLtr(invitation.email);
    return TTListRow(
      // An address cut short could belong to anyone.
      title: Text(email, maxLines: 4),
      subtitle: Text(
        l10n.pplPendingLine(
          isolate(widget.roles[invitation.roleId] ?? l10n.noRole),
          DisplayFormatters.formatRelative(
            invitation.createdAt,
            now: ref.watch(nowProvider),
            l10n: l10n,
          ),
        ),
      ),
      trailing: widget.canRevoke
          ? TTButton(
              label: l10n.pplRevoke,
              semanticLabel: l10n.pplRevokeFor(email),
              variant: TTButtonVariant.secondary,
              size: TTButtonSize.sm,
              loading: _revoking.contains(invitation.id),
              onPressed: () => unawaited(_revoke(invitation)),
            )
          : null,
    );
  }
}
