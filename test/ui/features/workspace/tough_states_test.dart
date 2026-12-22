import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_menu.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_switch.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/views/members_screen.dart';
import 'package:teamtasks/ui/features/workspace/views/roles_screen.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/members/people_text.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/roles/roles_matrix.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/switcher/workspace_list.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/switcher/workspace_switcher.dart';
import 'package:teamtasks/ui/features/workspace/views/workspace_form_screen.dart';
import 'package:teamtasks/ui/features/workspace/views/workspace_home_screen.dart';

import '../../../helpers/pump_app.dart';
import 'home/workspace_fixture.dart';
import 'members/people_fixture.dart';
import 'tough_looks.dart';

void main() {
  for (final look in kToughLooks) {
    group(look.name, () {
      final arabic = look.locale == kArabic;

      Future<void> people(
        WidgetTester tester,
        Widget screen, {
        PeopleFixture? fixture,
      }) => tester.pumpApp(
        screen,
        scaffold: false,
        size: look.size,
        locale: look.locale,
        textScale: look.scale,
        overrides:
            (fixture ??
                    PeopleFixture(
                      arabic: arabic,
                      invitations: [
                        invitation('a.very.long.address@example.com'),
                      ],
                    ))
                .overrides,
      );

      testWidgets('members, a row menu', (tester) async {
        await people(tester, const MembersScreen(workspaceId: 'w1'));
        expectNoLayoutErrors(tester);
        final menu = find.byWidgetPredicate((w) => w is TTMenuButton).first;
        await tester.ensureVisible(menu);
        await tester.pumpAndSettle();
        await tester.tap(menu);
        await tester.pumpAndSettle();
        await tester.expectReachable(
          find.text(arabic ? 'إزالة من مساحة العمل' : 'Remove from workspace'),
          look,
        );
      });

      testWidgets('inviting, with mistakes', (tester) async {
        await people(tester, const MembersScreen(workspaceId: 'w1'));
        await tester.tap(find.byIcon(AppIcons.invite).first);
        await tester.pumpAndSettle();
        tester.openKeyboard(look.keyboard);
        await tester.pumpAndSettle();
        final send = find.widgetWithText(
          TTButton,
          arabic ? 'إرسال الدعوة' : 'Send invitation',
        );
        await tester.ensureVisible(send);
        await tester.pumpAndSettle();
        await tester.tap(send);
        await tester.pumpAndSettle();
        await tester.expectReachable(send, look);
        await tester.expectReachable(
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(TextField),
          ),
          look,
        );
      });

      testWidgets('roles, one of them, unsaved', (tester) async {
        await people(tester, const RolesScreen(workspaceId: 'w1'));
        expectNoLayoutErrors(tester);
        final wide = look.size.width >= 840;
        expect(find.byType(RolesMatrix), wide ? findsOneWidget : findsNothing);
        if (wide) return;
        final role = find.text(arabic ? 'مطور' : 'Developer').last;
        await tester.ensureVisible(role);
        await tester.pumpAndSettle();
        await tester.tap(role);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byType(TTSwitch).at(2));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(TTSwitch).at(2));
        await tester.pumpAndSettle();
        final save = find.text(arabic ? 'حفظ' : 'Save');
        expect(save.hitTestable(), findsOneWidget);
        await tester.expectReachable(find.byType(TTSwitch).last, look);

        tester.openKeyboard(look.keyboard);
        await tester.pumpAndSettle();
        await tester.expectReachable(find.byType(TextField), look);
      });

      testWidgets('the workspace home', (tester) async {
        final h = WorkspaceHarness();
        await h.pump(
          tester,
          const Scaffold(body: WorkspaceHomeScreen()),
          size: look.size,
          locale: look.locale,
          textScale: look.scale,
        );
        expectNoLayoutErrors(tester);
        await tester.expectReachable(
          find.text(arabic ? 'حذف مساحة العمل' : 'Delete workspace'),
          look,
        );
      });

      testWidgets('switching between eight', (tester) async {
        final h = WorkspaceHarness(
          workspaces: [
            for (var i = 1; i <= 8; i++)
              fakeWorkspace('w$i', 'A long workspace name, number $i'),
          ],
        );
        await h.pump(
          tester,
          const Scaffold(
            body: Column(children: [WorkspaceSwitcherButton(compact: true)]),
          ),
          size: look.size,
          locale: look.locale,
          textScale: look.scale,
        );
        await tester.tap(find.textContaining('number 1'));
        await h.settle(tester);
        tester.openKeyboard(look.keyboard);
        await h.settle(tester);
        expectNoLayoutErrors(tester);
        expect(find.byType(TextField).hitTestable(), findsOneWidget);
        await tester.dragUntilVisible(
          find.textContaining('number 8'),
          find
              .descendant(
                of: find.byType(WorkspaceList),
                matching: find.byType(Scrollable),
              )
              .last,
          const Offset(0, -60),
        );
        expectNoLayoutErrors(tester);
      });

      testWidgets('a new workspace, with mistakes', (tester) async {
        final h = WorkspaceHarness();
        await h.pump(
          tester,
          const WorkspaceFormScreen(),
          size: look.size,
          locale: look.locale,
          textScale: look.scale,
        );
        tester.openKeyboard(look.keyboard);
        await h.settle(tester);
        final create = find.widgetWithText(
          TTButton,
          arabic ? 'إنشاء' : 'Create',
        );
        await tester.ensureVisible(create);
        await h.settle(tester);
        await tester.tap(create);
        await h.settle(tester);
        await tester.expectReachable(find.byType(TextField).first, look);
        await tester.expectReachable(create, look);
      });

      testWidgets('the members in reach of a finger', (tester) async {
        await people(tester, const MembersScreen(workspaceId: 'w1'));
        await expectMeetsA11yGuidelines(tester);
      });
    });
  }

  testWidgets('a new workspace: Tab goes from the top down', (tester) async {
    await WorkspaceHarness().pump(
      tester,
      const WorkspaceFormScreen(),
      size: const Size(412, 1100),
    );
    await tester.expectTabFollowsReading(stops: 4);
  });

  testWidgets('a Latin name is cut at its end in Arabic, on the page edge', (
    tester,
  ) async {
    await tester.pumpApp(
      const SizedBox(
        width: 120,
        child: NameText('A long workspace name, number 1', maxLines: 1),
      ),
      locale: kArabic,
    );
    final text = tester.widget<Text>(find.byType(Text));
    expect(text.textDirection, TextDirection.ltr);
    expect(text.textAlign, TextAlign.right);
    expect(text.overflow, TextOverflow.ellipsis);
  });

  for (final theme in kThemeMatrix) {
    testWidgets('inviting and an unsaved role in ${theme.name}', (
      tester,
    ) async {
      for (final screen in [
        const MembersScreen(workspaceId: 'w1'),
        const RolesScreen(workspaceId: 'w1'),
      ]) {
        final arabic = theme.locale == kArabic;
        await tester.pumpApp(
          screen,
          scaffold: false,
          size: TestSizes.phone,
          locale: theme.locale,
          brightness: theme.brightness,
          overrides: PeopleFixture(arabic: arabic).overrides,
        );
        if (screen is MembersScreen) {
          await tester.tap(find.byType(TTIconButton).last);
          await tester.pumpAndSettle();
          await tester.tap(find.byType(TTButton).last);
        } else {
          await tester.tap(find.text(arabic ? 'مطور' : 'Developer').last);
          await tester.pumpAndSettle();
          await tester.tap(find.byType(TTSwitch).at(2));
        }
        await tester.pumpAndSettle();
        expectNoLayoutErrors(tester);
        await expectMeetsA11yGuidelines(tester);
        await tester.pumpWidget(const SizedBox());
      }
    });
  }
}
