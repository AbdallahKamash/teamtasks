import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/switcher/workspace_list.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/switcher/workspace_switcher.dart';
import 'package:teamtasks/ui/features/workspace/views/workspace_home_screen.dart';

import '../../../../helpers/pump_app.dart';
import 'workspace_fixture.dart';

const _screen = Scaffold(body: WorkspaceHomeScreen());

Future<void> _tapRow(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label).last);
  await tester.pump();
  await tester.tap(find.text(label).last);
}

void main() {
  testWidgets('an admin sees every row', (tester) async {
    final h = WorkspaceHarness();
    await h.pump(tester, _screen);
    expect(find.text('Admin'), findsOneWidget);
    expect(find.text('06'), findsOneWidget);
    expect(find.text('07'), findsOneWidget);
    expect(find.text('6 members'), findsOneWidget);
    expect(find.text('Members'), findsNWidgets(2));
    expect(find.text('Roles and permissions'), findsOneWidget);
    expect(find.text('Edit workspace'), findsOneWidget);
    expect(find.text('Leave workspace'), findsOneWidget);
    expect(find.text('Delete workspace'), findsOneWidget);
  });

  testWidgets('its header is the only switcher, one tap away', (tester) async {
    final handle = tester.ensureSemantics();
    final h = WorkspaceHarness();
    await h.pump(tester, _screen);
    expect(find.byType(WorkspaceSwitcherButton), findsNothing);
    expect(find.text('Studio North'), findsOneWidget);
    final header = find.bySemanticsLabel(
      'Workspace: Studio North. Switch workspace',
    );
    expect(
      tester.getSemantics(header),
      isSemantics(isButton: true, isHeader: true, hasTapAction: true),
    );

    await tester.tap(header);
    await h.settle(tester);
    expect(find.byType(WorkspaceList), findsOneWidget);
    await tester.tap(find.text('Head office'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    // One name fades into the other.
    final heading = find.byType(WorkspaceSwitcherHeading);
    for (final name in ['Studio North', 'Head office']) {
      expect(
        find.descendant(of: heading, matching: find.text(name)),
        findsOneWidget,
      );
    }
    await h.settle(tester);
    expect(h.selectedId, 'w2');
    expect(find.text('Studio North'), findsNothing);
    handle.dispose();
  });

  testWidgets('leaves switching to the sidebar on a desktop', (tester) async {
    final h = WorkspaceHarness();
    await h.pump(tester, _screen, size: TestSizes.desktop);
    await tester.tap(find.text('Studio North'));
    await h.settle(tester);
    expect(find.byType(WorkspaceList), findsNothing);
  });

  testWidgets('a plain member sees members and leave only', (tester) async {
    final h = WorkspaceHarness(permissions: kPlain);
    await h.pump(tester, _screen);
    expect(find.text('Members'), findsNWidgets(2));
    expect(find.text('Leave workspace'), findsOneWidget);
    expect(find.text('Roles and permissions'), findsNothing);
    expect(find.text('Edit workspace'), findsNothing);
    expect(find.text('Delete workspace'), findsNothing);
  });

  testWidgets('each row opens its page', (tester) async {
    final h = WorkspaceHarness();
    await h.pump(tester, _screen);
    for (final (label, route) in [
      ('Members', AppRoutes.workspaceMembers('w1')),
      ('Roles and permissions', AppRoutes.workspaceRoles('w1')),
      ('Edit workspace', AppRoutes.workspaceEdit('w1')),
    ]) {
      await _tapRow(tester, label);
      await h.settle(tester);
      expect(h.location, route);
      h.router.pop();
      await h.settle(tester);
    }
  });

  testWidgets('says when there are more done tasks than loaded', (
    tester,
  ) async {
    final h = WorkspaceHarness(done: const DoneTasksState(hasMore: true));
    await h.pump(tester, _screen);
    expect(find.text('00+'), findsOneWidget);
    expect(find.bySemanticsLabel('More than 0 tasks done'), findsOneWidget);
  });

  testWidgets('the description expands and collapses', (tester) async {
    final h = WorkspaceHarness();
    await h.pump(tester, _screen);
    final text = find.text(kLongDescription);
    final short = tester.getSize(text).height;
    await tester.tap(find.text('Show more'));
    await h.settle(tester);
    expect(tester.getSize(text).height, greaterThan(short));
    await tester.tap(find.text('Show less'));
    await h.settle(tester);
    expect(tester.getSize(text).height, short);
  });

  testWidgets('keeps the way out when the details do not load', (tester) async {
    var loads = 0;
    final h = WorkspaceHarness(
      membersSource: () {
        loads++;
        return Stream.error(StateError('offline'));
      },
    );
    await h.pump(tester, _screen);
    expect(find.text('Studio North'), findsOneWidget);
    expect(find.text('Leave workspace'), findsOneWidget);
    expect(find.text('Delete workspace'), findsNothing);
    final before = loads;
    await tester.tap(find.text('Try again'));
    await h.settle(tester);
    expect(loads, greaterThan(before));
    expect(
      find.text('Could not refresh. Check your connection and try again.'),
      findsOneWidget,
    );
  });

  group('leaving', () {
    testWidgets('asks, leaves and moves to the next workspace', (tester) async {
      final h = WorkspaceHarness(permissions: kPlain);
      await h.pump(tester, _screen);
      await _tapRow(tester, 'Leave workspace');
      await h.settle(tester);
      expect(find.text('Leave “Studio North”?'), findsOneWidget);
      expect(h.membershipRepository.left, isEmpty);
      await tester.tap(find.text('Leave'));
      await h.settle(tester);
      expect(h.membershipRepository.left, ['w1']);
      expect(h.selectedId, 'w2');
      expect(find.text('You left the workspace'), findsOneWidget);
    });

    testWidgets('does nothing when cancelled', (tester) async {
      final h = WorkspaceHarness(permissions: kPlain);
      await h.pump(tester, _screen);
      await _tapRow(tester, 'Leave workspace');
      await h.settle(tester);
      await tester.tap(find.text('Cancel'));
      await h.settle(tester);
      expect(h.membershipRepository.left, isEmpty);
      expect(h.selectedId, 'w1');
    });

    testWidgets('explains what an admin has to do first', (tester) async {
      final h = WorkspaceHarness();
      h.membershipRepository.error = const LeaveBlockedException(
        'w1',
        isLastAdmin: true,
      );
      await h.pump(tester, _screen);
      await _tapRow(tester, 'Leave workspace');
      await h.settle(tester);
      await tester.tap(find.text('Leave'));
      await h.settle(tester);
      expect(find.text('Could not leave the workspace'), findsOneWidget);
      expect(find.textContaining('You are the only admin.'), findsOneWidget);
      expect(h.selectedId, 'w1');
    });
  });

  group('deleting', () {
    testWidgets('requires the name', (tester) async {
      final h = WorkspaceHarness();
      await h.pump(tester, _screen);
      await _tapRow(tester, 'Delete workspace');
      await h.settle(tester);
      final confirm = find.widgetWithText(TTButton, 'Delete');
      expect(tester.widget<TTButton>(confirm).onPressed, isNull);
      await tester.enterText(find.byType(TextField), 'Studio');
      await tester.pump();
      expect(tester.widget<TTButton>(confirm).onPressed, isNull);
      await tester.enterText(find.byType(TextField), 'Studio North');
      await tester.pump();
      await tester.tap(confirm);
      await h.settle(tester);
      expect(h.workspaceRepository.deleted, ['w1']);
      expect(h.selectedId, 'w2');
      expect(find.text('Workspace deleted'), findsOneWidget);
    });

    testWidgets('says when it needs a connection', (tester) async {
      final h = WorkspaceHarness();
      h.workspaceRepository.error = const NeedsConnectionException('x');
      await h.pump(tester, _screen);
      await _tapRow(tester, 'Delete workspace');
      await h.settle(tester);
      await tester.enterText(find.byType(TextField), 'Studio North');
      await tester.pump();
      await tester.tap(find.widgetWithText(TTButton, 'Delete'));
      await h.settle(tester);
      expect(
        find.text('This needs an internet connection. Connect and try again.'),
        findsOneWidget,
      );
      expect(h.selectedId, 'w1');
    });
  });

  for (final combo in kThemeMatrix) {
    testWidgets('lays out in ${combo.name}', (tester) async {
      for (final size in [TestSizes.phone, TestSizes.desktop]) {
        final h = WorkspaceHarness();
        await h.pump(
          tester,
          _screen,
          size: size,
          locale: combo.locale,
          brightness: combo.brightness,
        );
        expectNoLayoutErrors(tester);
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  testWidgets('survives Arabic at 200% on a small phone', (tester) async {
    final h = WorkspaceHarness();
    await h.pump(
      tester,
      _screen,
      size: TestSizes.smallPhone,
      locale: kArabic,
      textScale: 2,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await h.settle(tester);
    expectNoLayoutErrors(tester);
  });

  testWidgets('meets the accessibility guidelines', (tester) async {
    final h = WorkspaceHarness();
    await h.pump(tester, _screen);
    await expectMeetsA11yGuidelines(tester);
  });
}
