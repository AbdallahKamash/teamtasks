import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_chip.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_menu.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_select.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/views/members_screen.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/member_row.dart';

import '../../../../helpers/pump_app.dart';
import 'people_fixture.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    PeopleFixture fixture, {
    Locale locale = kEnglish,
    Brightness brightness = Brightness.light,
    Size size = TestSizes.phone,
    double textScale = 1,
    bool settle = true,
  }) => tester.pumpApp(
    const MembersScreen(workspaceId: 'w1'),
    scaffold: false,
    size: size,
    locale: locale,
    brightness: brightness,
    textScale: textScale,
    settle: settle,
    overrides: fixture.overrides,
  );

  Finder rowOf(String name) =>
      find.ancestor(of: find.text(name), matching: find.byType(MemberRow));
  Finder menuOf(String name) => find.descendant(
    of: rowOf(name),
    matching: find.byWidgetPredicate((w) => w is TTMenuButton),
  );

  Future<void> openMenu(WidgetTester tester, String name) async {
    await tester.tap(menuOf(name));
    await tester.pumpAndSettle();
  }

  group('list', () {
    testWidgets('shows everyone with the current user first', (tester) async {
      await pump(tester, PeopleFixture());
      final names = tester
          .widgetList<MemberRow>(find.byType(MemberRow))
          .map((row) => row.member.uid);
      expect(names, ['sara', 'ahmad', 'lina', 'omar', 'yusuf']);
      expect(
        find.descendant(of: rowOf('Sara Ali'), matching: find.text('You')),
        findsOneWidget,
      );
      expect(find.text('5 people in \u2068Studio North\u2069'), findsOneWidget);
    });

    testWidgets('searches Arabic names without regard to hamza', (
      tester,
    ) async {
      await pump(tester, PeopleFixture(arabic: true), locale: kArabic);
      await tester.enterText(find.byType(TextField), 'احمد');
      await tester.pumpAndSettle();
      expect(find.byType(MemberRow), findsOneWidget);
      expect(find.text('أحمد صالح'), findsOneWidget);
    });

    testWidgets('searches emails and recovers from no match', (tester) async {
      await pump(tester, PeopleFixture());
      await tester.enterText(find.byType(TextField), 'omar@');
      await tester.pumpAndSettle();
      expect(find.byType(MemberRow), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No one matches'), findsOneWidget);
      await tester.tap(find.text('Show everyone'));
      await tester.pumpAndSettle();
      expect(find.byType(MemberRow), findsNWidgets(5));
    });

    testWidgets('filters by role, with counts', (tester) async {
      await pump(tester, PeopleFixture());
      final chip = find.widgetWithText(TTChip, 'Developer');
      expect(tester.widget<TTChip>(chip).count, 2);
      expect(find.widgetWithText(TTChip, 'Designer'), findsNothing);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(find.byType(MemberRow), findsNWidgets(2));
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(find.byType(MemberRow), findsNWidgets(5));
    });

    testWidgets('a failure can be retried', (tester) async {
      final fixture = PeopleFixture()
        ..membersError = FirebaseException(
          plugin: 'cloud_firestore',
          code: 'unavailable',
        );
      await pump(tester, fixture, settle: false);
      await tester.pump(AppMotion.fast);
      await tester.pump();
      expect(find.textContaining('did not load'), findsOneWidget);
      fixture.membersError = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.byType(MemberRow), findsNWidgets(5));
    });
  });

  group('menu', () {
    testWidgets('an admin may act on everyone but themself', (tester) async {
      await pump(tester, PeopleFixture());
      expect(menuOf('Sara Ali'), findsNothing);
      await openMenu(tester, 'Omar Nabil');
      expect(find.text('Change role'), findsOneWidget);
      expect(find.text('Remove from workspace'), findsOneWidget);
    });

    testWidgets('opens on long press too, but not on the own row', (
      tester,
    ) async {
      await pump(tester, PeopleFixture());
      await tester.longPress(find.text('Sara Ali'));
      await tester.pumpAndSettle();
      expect(find.text('Change role'), findsNothing);
      await tester.longPress(find.text('Omar Nabil'));
      await tester.pumpAndSettle();
      expect(find.text('Change role'), findsOneWidget);
    });

    testWidgets('a lead may change roles, not remove, and not touch admins', (
      tester,
    ) async {
      await pump(tester, PeopleFixture(me: 'omar'));
      expect(menuOf('Sara Ali'), findsNothing);
      await openMenu(tester, 'Ahmad Saleh');
      expect(find.text('Change role'), findsOneWidget);
      expect(find.text('Remove from workspace'), findsNothing);
    });

    testWidgets('a developer gets no menu and no invite action', (
      tester,
    ) async {
      await pump(tester, PeopleFixture(me: 'ahmad'));
      expect(find.byType(MemberRow), findsNWidgets(5));
      expect(find.byWidgetPredicate((w) => w is TTMenuButton), findsNothing);
      expect(find.byIcon(AppIcons.invite), findsNothing);
    });

    testWidgets('nothing is offered while permissions load', (tester) async {
      await pump(
        tester,
        PeopleFixture()..permissionsPending = true,
        settle: false,
      );
      await tester.pump();
      expect(find.byType(TTSkeletonList), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is TTMenuButton), findsNothing);
      expect(find.byIcon(AppIcons.invite), findsNothing);
    });
  });

  group('change role', () {
    testWidgets('lists only roles the actor may hand out', (tester) async {
      final fixture = PeopleFixture(me: 'omar');
      await pump(tester, fixture);
      await openMenu(tester, 'Ahmad Saleh');
      await tester.tap(find.text('Change role'));
      await tester.pumpAndSettle();
      // The developer role holds messages_edit, which the lead lacks.
      expect(
        tester
            .widgetList<TTOptionRow>(find.byType(TTOptionRow))
            .map((option) => option.label),
        ['Lead', 'Designer'],
      );
      await tester.tap(find.widgetWithText(TTOptionRow, 'Designer'));
      await tester.pumpAndSettle();
      expect(fixture.membership.roleChanges, [('ahmad', 'design')]);
      expect(find.text('Role updated'), findsOneWidget);
    });

    testWidgets('marks the current role', (tester) async {
      await pump(tester, PeopleFixture());
      await openMenu(tester, 'Omar Nabil');
      await tester.tap(find.text('Change role'));
      await tester.pumpAndSettle();
      final selected = tester
          .widgetList<TTOptionRow>(find.byType(TTOptionRow))
          .where((option) => option.selected);
      expect(selected.single.label, 'Lead');
    });

    testWidgets('explains a refusal', (tester) async {
      final fixture = PeopleFixture()
        ..membership.error = FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
        );
      await pump(tester, fixture);
      await openMenu(tester, 'Omar Nabil');
      await tester.tap(find.text('Change role'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TTOptionRow, 'Developer'));
      await tester.pumpAndSettle();
      expect(find.textContaining('You do not have permission'), findsOneWidget);
    });
  });

  group('remove', () {
    Future<void> askToRemoveOmar(WidgetTester tester) async {
      await openMenu(tester, 'Omar Nabil');
      await tester.tap(find.text('Remove from workspace'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Omar Nabil'), findsWidgets);
    }

    testWidgets('asks first, naming the person', (tester) async {
      final fixture = PeopleFixture();
      await pump(tester, fixture);
      await askToRemoveOmar(tester);
      expect(find.text('Remove \u2068Omar Nabil\u2069?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(fixture.membership.removed, isEmpty);

      await askToRemoveOmar(tester);
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(fixture.membership.removed, ['omar']);
    });

    testWidgets('does nothing when permissions changed while asking', (
      tester,
    ) async {
      final fixture = PeopleFixture();
      await pump(tester, fixture);
      await askToRemoveOmar(tester);
      fixture.permissions.add({
        ...fixture.permissions.value,
        'admin': {'people_delete': true},
        'lead': {'workspace_delete': true, 'people_delete': true},
      });
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(fixture.membership.removed, isEmpty);
      expect(find.textContaining('Cannot remove'), findsOneWidget);
    });

    testWidgets('says so when offline', (tester) async {
      final fixture = PeopleFixture()
        ..membership.error = const NeedsConnectionException('member.remove');
      await pump(tester, fixture);
      await askToRemoveOmar(tester);
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(find.textContaining('internet connection'), findsOneWidget);
    });
  });

  group('invite', () {
    Future<void> open(WidgetTester tester, PeopleFixture fixture) async {
      await pump(tester, fixture);
      await tester.tap(find.widgetWithIcon(TTIconButton, AppIcons.invite));
      await tester.pumpAndSettle();
    }

    Finder email() => find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );

    Future<void> fill(WidgetTester tester, String address) async {
      await tester.enterText(email(), address);
      await tester.tap(find.text('Choose a role'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TTOptionRow, 'Developer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send invitation'));
      await tester.pumpAndSettle();
    }

    testWidgets('points at both fields when they are empty', (tester) async {
      final fixture = PeopleFixture();
      await open(tester, fixture);
      await tester.tap(find.text('Send invitation'));
      await tester.pumpAndSettle();
      expect(find.text('Enter an email address.'), findsOneWidget);
      expect(find.text('Choose a role.'), findsOneWidget);
      expect(fixture.inviting.sent, isEmpty);
    });

    for (final (name, address, message) in [
      ('incomplete', 'omar@', 'This email address is not complete.'),
      ('a member', 'OMAR@example.com', 'This person is already a member.'),
      ('one\'s own', 'sara@test.com', 'This is your own address.'),
      ('invited', 'wait@example.com', 'already has an open invitation'),
      ('unknown', 'who@example.com', 'No TeamTasks account uses this email.'),
    ]) {
      testWidgets('refuses an address that is $name', (tester) async {
        final fixture = PeopleFixture()
          ..inviting.pending.add('wait@example.com');
        await open(tester, fixture);
        await fill(tester, address);
        expect(find.textContaining(message), findsOneWidget);
        expect(fixture.inviting.sent, isEmpty);

        await tester.enterText(email(), 'n');
        await tester.pump();
        expect(find.textContaining(message), findsNothing);
      });
    }

    testWidgets('keeps what was typed when offline', (tester) async {
      final fixture = PeopleFixture()
        ..inviting.error = const NeedsConnectionException('invite.lookup');
      await open(tester, fixture);
      await fill(tester, 'new@example.com');
      expect(find.textContaining('internet connection'), findsOneWidget);
      expect(find.text('new@example.com'), findsOneWidget);
    });

    testWidgets('sends, closes and confirms', (tester) async {
      final fixture = PeopleFixture()..inviting.gate = Completer();
      await open(tester, fixture);
      await tester.enterText(email(), ' New@Example.com ');
      await tester.tap(find.text('Choose a role'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TTOptionRow, 'Developer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send invitation'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      fixture.inviting.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.textContaining('Invitation sent to'), findsOneWidget);
      expect(fixture.inviting.sent.single.email, 'new@example.com');
      expect(fixture.inviting.sent.single.roleId, 'dev');
    });
  });

  group('pending invitations', () {
    testWidgets('can be revoked by whoever may invite', (tester) async {
      final fixture = PeopleFixture(
        invitations: [invitation('new@example.com')],
      );
      await pump(tester, fixture);
      expect(find.text('Pending invitations'), findsOneWidget);
      await tester.tap(find.text('Revoke'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Revoke').last);
      await tester.pumpAndSettle();
      expect(fixture.inviting.revoked, ['w1_new@example.com']);
    });

    testWidgets('are read-only for someone who only manages roles', (
      tester,
    ) async {
      final fixture = PeopleFixture(
        me: 'omar',
        invitations: [invitation('new@example.com')],
        permissions: {
          'admin': allGranted(),
          'lead': {'roles_edit': true},
        },
      );
      await pump(tester, fixture);
      expect(find.text('Pending invitations'), findsOneWidget);
      expect(find.text('Revoke'), findsNothing);
    });

    testWidgets('a failure there leaves the members in view', (tester) async {
      final fixture = PeopleFixture();
      fixture.invitations.addError(
        FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
      );
      await pump(tester, fixture, settle: false);
      await tester.pump(AppMotion.fast);
      await tester.pump();
      expect(find.text('Invitations did not load'), findsOneWidget);
      expect(find.byType(MemberRow), findsNWidgets(5));
    });
  });

  group('appearance', () {
    for (final (:locale, :brightness, :name) in kThemeMatrix) {
      for (final size in [TestSizes.phone, TestSizes.desktop]) {
        testWidgets('$name at ${size.width}', (tester) async {
          await pump(
            tester,
            PeopleFixture(
              arabic: locale == kArabic,
              invitations: [invitation('new@example.com')],
            ),
            locale: locale,
            brightness: brightness,
            size: size,
          );
          expectNoLayoutErrors(tester);
          await expectMeetsA11yGuidelines(tester);
        });
      }
    }

    testWidgets('Arabic at 200% on a small phone', (tester) async {
      await pump(
        tester,
        PeopleFixture(
          arabic: true,
          invitations: [invitation('a.very.long.address@example.com')],
          roles: {
            'admin': 'مدير المشاريع والعمليات التنفيذية العامة',
            'lead': 'قائد فريق',
            'dev': 'مطور واجهات أمامية أول',
          },
        ),
        locale: kArabic,
        size: TestSizes.smallPhone,
        textScale: 2,
      );
      expectNoLayoutErrors(tester);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expectNoLayoutErrors(tester);
      await tester.tap(find.widgetWithIcon(TTIconButton, AppIcons.invite));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('إرسال الدعوة'));
      await tester.tap(find.text('إرسال الدعوة'));
      await tester.pumpAndSettle();
      expectNoLayoutErrors(tester);
    });
  });
}
