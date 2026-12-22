import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_date_field.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import 'settings_harness.dart';

final _save = find.widgetWithText(TTButton, 'Save');

Future<Map<String, dynamic>?> _stored(SettingsHarness h) async =>
    (await h.db.doc('users/u1').get()).data();

Future<void> _back(WidgetTester tester) async {
  await tester.tap(find.widgetWithIcon(TTIconButton, AppIcons.back));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('saves the name and goes back', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settingsProfile);
    expect(tester.widget<TTButton>(_save).onPressed, isNull);

    await tester.enterText(fieldNamed('Display name'), ' Sara Omar ');
    await tester.pump();
    await tester.tap(_save);
    await tester.pumpAndSettle();
    expect(h.location, AppRoutes.settings);
    expect(find.text('Profile updated'), findsOneWidget);
    expect((await _stored(h))?['displayName'], 'Sara Omar');
  });

  testWidgets('says what is wrong beside the field', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settingsProfile);
    await tester.enterText(fieldNamed('Display name'), ' ');
    await tester.enterText(fieldNamed('Picture link'), 'sara.png');
    await tester.pumpAndSettle();
    await tester.tap(_save);
    await tester.pumpAndSettle();
    expect(find.text(h.l10n.validationDisplayNameEmpty), findsOneWidget);
    expect(find.text(h.l10n.validationInvalidHttpUrl), findsOneWidget);
    expect(await _stored(h), isNull);

    await tester.enterText(fieldNamed('Display name'), 'Sara');
    await tester.pumpAndSettle();
    expect(find.text(h.l10n.validationDisplayNameEmpty), findsNothing);
  });

  testWidgets('a later profile does not touch what was typed', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settingsProfile);
    await tester.enterText(fieldNamed('Display name'), 'Draft');
    h.profile.add(kSara.copyWith(displayName: 'From the server'));
    await tester.pumpAndSettle();
    expect(find.text('Draft'), findsOneWidget);
    expect(find.text('From the server'), findsNothing);
  });

  testWidgets('leaving asks only when something changed', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settingsProfile);
    final name = fieldNamed('Display name');
    await tester.enterText(name, 'Draft');
    await tester.pumpAndSettle();
    await _back(tester);
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(h.location, AppRoutes.settingsProfile);

    await _back(tester);
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(h.location, AppRoutes.settings);
  });

  testWidgets('typing the old name back leaves nothing to discard', (
    tester,
  ) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settingsProfile);
    await tester.enterText(fieldNamed('Display name'), 'Draft');
    await tester.enterText(fieldNamed('Display name'), 'Sara Ali');
    await tester.pumpAndSettle();
    await _back(tester);
    expect(h.location, AppRoutes.settings);
  });

  testWidgets('the birth date can be cleared', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settingsProfile);
    await tester.tap(find.textContaining('1998'));
    await tester.pumpAndSettle();
    expect(find.text('Tomorrow'), findsNothing);
    await tester.tap(find.text('No date'));
    await tester.pumpAndSettle();
    expect(find.text('Not set'), findsOneWidget);
    await tester.tap(_save);
    await tester.pumpAndSettle();
    final stored = await _stored(h);
    expect(stored, containsPair('dob', null));
  });

  testWidgets('a birth date is not in the future', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settingsProfile);
    final field = tester.widget<TTDateField>(find.byType(TTDateField));
    expect(field.lastDate, DateTime(2026, 3, 4));
    expect(field.firstDate, DateTime(1900));
  });

  testWidgets('the picture is previewed once typing pauses', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settingsProfile);
    String? shown() => tester.widget<TTAvatar>(find.byType(TTAvatar)).imageUrl;
    await tester.enterText(fieldNamed('Picture link'), 'https://a.co/s.png');
    await tester.pump();
    expect(shown(), isEmpty);
    await tester.pump(const Duration(seconds: 1));
    expect(shown(), 'https://a.co/s.png');
  });

  testWidgets('the email is shown but not editable', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settingsProfile);
    expect(tester.widget<TextField>(fieldNamed('Email')).enabled, isFalse);
    expect(find.text('Your email cannot be changed here.'), findsOneWidget);
  });

  testWidgets('a failed load offers to try again', (tester) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settingsProfile, loadProfile: false);
    h.profile.addError(Exception('refused'));
    await tester.pumpAndSettle();
    expect(find.byType(TTErrorState), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    h.profile.add(kSara);
    await tester.pumpAndSettle();
    expect(fieldNamed('Display name'), findsOneWidget);
  });

  testWidgets('an account without a profile starts from the sign-in', (
    tester,
  ) async {
    final h = SettingsHarness();
    await h.pump(tester, AppRoutes.settingsProfile, loadProfile: false);
    h.profile.add(null);
    await tester.pumpAndSettle();
    expect(find.text('Sara Ali'), findsOneWidget);
    expect(find.text('sara@studio.com'), findsOneWidget);
  });
}
