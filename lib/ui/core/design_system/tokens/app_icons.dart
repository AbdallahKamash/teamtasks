import 'package:material_ui/material_ui.dart';

/// The app's icon vocabulary. Screens name the meaning, never the glyph, so the
/// family can be swapped in this file.
///
/// Backed by Material's outlined set: `phosphor_flutter` 2.1.0 extends
/// `IconData`, which is a final class in this Flutter version, so it does not
/// compile.
///
/// [back], [forward], [chevronEnd], [send] and [logout] mirror in RTL.
abstract final class AppIcons {
  // Navigation. The filled variant is only for the selected destination.
  static const IconData today = Icons.today_outlined;
  static const IconData todaySelected = Icons.today;
  static const IconData tasks = Icons.assignment_outlined;
  static const IconData tasksSelected = Icons.assignment;
  static const IconData inbox = Icons.inbox_outlined;
  static const IconData inboxSelected = Icons.inbox;
  static const IconData workspace = Icons.workspaces_outlined;
  static const IconData workspaceSelected = Icons.workspaces;
  static const IconData settings = Icons.settings_outlined;

  // Movement and structure.
  static const IconData add = Icons.add_outlined;
  static const IconData close = Icons.close_outlined;
  static const IconData back = Icons.arrow_back_outlined;
  static const IconData forward = Icons.arrow_forward_outlined;
  static const IconData chevronDown = Icons.expand_more_outlined;
  static const IconData chevronEnd = Icons.chevron_right_outlined;

  // Actions.
  static const IconData search = Icons.search_outlined;
  static const IconData filter = Icons.filter_list_outlined;
  static const IconData sort = Icons.swap_vert_outlined;
  static const IconData dragHandle = Icons.drag_indicator_outlined;
  static const IconData more = Icons.more_horiz_outlined;
  static const IconData edit = Icons.edit_outlined;
  static const IconData delete = Icons.delete_outlined;
  static const IconData check = Icons.check_outlined;
  static const IconData invite = Icons.person_add_outlined;
  static const IconData send = Icons.send_outlined;
  static const IconData link = Icons.link_outlined;
  static const IconData eye = Icons.visibility_outlined;
  static const IconData eyeOff = Icons.visibility_off_outlined;
  static const IconData refresh = Icons.refresh_outlined;

  /// `Icons.logout_outlined`, which Material does not mirror although its arrow
  /// points to the end edge.
  static const IconData logout = IconData(
    0xf199,
    fontFamily: 'MaterialIcons',
    matchTextDirection: true,
  );

  // Things.
  static const IconData calendar = Icons.calendar_month_outlined;
  static const IconData clock = Icons.schedule_outlined;
  static const IconData user = Icons.person_outlined;
  static const IconData users = Icons.group_outlined;
  static const IconData role = Icons.badge_outlined;
  static const IconData comment = Icons.chat_bubble_outline;
  static const IconData checklist = Icons.checklist_outlined;
  static const IconData bell = Icons.notifications_outlined;
  static const IconData language = Icons.language_outlined;
  static const IconData theme = Icons.contrast_outlined;
  static const IconData lock = Icons.lock_outlined;
  static const IconData mail = Icons.mail_outlined;

  // Status messages.
  static const IconData warning = Icons.warning_amber_outlined;
  static const IconData info = Icons.info_outlined;
  static const IconData error = Icons.error_outline;
  static const IconData offline = Icons.cloud_off_outlined;
}
