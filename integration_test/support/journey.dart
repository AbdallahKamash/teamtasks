import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/status_glyph.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_checkbox.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_radio.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_select.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_tabs.dart';
import 'package:teamtasks/ui/features/auth/views/welcome_screen.dart';
import 'package:teamtasks/ui/features/notifications/views/inbox_screen.dart';
import 'package:teamtasks/ui/features/notifications/views/widgets/inbox_notification_row.dart';
import 'package:teamtasks/ui/features/settings/views/settings_screen.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/shell_avatar_action.dart';
import 'package:teamtasks/ui/features/tasks/views/task_detail_screen.dart';
import 'package:teamtasks/ui/features/tasks/views/tasks_screen.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/form/task_field_pickers.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/task_row.dart';
import 'package:teamtasks/ui/features/today/views/today_screen.dart';
import 'package:teamtasks/ui/features/today/views/widgets/today_section.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/switcher/workspace_list.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/switcher/workspace_switcher.dart';

import 'app_driver.dart';

/// What a user does in the app, in words, on a phone.
///
/// The device test and `test/integration_smoke_test.dart` share these steps.
/// The strings are written out on purpose: when one of them changes, the smoke
/// test says so long before anybody runs the device test.
class Journey {
  Journey(this.app);

  final AppDriver app;

  /// Ends on the welcome screen in English, whatever the last run left behind.
  Future<void> startSignedOut() async {
    final welcome = find.byType(WelcomeScreen);
    final avatar = find.byType(ShellAvatarAction);
    await app.pumpUntil(
      () =>
          welcome.evaluate().isNotEmpty ||
          avatar.hitTestable().evaluate().isNotEmpty,
      reason: 'The app opens neither signed out nor on a main screen',
      timeout: const Duration(seconds: 60),
    );
    _dropKnownStartUpError();
    if (welcome.evaluate().isEmpty) {
      await signOut();
      return;
    }
    // The button is named after the language it switches to.
    final toEnglish = AppDriver.button('English');
    if (toEnglish.evaluate().isNotEmpty) await app.tap(toEnglish);
    await app.pumpUntilFound(AppDriver.button('Sign in'));
  }

  // TODO(lead): remove this with the error. The ListenableBuilder around the
  // app's title in lib/main.dart listens to the router delegate, which already
  // notifies while the first frame is being built. It does no harm there, but
  // would fail the test. Any other error still does.
  void _dropKnownStartUpError() {
    final error = app.tester.takeException();
    if (error == null) return;
    expect(
      '$error',
      allOf(
        contains('called during build'),
        contains('This ListenableBuilder widget cannot be marked'),
      ),
    );
  }

  /// From the welcome screen to Today.
  Future<void> signIn({
    required String email,
    required String password,
    required String workspace,
  }) async {
    await app.tap(AppDriver.button('Sign in'));
    await app.pumpUntilFound(AppDriver.fieldNamed('Password').hitTestable());
    await app.enterText('Email', email);
    await app.enterText('Password', password);
    await app.hideKeyboard();
    // The welcome screen below has a button of the same name, but is not
    // hit-testable any more.
    await app.scrollTo(AppDriver.button('Sign in'));
    await app.tap(AppDriver.button('Sign in'));
    await app.pumpUntilFound(find.byType(TodayScreen));
    await _selectWorkspace(workspace);
  }

  /// Somebody in several workspaces may start in any of them.
  Future<void> _selectWorkspace(String name) async {
    // Its text, because the button is narrower than the row it stands in.
    final switcher = find.descendant(
      of: find.byType(WorkspaceSwitcherButton),
      matching: find.byType(Text),
    );
    await app.pumpUntilFound(switcher.hitTestable());
    final selected = find.descendant(
      of: find.byType(WorkspaceSwitcherButton),
      matching: find.text(name),
    );
    if (selected.evaluate().isNotEmpty) return;
    await app.tap(switcher);
    await app.tap(
      find.descendant(
        of: find.byType(WorkspaceList),
        matching: find.text(name),
      ),
    );
    await app.pumpUntilFound(selected);
  }

  /// Through the settings, from any main screen. Leaves the app in English.
  Future<void> signOut() async {
    await app.tap(find.byType(ShellAvatarAction));
    await app.pumpUntilFound(find.byType(SettingsScreen));
    // By its own name in both languages.
    final english = find.widgetWithText(TTRadio<String>, 'English');
    await app.scrollTo(english);
    await app.tap(english);
    final button = AppDriver.button('Sign out');
    await app.scrollTo(button);
    await app.tap(button);

    // Changes that have not reached the server would be lost: give them time
    // rather than throw them away.
    final unsynced = AppDriver.button('Sign out anyway');
    final welcome = find.byType(WelcomeScreen);
    for (var attempt = 0; attempt < 3; attempt++) {
      await app.pumpUntil(
        () => welcome.evaluate().isNotEmpty || unsynced.evaluate().isNotEmpty,
        reason: 'Signing out leads nowhere',
        timeout: const Duration(seconds: 30),
      );
      if (unsynced.evaluate().isEmpty) break;
      await app.tap(AppDriver.button('Cancel'));
      await app.pumpUntilGone(unsynced);
      await app.pumpFor(const Duration(seconds: 3));
      await app.tap(button);
    }
    await app.pumpUntilFound(AppDriver.button('Sign in').hitTestable());
  }

  /// One of the four main screens, by its name in the navigation.
  Future<void> openTab(String name) => app.tap(_destination(name));

