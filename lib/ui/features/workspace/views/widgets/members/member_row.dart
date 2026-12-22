import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_menu.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_tag.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/view_models/members_directory.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_text.dart';

enum _MemberAction { changeRole, remove }

/// One person: picture, name, email, and their role at the end edge.
///
/// The menu holds only what [actions] allows and is absent when that is
/// nothing.
class MemberRow extends StatelessWidget {
  const MemberRow({
    super.key,
    required this.member,
    required this.roleName,
    required this.isMe,
    required this.actions,
    required this.busy,
    required this.onChangeRole,
    required this.onRemove,
  });

  final WorkspaceMemberModel member;
  final String roleName;
  final bool isMe;
  final MemberActions actions;
  final bool busy;

  /// Receives the context of the row, for a popover to open under.
  final ValueChanged<BuildContext> onChangeRole;
  final VoidCallback onRemove;

  static const double _avatarSize = 40;
  static const double _roleWidth = 120;
  static const double _wideRoleWidth = 280;

  List<TTMenuItem<_MemberAction>> _items(BuildContext context) => [
    if (actions.changeRole)
      TTMenuItem(
        value: _MemberAction.changeRole,
        label: context.l10n.pplChangeRole,
        icon: AppIcons.role,
      ),
    if (actions.remove)
      TTMenuItem(
        value: _MemberAction.remove,
        label: context.l10n.pplRemove,
        icon: AppIcons.delete,
        destructive: true,
      ),
  ];

  void _act(BuildContext context, _MemberAction action) => switch (action) {
    _MemberAction.changeRole => onChangeRole(context),
    _MemberAction.remove => onRemove(),
  };

  Future<void> _openMenu(BuildContext context, String title) async {
    final action = await showTTMenu(
      context,
      title: title,
      items: _items(context),
    );
    if (action != null && context.mounted) _act(context, action);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = memberName(l10n, member.displayName);
    final hasMenu = !actions.isEmpty && !busy;
    return Builder(
      builder: (rowContext) => TTListRow(
        semanticLabel: joinNames(l10n, [
          name,
          if (isMe) l10n.pplYou,
          roleName,
          if (member.email.isNotEmpty) member.email,
        ]),
        leading: ExcludeSemantics(
          child: TTAvatar(name: name, imageUrl: member.pfp, size: _avatarSize),
        ),
        title: Wrap(
          spacing: AppSpace.x2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            NameText(name),
            if (isMe) TTTag(label: l10n.pplYou),
          ],
        ),
        subtitle: member.email.isEmpty ? null : Text(isolateLtr(member.email)),
        meta: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: context.windowClass == WindowClass.compact
                ? _roleWidth
                : _wideRoleWidth,
          ),
          child: NameText(roleName),
        ),
        trailing: busy
            ? SizedBox.square(
                dimension: AppIconSizes.md,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: context.colors.textPrimary,
                  semanticsLabel: l10n.dsLayoutLoading,
                ),
              )
            : hasMenu
            ? Builder(
                builder: (buttonContext) => TTMenuButton(
                  label: l10n.pplActionsFor(isolate(name)),
                  title: name,
                  items: _items(context),
                  onSelected: (action) => _act(buttonContext, action),
                ),
              )
            : null,
        onLongPress: hasMenu
            ? () => unawaited(_openMenu(rowContext, name))
            : null,
      ),
    );
  }
}
