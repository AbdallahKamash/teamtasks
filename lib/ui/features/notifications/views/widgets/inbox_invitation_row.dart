import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/pending_assignment_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/workspace_plate.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/color_utils.dart';
import 'package:teamtasks/ui/core/utils/display_formatters.dart';
import 'package:teamtasks/ui/features/notifications/view_models/inbox_view_model.dart';
import 'package:teamtasks/ui/features/notifications/view_models/invitation_detail_view_model.dart';
import 'package:teamtasks/ui/features/notifications/views/widgets/inbox_time.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart'
    show isolate;

/// An invitation and its answers.
///
/// The row is gone as soon as it is answered, before the answer is confirmed,
/// so the callbacks belong to the screen.
class InboxInvitationRow extends ConsumerStatefulWidget {
  const InboxInvitationRow({
    super.key,
    required this.invitation,
    required this.now,
    required this.onJoin,
    required this.onDecline,
    required this.onRemove,
    required this.onRetry,
  });

  final PendingAssignmentModel invitation;
  final DateTime now;
  final Future<void> Function(WorkspaceModel workspace) onJoin;
  final Future<void> Function(WorkspaceModel workspace) onDecline;

  /// Clears away an invitation that leads nowhere.
  final Future<void> Function() onRemove;

  /// Loads the workspace again.
  final VoidCallback onRetry;

  @override
  ConsumerState<InboxInvitationRow> createState() => _InboxInvitationRowState();
}

class _InboxInvitationRowState extends ConsumerState<InboxInvitationRow> {
  static const double _plateSize = 32;

  /// Which button shows that the answer is on its way.
  bool _joining = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final invitation = widget.invitation;
    final workspace = InvitedWorkspace.of(
      invitation.workspaceId.isEmpty
          ? const AsyncData(null)
          : ref.watch(workspaceByIdProvider(invitation.workspaceId)),
    );
    final busy = ref.watch(invitationDetailViewModelProvider(invitation.id));
    final inviter = invitation.inviterName.orPlaceholder(l10n.defaultUserName);

    switch (workspace) {
      case InvitationLoading():
        return const TTSkeletonGroup(child: TTSkeletonRow());
      case InvitationOpen(:final workspace):
        final name = workspace.name.orPlaceholder(l10n.workspaceDefaultName);
        final role = workspace.roles?[invitation.roleId]?.trim() ?? '';
        return _row(
          context,
          leading: ExcludeSemantics(
            child: WorkspacePlate(
              name: name,
              color: ColorUtils.parseHexColor(workspace.color),
              logoUrl: workspace.logoUrl,
            ),
          ),
          title: name,
          subtitle: role.isEmpty
              ? l10n.inbInvitedBy(isolate(inviter))
              : l10n.inbInvitedAs(isolate(inviter), isolate(role)),
          spoken: role.isEmpty
              ? l10n.polCInvitationPlain(isolate(name), isolate(inviter))
              : l10n.polCInvitation(
                  isolate(name),
                  isolate(inviter),
                  isolate(role),
                ),
          actions: [
            TTButton(
              label: l10n.inbJoin,
              semanticLabel: l10n.inbJoinSpoken(name),
              size: TTButtonSize.sm,
              loading: busy && _joining,
              onPressed: busy
                  ? null
                  : () {
                      setState(() => _joining = true);
                      widget.onJoin(workspace).ignore();
                    },
            ),
            TTButton(
              label: l10n.rejectLabel,
              semanticLabel: l10n.inbDeclineSpoken(name),
              size: TTButtonSize.sm,
              variant: TTButtonVariant.ghost,
              loading: busy && !_joining,
              onPressed: busy
                  ? null
                  : () {
                      setState(() => _joining = false);
                      widget.onDecline(workspace).ignore();
                    },
            ),
          ],
        );
      case InvitationInvalid():
        return _row(
          context,
          leading: const _NoPlate(size: _plateSize),
          title: l10n.inbInvalid,
          subtitle: l10n.inbInvitedBy(isolate(inviter)),
          actions: [
            TTButton(
              label: l10n.inbRemove,
              semanticLabel: l10n.inbRemoveSpoken(inviter),
              size: TTButtonSize.sm,
              variant: TTButtonVariant.secondary,
              loading: busy,
              onPressed: () => widget.onRemove().ignore(),
            ),
          ],
        );
      case InvitationUnavailable():
        return _row(
          context,
          leading: const _NoPlate(size: _plateSize),
          title: l10n.inbWorkspaceError,
          subtitle: l10n.inbInvitedBy(isolate(inviter)),
          actions: [
            TTButton(
              label: l10n.retryLabel,
              size: TTButtonSize.sm,
              variant: TTButtonVariant.secondary,
              onPressed: widget.onRetry,
            ),
          ],
        );
    }
  }

  /// The actions stand at the end where there is room, else under the text.
  Widget _row(
    BuildContext context, {
    required Widget leading,
    required String title,
    required String subtitle,
    String? spoken,
    required List<Widget> actions,
  }) {
    final l10n = context.l10n;
    final sent = widget.invitation.createdAt;
    final age = inboxAge(l10n, sent, widget.now);
    final beside =
        context.windowClass != WindowClass.compact &&
        MediaQuery.textScalerOf(context).scale(10) <= 13;
    final buttons = Wrap(spacing: AppSpace.x2, children: actions);

    final row = TTListRow(
      leading: leading,
      title: Text(title, style: context.type.bodyStrong),
      subtitle: Text(subtitle),
      meta: age == null ? null : Text(age),
      trailing: beside ? buttons : null,
      showDivider: beside,
      dense: !beside,
      semanticLabel: [
        ...spoken == null ? [title, subtitle] : [spoken],
        ?inboxMoment(l10n, sent),
      ].map(asSentence).join(' '),
    );
    if (beside) return row;

    final margin = AppBreakpoints.margin(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row,
        Container(
          margin: EdgeInsetsDirectional.only(
            start: margin + _plateSize + AppSpace.x3,
            end: margin,
          ),
          padding: const EdgeInsets.only(bottom: AppSpace.x2),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: context.colors.line)),
          ),
          child: buttons,
        ),
      ],
    );
  }
}

/// Stands where the plate would be when there is no workspace to show.
class _NoPlate extends StatelessWidget {
  const _NoPlate({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppShape.controlRadius,
        border: Border.all(color: context.colors.lineStrong),
      ),
      child: Icon(
        AppIcons.link,
        size: AppIconSizes.sm,
        color: context.colors.textSecondary,
      ),
    ),
  );
}
