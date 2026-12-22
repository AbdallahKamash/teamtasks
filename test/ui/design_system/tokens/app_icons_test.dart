import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/app_icons.dart';

void main() {
  test('directional icons mirror in RTL; checks and clocks do not', () {
    for (final icon in [
      AppIcons.back,
      AppIcons.forward,
      AppIcons.chevronEnd,
      AppIcons.send,
      AppIcons.logout,
    ]) {
      expect(icon.matchTextDirection, isTrue, reason: '$icon');
    }
    for (final icon in [AppIcons.check, AppIcons.clock]) {
      expect(icon.matchTextDirection, isFalse, reason: '$icon');
    }
  });

  test('the mirrored logout icon is still the Material logout glyph', () {
    expect(AppIcons.logout.codePoint, Icons.logout_outlined.codePoint);
    expect(AppIcons.logout.fontFamily, Icons.logout_outlined.fontFamily);
  });

  test('navigation icons have a distinct selected variant', () {
    for (final (rest, selected) in [
      (AppIcons.today, AppIcons.todaySelected),
      (AppIcons.tasks, AppIcons.tasksSelected),
      (AppIcons.inbox, AppIcons.inboxSelected),
      (AppIcons.workspace, AppIcons.workspaceSelected),
    ]) {
      expect(rest, isNot(selected));
    }
  });
}
