import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_checkbox.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_switch.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/views/roles_screen.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/reporting_lines.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_edits_bar.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/role_page.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/roles_matrix.dart';

import '../../../../helpers/pump_app.dart';
import '../../tasks/rebuilds.dart';
import '../members/people_fixture.dart';

void main() {
  const screen = RolesScreen(workspaceId: 'w1');

  Future<void> open(
    WidgetTester tester,
    PeopleFixture fixture, {
    Size size = TestSizes.phone,
    Locale locale = kEnglish,
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) => tester.pumpApp(
    screen,
    scaffold: false,
    size: size,
    locale: locale,
    brightness: brightness,
    textScale: textScale,
    overrides: fixture.overrides,
  );

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openRole(WidgetTester tester, String name) =>
      tapAndSettle(tester, find.text(name).last);

  Finder permission(String key) => find.byKey(ValueKey(key));
  TTSwitch switchOf(WidgetTester tester, String key) =>
      tester.widget<TTSwitch>(permission(key));

  group('on a phone', () {
    testWidgets('lists the roles and draws who reviews whom', (tester) async {
      await open(tester, PeopleFixture());
      expect(find.byType(RolesMatrix), findsNothing);
      expect(find.textContaining('2 people'), findsOneWidget);
      expect(find.textContaining('Reports to'), findsNWidgets(2));
      expect(find.text('Your role'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          RegExp('Developer.* reports to .*Lead.*Lead.* reports to .*Admin'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows a switch per permission and none for messages', (
      tester,
    ) async {
      await open(tester, PeopleFixture());
      await openRole(tester, 'Developer');
      expect(find.byType(TTSwitch), findsNWidgets(11));
      expect(find.textContaining('essage'), findsNothing);
      for (final toggle in tester.widgetList<TTSwitch>(find.byType(TTSwitch))) {
        expect(toggle.onChanged, isNotNull);
        expect(toggle.subtitle, isNotEmpty);
      }
    });

    testWidgets('locks what the user lacks, and says why', (tester) async {
      await open(tester, PeopleFixture(me: 'omar'));
      await openRole(tester, 'Developer');
      expect(switchOf(tester, 'tasks_edit').onChanged, isNotNull);
      final locked = switchOf(tester, 'tasks_delete');
      expect(locked.onChanged, isNull);
      expect(locked.subtitle, contains('You do not have this permission'));
      expect(find.text('Delete role'), findsNothing);
    });

    testWidgets('locks every permission of the user\'s own role', (
      tester,
    ) async {
      await open(tester, PeopleFixture());
      await openRole(tester, 'Admin');
      expect(find.textContaining('This is your own role'), findsOneWidget);
      for (final toggle in tester.widgetList<TTSwitch>(find.byType(TTSwitch))) {
        expect(toggle.onChanged, isNull);
      }
      expect(find.text('Delete role'), findsNothing);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('has nothing to edit for someone who may only look', (
      tester,
    ) async {
      await open(tester, PeopleFixture(me: 'ahmad'));
      expect(
        find.text('You can view roles, but not change them.'),
        findsOneWidget,
      );
      expect(find.byIcon(AppIcons.add), findsNothing);
      await openRole(tester, 'Lead');
      expect(find.byType(TTSwitch), findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Allowed'), findsWidgets);
      expect(find.text('Not allowed'), findsWidgets);
      expect(find.text('Delete role'), findsNothing);
    });

    testWidgets('saves an edit from the bar and says so', (tester) async {
      final fixture = PeopleFixture();
      await open(tester, fixture);
      await openRole(tester, 'Developer');
      expect(find.text('Save'), findsNothing);
      await tapAndSettle(tester, permission('tasks_edit'));
      expect(find.text('Unsaved changes'), findsOneWidget);
      expect(fixture.saving.saves, isEmpty);

      fixture.saving.gate = Completer();
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(switchOf(tester, 'tasks_edit').onChanged, isNull);
      fixture.saving.gate!.complete();
      await tester.pumpAndSettle();
      expect(fixture.saving.saves.single.permissions['dev'], {
        'tasks_add': true,
        'messages_edit': true,
        'tasks_edit': true,
      });
      expect(find.text('Unsaved changes'), findsNothing);
    });

    testWidgets('keeps the edits and explains a failed save', (tester) async {
      final fixture = PeopleFixture()
        ..saving.error = FirebaseException(
          plugin: 'cloud_firestore',
          code: 'permission-denied',
        );
      await open(tester, fixture);
      await openRole(tester, 'Developer');
      await tapAndSettle(tester, permission('tasks_edit'));
      await tester.tap(find.text('Save'));
      await tester.pump();
      await tester.pump(AppMotion.slow);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Unsaved changes'), findsOneWidget);
      expect(switchOf(tester, 'tasks_edit').value, isTrue);
    });

    testWidgets('discarding asks, then restores the name field too', (
      tester,
    ) async {
      await open(tester, PeopleFixture());
      await openRole(tester, 'Developer');
      await tester.enterText(find.byType(TextField), 'Engineer');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Discard').last);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'Developer'), findsOneWidget);
      expect(find.text('Unsaved changes'), findsNothing);
    });

    testWidgets('says at once that a name is missing or taken', (tester) async {
      await open(tester, PeopleFixture());
      await openRole(tester, 'Developer');
      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();
      expect(find.text('Enter a name.'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'lead');
      await tester.pumpAndSettle();
      expect(find.text('Another role has this name.'), findsOneWidget);
    });

    testWidgets('refuses a circle at the field', (tester) async {
      await open(tester, PeopleFixture());
      await openRole(tester, 'Admin');
      await tester.tap(find.text('No one: completes work directly'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Developer').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('already reports to'), findsOneWidget);
      expect(find.text('No one: completes work directly'), findsOneWidget);
      expect(find.text('Unsaved changes'), findsNothing);
    });

    testWidgets('a draft survives live changes and says what clashed', (
      tester,
    ) async {
      final fixture = PeopleFixture();
      await open(tester, fixture);
      await openRole(tester, 'Developer');
      await tester.enterText(find.byType(TextField), 'Engineer');
      await tester.pumpAndSettle();
      fixture.workspaces.add(
        fixture.workspaces.value.copyWith(
          roles: {...fixture.workspaces.value.roles!, 'dev': 'Coder'},
        ),
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'Engineer'), findsOneWidget);
      expect(find.textContaining('Someone else also changed'), findsOneWidget);
    });

    testWidgets('a draft survives a pull to refresh', (tester) async {
      final fixture = PeopleFixture();
      await open(tester, fixture);
      await openRole(tester, 'Developer');
      await tester.enterText(find.byType(TextField), 'Engineer');
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(AppIcons.back));
      await tester.pumpAndSettle();
      final loads = fixture.memberLoads;
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();
      expect(fixture.memberLoads, greaterThan(loads));
      expect(find.text('Engineer'), findsNWidgets(2));
      expect(find.text('Unsaved changes'), findsOneWidget);
    });

    testWidgets('the page closes when someone deletes the role', (
      tester,
    ) async {
      final fixture = PeopleFixture();
      await open(tester, fixture);
      await openRole(tester, 'Designer');
      fixture.workspaces.add(
        fixture.workspaces.value.copyWith(
          roles: {...fixture.workspaces.value.roles!}..remove('design'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RolePage), findsNothing);
      expect(find.text('Designer'), findsNothing);
    });

    testWidgets('refuses to delete a role in use', (tester) async {
      final fixture = PeopleFixture()..membership.usage['dev'] = 2;
      await open(tester, fixture);
      await openRole(tester, 'Developer');
      await tapAndSettle(tester, find.text('Delete role'));
      expect(find.textContaining('Delete \u2068Developer'), findsOneWidget);
      await tester.tap(find.text('Delete role').last);
      await tester.pump();
      await tester.pump(AppMotion.slow);
      await tester.pump(AppMotion.slow);
      expect(find.textContaining('2 people have this role'), findsOneWidget);
      expect(find.byType(RolePage), findsOneWidget);
    });

    testWidgets('deletes an unused role when saved', (tester) async {
      final fixture = PeopleFixture();
      await open(tester, fixture);
      await openRole(tester, 'Designer');
      await tapAndSettle(tester, find.text('Delete role'));
      await tester.tap(find.text('Delete role').last);
      await tester.pumpAndSettle();
      expect(find.byType(RolePage), findsNothing);
      expect(fixture.saving.saves, isEmpty);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(fixture.saving.saves.single.roles, isNot(contains('design')));
    });

    testWidgets('adds a role and opens it', (tester) async {
      await open(tester, PeopleFixture());
      await tester.tap(find.byIcon(AppIcons.add));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Lead');
      await tester.tap(find.text('Add role').last);
      await tester.pumpAndSettle();
      expect(find.text('Another role has this name.'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Tester');
      await tester.tap(find.text('Add role').last);
      await tester.pumpAndSettle();
      expect(find.byType(RolePage), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Tester'), findsOneWidget);
      expect(find.text('Unsaved changes'), findsOneWidget);
    });

    testWidgets('the add sheet asks before a typed name is lost', (
      tester,
    ) async {
      await open(tester, PeopleFixture());
      Future<void> openSheet() async {
        await tester.tap(find.byIcon(AppIcons.add));
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsOneWidget);
      }

      final waysOut = <String, Future<void> Function()>{
        'Escape': () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
        'the scrim': () => tester.tapAt(const Offset(200, 40)),
        'the back gesture': () => tester.binding.handlePopRoute(),
        'the close button': () => tester.tap(find.byIcon(AppIcons.close)),
      };
      for (final MapEntry(key: way, value: leave) in waysOut.entries) {
        await openSheet();
        await leave();
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsNothing, reason: '$way, empty');

        await openSheet();
        await tester.enterText(find.byType(TextField), 'Tester');
        await tester.pump();
        await leave();
        await tester.pumpAndSettle();
        expect(find.text('Discard changes?'), findsOneWidget, reason: way);
        await tester.tap(find.text('Keep editing'));
        await tester.pumpAndSettle();
        expect(find.text('Tester'), findsOneWidget, reason: way);

        await leave();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Discard'));
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsNothing, reason: way);
        expect(find.text('Tester'), findsNothing, reason: way);
      }
    });
  });

  testWidgets('leaving with unsaved changes asks first', (tester) async {
    await tester.pumpApp(
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => screen),
          ),
          child: const Text('go'),
        ),
      ),
      size: TestSizes.desktop,
      overrides: PeopleFixture().overrides,
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TTCheckbox).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(AppIcons.back));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(find.text('Unsaved changes'), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.back));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(find.byType(RolesScreen), findsNothing);
  });

  group('the bar', () {
    Finder bar() => find.text('Unsaved changes').hitTestable();

    testWidgets('slides in and out', (tester) async {
      await open(tester, PeopleFixture());
      await openRole(tester, 'Developer');
      expect(find.text('Unsaved changes'), findsNothing);
      await tester.ensureVisible(permission('tasks_edit'));
      await tester.pumpAndSettle();
      await tester.tap(permission('tasks_edit'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      double height() => tester.getSize(find.byType(RoleEditsBar).last).height;
      final part = height();
      expect(part, greaterThan(0));
      await tester.pumpAndSettle();
      final full = height();
      expect(part, lessThan(full));
      expect(bar(), findsOneWidget);

      await tester.tap(permission('tasks_edit'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(height(), inExclusiveRange(0, full));
      expect(find.text('Save').hitTestable(), findsNothing);
      await tester.pumpAndSettle();
      expect(height(), 0);
    });

    testWidgets('is there at once on a page that opens with changes', (
      tester,
    ) async {
      await open(tester, PeopleFixture());
      await openRole(tester, 'Developer');
      await tapAndSettle(tester, permission('tasks_edit'));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      final full = tester.getSize(find.byType(RoleEditsBar)).height;
      await tester.tap(find.text('Designer').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));
      expect(tester.getSize(find.byType(RoleEditsBar).last).height, full);
      await tester.pumpAndSettle();
    });
  });

  group('on a desktop', () {
    testWidgets('shows a table with labelled cells', (tester) async {
      final handle = tester.ensureSemantics();
      final fixture = PeopleFixture();
      await open(tester, fixture, size: TestSizes.desktop);
      expect(find.byType(RolesMatrix), findsOneWidget);
      expect(find.byType(TTCheckbox), findsNWidgets(44));
      // The user's own role, and nothing else.
      expect(find.byIcon(AppIcons.lock), findsNWidgets(11));

      Finder cell(String state) =>
          find.bySemanticsLabel(RegExp('Developer.*: Edit tasks, $state'));
      expect(
        tester.getSemantics(cell('off')),
        isSemantics(hasCheckedState: true, isChecked: false, isEnabled: true),
      );
      await tester.tap(cell('off'));
      await tester.pumpAndSettle();
      expect(cell('on'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        (fixture.saving.saves.single.permissions['dev'] as Map)['tasks_edit'],
        isTrue,
      );
      handle.dispose();
    });

    testWidgets('switching a cell draws that cell only', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, PeopleFixture(), size: TestSizes.desktop);
      Finder cell(String of) =>
          find.bySemanticsLabel(RegExp('Developer.*: $of, off'));
      // The first change also brings the bar in.
      await tester.tap(cell('Edit tasks'));
      await tester.pumpAndSettle();
      final counter = await countRebuilds(tester, () async {
        await tester.tap(cell('Delete tasks'));
        await tester.pump();
      });
      expect(counter.of(TTCheckbox), 1);
      expect(counter.of(RolesMatrix), 0);
      expect(counter.of(RolesScreen), 0);
      expect(counter.of(ReportingLines), 0);
      handle.dispose();
    });

    for (final locale in [kEnglish, kArabic]) {
      testWidgets('arrow keys and Space work the table in $locale', (
        tester,
      ) async {
        final roles = {
          'admin': 'Admin',
          for (var i = 0; i < 9; i++) 'r$i': 'Role $i',
        };
        await open(
          tester,
          PeopleFixture(roles: roles, scheme: const {}),
          size: const Size(900, 900),
          locale: locale,
        );
        final boxes = find.byWidgetPredicate(
          (w) => w is TTCheckbox && w.onChanged != null,
        );
        Rect focused() {
          final context = FocusManager.instance.primaryFocus!.context!;
          return tester.getRect(
            find.byElementPredicate((e) => e == context).first,
          );
        }

        Focus.of(
          tester.element(
            find.descendant(of: boxes.first, matching: find.byType(Row)).first,
          ),
        ).requestFocus();
        await tester.pumpAndSettle();
        final first = focused();
        final (forward, back) = locale == kArabic
            ? (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight)
            : (LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(focused().top, greaterThan(first.top));
        expect(focused().left, first.left);

        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pumpAndSettle();
        expect(
          tester.widgetList<TTCheckbox>(boxes).where((box) => box.value).length,
          1,
        );

        final labels = tester.getRect(
          find.text(locale == kArabic ? 'الأذونات' : 'Permissions'),
        );
        for (final key in [
          for (var i = 0; i < 8; i++) forward,
          for (var i = 0; i < 8; i++) back,
        ]) {
          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();
          final cell = focused();
          expect(cell.left, greaterThanOrEqualTo(0));
          expect(cell.right, lessThanOrEqualTo(900));
          // Not under the permission names, which are 260 wide.
          if (locale == kArabic) {
            expect(cell.right, lessThanOrEqualTo(labels.right - 260));
          } else {
            expect(cell.left, greaterThanOrEqualTo(labels.left + 260));
          }
        }
      });
    }

    testWidgets('locked cells give their reason', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, PeopleFixture(), size: TestSizes.desktop);
      final cell = find.bySemanticsLabel(RegExp('Admin.*: Create tasks, on'));
      expect(
        tester.getSemantics(cell),
        isSemantics(isEnabled: false, isChecked: true),
      );
      expect(
        tester.getSemantics(cell).label,
        endsWith(
          'on, locked. This is your own role. Someone else has to change its '
          'permissions.',
        ),
      );
      await tester.tap(cell);
      await tester.pump(AppMotion.slow);
      expect(find.textContaining('This is your own role'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('shows marks instead of boxes to someone who may only look', (
      tester,
    ) async {
      await open(tester, PeopleFixture(me: 'ahmad'), size: TestSizes.desktop);
      expect(find.byType(TTCheckbox), findsNothing);
      expect(find.byIcon(AppIcons.lock), findsNothing);
      expect(
        find.bySemanticsLabel(RegExp('Lead.*: Create tasks, on')),
        findsOneWidget,
      );
    });

    testWidgets('edits the name and manager above the table', (tester) async {
      await open(tester, PeopleFixture(), size: TestSizes.desktop);
      await tester.tap(find.text('Developer').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Engineer');
      await tester.tap(find.byIcon(AppIcons.close));
      await tester.pumpAndSettle();
      expect(find.text('Engineer'), findsNWidgets(2));
    });

    for (final locale in [kEnglish, kArabic]) {
      testWidgets('scrolls sideways under pinned names in $locale', (
        tester,
      ) async {
        await open(
          tester,
          PeopleFixture(
            roles: {
              'admin': 'Admin',
              for (var i = 0; i < 11; i++) 'r$i': 'Role $i',
            },
            scheme: const {},
          ),
          size: TestSizes.tablet,
          locale: locale,
        );
        final label = find.text(
          locale == kArabic ? 'إنشاء المهام' : 'Create tasks',
        );
        final header = find.text('Role 3').last;
        final labelAt = tester.getTopLeft(label);
        final headerAt = tester.getTopLeft(header);
        final sign = locale == kArabic ? 1.0 : -1.0;
        await tester.drag(find.byType(TTCheckbox).at(2), Offset(sign * 250, 0));
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(label), labelAt);
        final moved = tester.getTopLeft(header).dx - headerAt.dx;
        expect(moved * sign, greaterThan(100));
        // The names move with the table they belong to.
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(header).dy, lessThan(200));
        expectNoLayoutErrors(tester);
      });
    }
  });

  testWidgets('shows a skeleton while loading', (tester) async {
    final fixture = PeopleFixture()..permissionsPending = true;
    await tester.pumpApp(
      screen,
      scaffold: false,
      settle: false,
      overrides: fixture.overrides,
    );
    await tester.pump();
    expect(find.byType(TTSkeletonList), findsOneWidget);
    expect(find.byIcon(AppIcons.add), findsNothing);
  });

  testWidgets('a failure can be retried', (tester) async {
    final fixture = PeopleFixture()..membersError = StateError('offline');
    await tester.pumpApp(
      screen,
      scaffold: false,
      settle: false,
      overrides: fixture.overrides,
    );
    await tester.pump();
    await tester.pump(AppMotion.fast);
    expect(find.text('Try again'), findsOneWidget);
    fixture.membersError = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Developer'), findsWidgets);
  });

  testWidgets('offers the first role when there are none', (tester) async {
    await open(tester, PeopleFixture(roles: const {}, scheme: const {}));
    expect(find.text('No roles yet'), findsOneWidget);
    expect(find.text('Add role'), findsOneWidget);
  });

  group('appearance', () {
    for (final look in kThemeMatrix) {
      final arabic = look.locale == kArabic;
      testWidgets('list and page, ${look.name}', (tester) async {
        await open(
          tester,
          PeopleFixture(arabic: arabic, me: 'omar'),
          // Tall enough for the whole page: a row cut off by scrolling would
          // be measured as too small a target.
          size: const Size(412, 2400),
          locale: look.locale,
          brightness: look.brightness,
        );
        await expectMeetsA11yGuidelines(tester);
        await openRole(tester, arabic ? 'مطور' : 'Developer');
        await tapAndSettle(tester, permission('tasks_edit'));
        await expectMeetsA11yGuidelines(tester);
        expectNoLayoutErrors(tester);
      });

      testWidgets('table, ${look.name}', (tester) async {
        await open(
          tester,
          PeopleFixture(arabic: arabic),
          size: TestSizes.desktop,
          locale: look.locale,
          brightness: look.brightness,
        );
        await tester.tap(find.byType(TTCheckbox).at(1));
        await tester.pumpAndSettle();
        await expectMeetsA11yGuidelines(tester);
        expectNoLayoutErrors(tester);
      });
    }

    testWidgets('Arabic at 200% on a small phone', (tester) async {
      await open(
        tester,
        PeopleFixture(arabic: true),
        size: TestSizes.smallPhone,
        locale: kArabic,
        textScale: 2,
      );
      expectNoLayoutErrors(tester);
      await tester.scrollUntilVisible(
        find.text('مصمم').last,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await openRole(tester, 'مصمم');
      await tapAndSettle(tester, permission('people_delete'));
      expect(find.text('تغييرات غير محفوظة'), findsOneWidget);
      await tapAndSettle(tester, find.text('حذف الدور'));
      expectNoLayoutErrors(tester);
    });

    testWidgets('table in Arabic at 200%', (tester) async {
      await open(
        tester,
        PeopleFixture(arabic: true),
        size: TestSizes.tablet,
        locale: kArabic,
        textScale: 2,
      );
      expectNoLayoutErrors(tester);
    });
  });
}