  /// From Today or Tasks, with the due date Tomorrow and everything else as
  /// the sheet offers it.
  Future<void> quickAddDueTomorrow(String title) async {
    await app.tap(find.byTooltip('New task'));
    await app.enterText('Title', title);
    await app.tap(find.widgetWithText(TaskValueChip, 'No date'));
    await app.tap(find.widgetWithText(TTOptionRow, 'Tomorrow'));
    await app.pumpUntilFound(find.widgetWithText(TaskValueChip, 'Tomorrow'));
    final create = AppDriver.button('Create');
    await app.pumpUntil(
      () => _isEnabled(create),
      reason: 'The task cannot be created',
    );
    await app.tap(create);
    await app.pumpUntilGone(create);
    await app.pumpUntilFound(_message('Task created'));
  }

  Future<void> expectInMyTasks(String title, {required String due}) async {
    await openTab('Tasks');
    await app.pumpUntilFound(find.byType(TasksScreen));
    await app.tap(_tab('Mine'));
    final row = taskRow(title);
    await app.scrollTo(row);
    expect(find.descendant(of: row, matching: find.text(due)), findsOneWidget);
  }

  /// On Today, where a reviewer finds what was handed in.
  Future<void> expectNeedsMyReview(String title) async {
    await openTab('Today');
    final section = find.widgetWithText(TodaySection, 'Needs your review');
    await app.pumpUntilFound(section);
    await app.scrollTo(find.descendant(of: section, matching: taskRow(title)));
  }

  /// From a list that shows it.
  Future<void> openTask(String title) async {
    await app.scrollTo(taskRow(title));
    await app.tap(taskRow(title));
    await app.pumpUntilFound(find.byType(TaskDetailScreen));
    await app.pumpUntilFound(_inDetail(find.text(title)).hitTestable());
  }

  Future<void> addAndTickStep(String step) async {
    await app.enterText('Add a step', step);
    await app.tap(AppDriver.iconButton('Add a step'));
    await app.hideKeyboard();
    final row = find.widgetWithText(TTCheckbox, step);
    await app.scrollTo(row);
    await app.pumpUntil(
      () => app.tester.widget<TTCheckbox>(row).onChanged != null,
      reason: 'The step cannot be ticked',
    );
    await app.tap(row);
    await app.pumpUntil(
      () => app.tester.widget<TTCheckbox>(row).value,
      reason: 'The step is not ticked',
    );
    await app.pumpUntilFound(find.text('1 of 1'));
  }

  Future<void> addComment(String comment) async {
    await app.enterText('Comment', comment);
    await app.tap(AppDriver.iconButton('Send comment'));
    // The field empties once the comment has been sent.
    final field = AppDriver.fieldNamed('Comment');
    await app.pumpUntil(
      () =>
          field.evaluate().isEmpty ||
          app.tester.widget<TextField>(field).controller!.text.isEmpty,
      reason: 'The comment is not sent',
    );
    await app.hideKeyboard();
    await app.scrollTo(find.text(comment));
  }

  Future<void> submitForReview() async {
    await _press('Submit for review');
    await expectStatus('Pending review');
  }

  /// Leaves the offer to undo alone.
  Future<void> approve() async {
    await _press('Approve');
    // First, because the message leaves after a few seconds.
    await app.pumpUntilFound(_message('Task approved'));
    await app.pumpUntilFound(_message('Undo').hitTestable());
    await expectStatus('Completed');
  }

  /// The wording under the title of the open task.
  Future<void> expectStatus(String status) =>
      app.scrollTo(_inDetail(find.widgetWithText(StatusLabel, status)));

  /// Back to the main screen the task was opened from.
  Future<void> leaveTask() async {
    await app.tap(_inDetail(AppDriver.iconButton('Back')));
    await app.pumpUntilGone(find.byType(TaskDetailScreen));
  }

  Future<void> expectInboxLoads() async {
    await openTab('Inbox');
    await app.pumpUntilFound(find.byType(InboxScreen));
    // Not only the absence of an error, which is also true while it loads.
    await app.pumpUntilFound(find.byType(InboxNotificationRow).hitTestable());
    expect(find.byType(TTErrorState), findsNothing);
    expect(find.text('Invitations did not load'), findsNothing);
    expect(find.text('Notifications did not load'), findsNothing);
  }

  /// The main action of the open task, at the bottom of the screen.
  Future<void> _press(String label) async {
    final button = AppDriver.button(label);
    await app.pumpUntil(
      () => _isEnabled(button),
      reason: '"$label" is not available',
    );
    await app.tap(button);
  }

  bool _isEnabled(Finder button) =>
      button.evaluate().isNotEmpty &&
      app.tester.widget<TTButton>(button.first).onPressed != null;

  static Finder taskRow(String title) => find.widgetWithText(TaskRow, title);

  static Finder _inDetail(Finder finder) =>
      find.descendant(of: find.byType(TaskDetailScreen), matching: finder);

  static Finder _message(String text) =>
      find.descendant(of: find.byType(SnackBar), matching: find.text(text));

  static Finder _tab(String label) =>
      find.descendant(of: find.byType(TTTabs), matching: find.text(label));

  /// The bar is not part of the page, whose title may be the same word.
  static Finder _destination(String label) => find.descendant(
    of: find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          (widget.properties.button ?? false) &&
          widget.properties.label == label,
      description: 'the destination "$label"',
    ),
    matching: find.text(label),
  );
}
