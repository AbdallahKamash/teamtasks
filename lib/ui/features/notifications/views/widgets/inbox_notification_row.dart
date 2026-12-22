import 'dart:async';

import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/notification_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_menu.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_swipe_action.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/core/utils/display_formatters.dart';
import 'package:teamtasks/ui/features/notifications/notification_text.dart';
import 'package:teamtasks/ui/features/notifications/views/widgets/inbox_time.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart';

enum _RowAction { open, markRead }

/// One notification. The dot at the start marks it as unread.
///
/// An unread one can be marked read without opening it: with a swipe or a
/// long press on a phone, with a button where there is room for one.
class InboxNotificationRow extends StatelessWidget {
  const InboxNotificationRow({
    super.key,
    required this.notification,
    required this.now,
    required this.onOpen,
    required this.onMarkRead,
    this.workspaceName,
  });

  final AppNotificationModel notification;
  final DateTime now;
  final VoidCallback onOpen;
  final VoidCallback onMarkRead;

  /// Null when it goes without saying.
  final String? workspaceName;

  Future<void> _openMenu(BuildContext context, String title) async {
    unawaited(AppHaptics.selection());
    final l10n = context.l10n;
    final action = await showTTMenu<_RowAction>(
      context,
      title: title,
      items: [
        TTMenuItem(
          value: _RowAction.markRead,
          label: l10n.inbMarkRead,
          icon: AppIcons.check,
        ),
        if (notification.opensTask)
          TTMenuItem(
            value: _RowAction.open,
            label: l10n.notificationViewTask,
            icon: AppIcons.tasks,
          ),
      ],
    );
    switch (action) {
      case _RowAction.open:
        onOpen();
      case _RowAction.markRead:
        onMarkRead();
      case null:
    }
  }

  /// The dot fades from up here: what is below is built anew once there is
  /// nothing left to swipe for.
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: notification.isRead ? 0 : 1),
    duration: AppMotion.resolve(context, AppMotion.fast),
    builder: (context, dot, _) => _row(context, dot),
  );

  Widget _row(BuildContext context, double dot) {
    final l10n = context.l10n;
    final type = context.type;
    final compact = context.windowClass == WindowClass.compact;
    final unread = !notification.isRead;
    final title = notification
        .localizedTitle(l10n)
        .orPlaceholder(l10n.notificationDefaultTitle);
    final body = notification.localizedBody(l10n).orPlaceholder('');
    final age = inboxAge(l10n, notification.createdAt, now);
    final workspace = workspaceName;

    final row = Builder(
      // Its context anchors the popup to the row.
      builder: (context) => TTListRow(
        onTap: onOpen,
        onLongPress: unread ? () => unawaited(_openMenu(context, title)) : null,
        // The dot is drawn into this space from the title, to stand level with
        // its first line instead of the middle of the row.
        leading: const SizedBox(width: InboxUnreadDot.size),
        title: Stack(
          clipBehavior: Clip.none,
          children: [
            Text(title, style: unread ? type.bodyStrong : type.body),
            if (dot > 0)
              PositionedDirectional(
                start: -(InboxUnreadDot.size + AppSpace.x3),
                top: (_lineHeight(context) - InboxUnreadDot.size) / 2,
                child: Opacity(opacity: dot, child: const InboxUnreadDot()),
              ),
          ],
        ),
        subtitle: body.isEmpty && workspace == null
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpace.x1,
                children: [
                  if (body.isNotEmpty) Text(body),
                  if (workspace != null)
                    NameText(workspace, maxLines: 1, style: type.caption),
                ],
              ),
        meta: age == null ? null : Text(age),
        trailing: compact
            ? null
            : SizedBox(
                width: _buttonWidth,
                child: unread
                    // The row offers the same to screen readers.
                    ? ExcludeSemantics(
                        child: TTIconButton(
                          icon: AppIcons.check,
                          label: l10n.inbMarkRead,
                          onPressed: onMarkRead,
                        ),
                      )
                    : null,
              ),
        semanticLabel: [
          if (unread) l10n.inbUnread,
          title,
          if (body.isNotEmpty) body,
          ?workspace,
          ?inboxMoment(l10n, notification.createdAt),
        ].map(asSentence).join(' '),
      ),
    );
    if (!compact) {
      return MergeSemantics(
        child: Semantics(
          customSemanticsActions: {
            if (unread)
              CustomSemanticsAction(label: l10n.inbMarkRead): onMarkRead,
          },
          child: row,
        ),
      );
    }
    return TTSwipeAction(
      label: l10n.inbMarkRead,
      icon: AppIcons.check,
      enabled: unread,
      onTriggered: onMarkRead,
      child: row,
    );
  }

  static double _lineHeight(BuildContext context) {
    final style = context.type.bodyStrong;
    return MediaQuery.textScalerOf(context).scale(style.fontSize!) *
        style.height!;
  }

  /// Kept free on read rows, so that the times stay in one column.
  static const double _buttonWidth = 48;
}

/// The mark of something unread. The row says "Unread" in its own label.
class InboxUnreadDot extends StatelessWidget {
  const InboxUnreadDot({super.key});

  static const double size = AppSpace.x2;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.signal,
        shape: BoxShape.circle,
      ),
    ),
  );
}

extension InboxTarget on AppNotificationModel {
  /// Whether there is a task behind it. The task may have been deleted.
  bool get opensTask => relatedId?.isNotEmpty ?? false;
}
