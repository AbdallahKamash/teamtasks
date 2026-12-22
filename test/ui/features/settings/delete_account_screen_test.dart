import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/features/settings/view_models/account_view_model.dart';
import 'package:teamtasks/ui/features/settings/views/widgets/settings_page.dart';

import '../../../helpers/pump_app.dart';
import 'settings_harness.dart';

final _delete = find.widgetWithText(TTButton, 'Delete account');

bool _enabled(WidgetTester tester) =>
    tester.widget<TTButton>(_delete).onPressed != null;

Future<void> _fill(
  WidgetTester tester, {
  String password = 'secret',
  String word = 'DELETE',
}) async {
  await tester.enterText(fieldNamed('Current password'), password);
  await tester.enterText(fieldNamed('Type “DELETE” to confirm'), word);
  await tester.pumpAndSettle();
}

Future<void> _confirm(WidgetTester tester) async {
  await _fill(tester);
  await tester.ensureVisible(_delete);
  await tester.tap(_delete);
  await tester.pump();
}

void main() {
  testWidgets('needs both the password and the word', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settingsDeleteAccount);
    expect(_enabled(tester), isFalse);
    await _fill(tester, word: '');
    expect(_enabled(tester), isFalse);
    await _fill(tester, password: '');
    expect(_enabled(tester), isFalse);
    await _fill(tester, word: 'delet');
    expect(_enabled(tester), isFalse);
    await _fill(tester);
    expect(_enabled(tester), isTrue);
  });

  testWidgets('says why the button is off, until it is not', (tester) async {
    final handle = tester.ensureSemantics();
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settingsDeleteAccount);
    const why =
        'To delete the account, enter your password and type '
        '\u2068DELETE\u2069.';
    expect(find.text(why), findsOneWidget);
    expect(find.bySemanticsLabel('Delete account. $why'), findsOneWidget);
    await _fill(tester);
    expect(find.text(why), findsNothing);
    expect(find.bySemanticsLabel('Delete account. $why'), findsNothing);

    h.blocks = kBlocks;
    h.container.invalidate(accountDeletionBlocksProvider);
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(
        'Delete account. Not available while you are an admin of a workspace.',
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('the word is Arabic in Arabic', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settingsDeleteAccount, locale: kArabic);
    await tester.enterText(find.byType(TextField).first, 'secret');
    await tester.enterText(find.byType(TextField).last, 'حذف');
    await tester.pumpAndSettle();
    final button = tester.widget<TTButton>(find.byType(TTButton));
    expect(button.onPressed, isNotNull);
  });

  testWidgets('goes through the transition, once', (tester) async {
    final h = SettingsHarness()..transition.deleting = Completer();
    await h.pump(tester, AppRoutes.settingsDeleteAccount);
    await _confirm(tester);
    expect(tester.widget<TTButton>(_delete).loading, isTrue);
    await tester.tap(_delete, warnIfMissed: false);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(h.location, AppRoutes.settingsDeleteAccount);

    // The real transition has taken the user to the welcome screen by now.
    h.router.go(AppRoutes.workspace);
    await tester.pump(const Duration(seconds: 1));
    h.transition.deleting!.complete();
    await tester.pumpAndSettle();
    expect(h.transition.deletions, ['secret']);
    expect(find.text('Account deleted'), findsOneWidget);
  });

  testWidgets('a wrong password is said beside the field', (tester) async {
    final h = SettingsHarness()
      ..transition.deleteError = FirebaseAuthException(code: 'wrong-password');
    await h.pump(tester, AppRoutes.settingsDeleteAccount);
    await _confirm(tester);
    await tester.pumpAndSettle();
    expect(find.text(h.l10n.acctWrongPasswordMessage), findsOneWidget);
    expect(find.byType(InlineError), findsNothing);
  });

  testWidgets('other failures are said above the button', (tester) async {
    final h = SettingsHarness()
      ..transition.deleteError = const NeedsConnectionException('x');
    await h.pump(tester, AppRoutes.settingsDeleteAccount);
    await _confirm(tester);
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(InlineError, h.l10n.acctNeedsConnectionMessage),
      findsOneWidget,
    );
  });

  testWidgets('workspaces in the way are named, and link to themselves', (
    tester,
  ) async {
    final h = SettingsHarness()..blocks = kBlocks;
    await h.pump(tester, AppRoutes.settingsDeleteAccount);
    expect(_enabled(tester), isFalse);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('You are the only admin'), findsOneWidget);
    expect(find.text('You are an admin'), findsOneWidget);

    await tester.ensureVisible(find.text('مكتب الرياض'));
    await tester.tap(find.text('مكتب الرياض'));
    await tester.pumpAndSettle();
    expect(h.container.read(selectedWorkspaceIdProvider), 'w2');
    expect(h.location, AppRoutes.workspace);
  });

  testWidgets('checking again brings the form back', (tester) async {
    final h = SettingsHarness()..blocks = kBlocks;
    await h.pump(tester, AppRoutes.settingsDeleteAccount);
    h.blocks = const [];
    await tester.ensureVisible(find.text('Check again'));
    await tester.tap(find.text('Check again'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNWidgets(2));
  });

  testWidgets('a refusal the check had missed blocks as well', (tester) async {
    final h = SettingsHarness()
      ..transition.deleteError = const AccountDeletionBlockedException(kBlocks);
    await h.pump(tester, AppRoutes.settingsDeleteAccount);
    await _confirm(tester);
    await tester.pumpAndSettle();
    expect(find.text('Studio'), findsOneWidget);
    expect(_enabled(tester), isFalse);
  });

  testWidgets('an account without a password gets an explanation', (
    tester,
  ) async {
    final h = SettingsHarness(user: SettingsUser(methods: ['google.com']));
    await h.pump(tester, AppRoutes.settingsDeleteAccount);
    expect(find.text(h.l10n.stgNoPasswordDelete), findsOneWidget);
    expect(find.byType(TTButton), findsNothing);
  });
}
