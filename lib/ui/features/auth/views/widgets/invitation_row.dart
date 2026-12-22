import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/pending_assignment_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/workspace_plate.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_actions.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_notices.dart';
import 'package:teamtasks/ui/features/notifications/view_models/invitation_detail_view_model.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart'
    show isolate;

enum _Answer { join, decline }

/// An invitation and its two answers. Each row is busy on its own.
class InvitationRow extends ConsumerStatefulWidget {
  const InvitationRow({super.key, required this.invitation});

  final PendingAssignmentModel invitation;

  @override
  ConsumerState<InvitationRow> createState() => _InvitationRowState();
}

class _InvitationRowState extends ConsumerState<InvitationRow> {
  static const double _plateSize = 40;

  /// Kept after a success, until the list drops this row.
  _Answer? _answer;

  Future<void> _send(
    _Answer answer,
    Future<ActionResult> Function(InvitationDetailViewModel viewModel) send,
  ) async {
    if (_answer != null) return;
    setState(() => _answer = answer);
    final result = await send(
      ref.read(
        invitationDetailViewModelProvider(widget.invitation.id).notifier,
      ),
    );
    // The row, or the whole screen, may be gone by now.
    if (result.ok && answer == _Answer.join) unawaited(AppHaptics.success());
    showFeedbackSnack(result.feedback);
    if (mounted && !result.ok) setState(() => _answer = null);
  }

  Future<void> _join() =>
      _send(_Answer.join, (viewModel) => viewModel.accept(widget.invitation));

  Future<void> _decline(String workspaceName) async {
    final l10n = context.l10n;
    final confirmed = await showTTConfirm(
      context,
      title: l10n.declineInvitationTitle,
      message: l10n.declineInvitationMessage(workspaceName),
      confirmLabel: l10n.onbDecline,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _send(
      _Answer.decline,
      (viewModel) => viewModel.reject(widget.invitation.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final invitation = widget.invitation;
    ref.watch(invitationDetailViewModelProvider(invitation.id));

    final lookup = ref.watch(workspaceByIdProvider(invitation.workspaceId));
    final workspace = lookup.value;
    final gone = lookup.hasValue && workspace == null;
    final loading = !lookup.hasValue && !lookup.hasError;
    final name = workspace?.name ?? l10n.onbWorkspaceUnknown;
    final role = workspace?.roles?[invitation.roleId];
    final inviter = invitation.inviterName.trim();
    final idle = _answer == null;

    final known = !loading && !gone;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      // Says all of what is written, which is why that is left out below.
      label: !known || inviter.isEmpty
          ? null
          : role == null || role.trim().isEmpty
          ? l10n.polCInvitationPlain(isolate(name), isolate(inviter))
          : l10n.polCInvitation(isolate(name), isolate(inviter), isolate(role)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.line)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.x4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: workspace == null
                    ? const TTSkeleton.box(
                        width: _plateSize,
                        height: _plateSize,
                      )
                    : WorkspacePlate(
                        name: workspace.name,
                        color: ColorUtils.parseHexColor(workspace.color),
                        logoUrl: workspace.logoUrl,
                        size: _plateSize,
                      ),
              ),
              const SizedBox(width: AppSpace.x3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ExcludeSemantics(
                      excluding: known && inviter.isNotEmpty,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (loading)
                            const TTSkeletonGroup(
                              child: TTSkeleton.line(width: 160),
                            )
                          else
                            Text(
                              gone ? l10n.onbWorkspaceGone : name,
                              style: type.bodyStrong,
                            ),
                          if (inviter.isNotEmpty)
                            Text(
                              l10n.onbInvitedBy(isolate(inviter)),
                              style: type.label,
                            ),
                          if (role != null && role.trim().isNotEmpty)
                            Text(
                              l10n.onbInvitedRole(isolate(role)),
                              style: type.label,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.x2),
                    Wrap(
                      spacing: AppSpace.x5,
                      children: [
                        if (!gone)
                          TTButton(
                            label: l10n.onbJoin,
                            semanticLabel: l10n.onbJoinNamed(name),
                            loading: _answer == _Answer.join,
                            onPressed: idle || _answer == _Answer.join
                                ? () => unawaited(_join())
                                : null,
                          ),
                        FlushStart(
                          inset: TTButtonSize.md.horizontalPadding,
                          child: TTButton(
                            label: l10n.onbDecline,
                            semanticLabel: l10n.onbDeclineNamed(name),
                            variant: TTButtonVariant.ghost,
                            loading: _answer == _Answer.decline,
                            onPressed: idle || _answer == _Answer.decline
                                ? () => unawaited(_decline(name))
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
