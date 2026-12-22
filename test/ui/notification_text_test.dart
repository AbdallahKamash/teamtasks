import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/notification_model.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/ui/features/notifications/notification_text.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  // Written by an Arabic-speaking sender: stored text is Arabic.
  AppNotificationModel note(String type, {Map<String, String>? params}) =>
      AppNotificationModel(
        id: 'n1',
        userId: 'dev',
        workspaceId: 'w1',
        title: 'نص عربي',
        body: 'نص المحتوى بالعربية',
        type: type,
        createdAt: DateTime(2026),
        params: params,
      );

  test('shows task notifications in the reader\'s language', () {
    final n = note('task_assigned', params: {'taskTitle': 'Fix login'});
    expect(n.localizedTitle(en), en.notifTaskAssignedTitle);
    expect(n.localizedBody(en), en.notifTaskAssignedBody('Fix login'));
  });

  test('includes the rejection reason when there is one', () {
    final withReason = note(
      'task_rejected',
      params: {'taskTitle': 'Fix login', 'reason': 'Spacing'},
    );
    expect(
      withReason.localizedBody(en),
      en.notifTaskRejectedBodyWithReason('Fix login', 'Spacing'),
    );
    final withoutReason = note(
      'task_rejected',
      params: {'taskTitle': 'Fix login'},
    );
    expect(
      withoutReason.localizedBody(en),
      en.notifTaskRejectedBody('Fix login'),
    );
  });

  test('falls back to the stored text for older notifications', () {
    final legacy = note('task_assigned');
    expect(legacy.localizedTitle(en), 'نص عربي');
    expect(legacy.localizedBody(en), 'نص المحتوى بالعربية');
    final info = note('info', params: {'taskTitle': 'x'});
    expect(info.localizedTitle(en), 'نص عربي');
  });
}
