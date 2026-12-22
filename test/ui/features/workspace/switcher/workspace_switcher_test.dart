import 'dart:ui' show Tristate;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/switcher/workspace_switcher.dart';

import '../../../../helpers/pump_app.dart';
import '../home/workspace_fixture.dart';

const _compact = Scaffold(
  body: Column(children: [WorkspaceSwitcherButton(compact: true)]),
);
const _sidebar = Scaffold(
  body: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(width: 260, child: WorkspaceSwitcherButton(margin: 16)),
    ],
  ),
);

List<WorkspaceModel> _many(int count) => [
  for (var i = 1; i <= count; i++) fakeWorkspace('w$i', 'Workspace $i'),
];

Future<void> _open(WidgetTester tester, WorkspaceHarness h) async {
  await tester.tap(find.byType(WorkspaceSwitcherButton).hitTestable());
  await h.settle(tester);
}

/// Taps the button itself: compact, it is narrower than its row.
Future<void> _openCompact(
  WidgetTester tester,
  WorkspaceHarness h,
  String name,
) async {
  await tester.tap(find.text(name));
  await h.settle(tester);
}

Finder _row(String name) =>
    find.ancestor(of: find.text(name), matching: find.byType(TTListRow));

void main() {
  testWidgets('both forms name the workspace and what a tap does', (
    tester,
  ) async {
    for (final screen in [_compact, _sidebar]) {
      await WorkspaceHarness().pump(tester, screen);
      expect(
        find.bySemanticsLabel('Workspace: Studio North. Switch workspace'),
        findsOneWidget,
      );
      await expectMeetsA11yGuidelines(tester);
      await tester.pumpWidget(const SizedBox());
    }
  });

  for (final (name, screen, size) in [
    ('sheet', _compact, TestSizes.phone),
    ('popover', _sidebar, TestSizes.desktop),
  ]) {
    group(name, () {
      testWidgets('lists the workspaces and marks the selected one', (
        tester,
      ) async {
        final h = WorkspaceHarness();
        await h.pump(tester, screen, size: size);
        await _openCompact(tester, h, 'Studio North');
        expect(find.text('Workspaces'), findsOneWidget);
        expect(find.text('Admin'), findsNWidgets(2));
        final selected = tester.getSemantics(
          find.bySemanticsLabel('Studio North, Admin'),
        );
        expect(selected.flagsCollection.isSelected, Tristate.isTrue);
        final other = tester.getSemantics(
          find.bySemanticsLabel('Head office, Admin'),
        );
        expect(other.flagsCollection.isSelected, isNot(Tristate.isTrue));
        expect(tester.widget<TTListRow>(_row('Head office')).trailing, isNull);
        await expectMeetsA11yGuidelines(tester);
      });

      testWidgets('switches, closes and says so', (tester) async {
        final h = WorkspaceHarness();
        await h.pump(tester, screen, size: size);
        await _openCompact(tester, h, 'Studio North');
        await tester.tap(find.text('Head office'));
        await h.settle(tester);
        expect(h.selectedId, 'w2');
        expect(find.text('Workspaces'), findsNothing);
        expect(tester.takeAnnouncements().map((a) => a.message), [
          'Switched to Head office',
        ]);
      });

      testWidgets('the last row creates a workspace', (tester) async {
        final h = WorkspaceHarness();
        await h.pump(tester, screen, size: size);
        await _openCompact(tester, h, 'Studio North');
        await tester.tap(find.text('Create a workspace'));
        await h.settle(tester);
        expect(h.location, AppRoutes.workspaceNew);
      });
    });
  }

  testWidgets('Escape closes the popover', (tester) async {
    final h = WorkspaceHarness();
    await h.pump(tester, _sidebar, size: TestSizes.desktop);
    await _open(tester, h);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await h.settle(tester);
    expect(find.text('Workspaces'), findsNothing);
  });

  testWidgets('the popover starts at the start edge in both directions', (
    tester,
  ) async {
    for (final locale in [kEnglish, kArabic]) {
      final h = WorkspaceHarness();
      await h.pump(tester, _sidebar, size: TestSizes.desktop, locale: locale);
      await _open(tester, h);
      final row = tester.getRect(_row('Head office'));
      expect(row.left, locale == kEnglish ? 16 : 1280 - 16 - 360);
      expect(row.width, 360);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('shows five roles without listening to any members', (
    tester,
  ) async {
    final h = WorkspaceHarness(workspaces: _many(5));
    await h.pump(tester, _compact);
    await _openCompact(tester, h, 'Workspace 1');
    expect(find.text('Admin'), findsNWidgets(5));
    expect(h.membersOpened, isEmpty);
  });

  group('search', () {
    testWidgets('is not offered for seven', (tester) async {
      final h = WorkspaceHarness(workspaces: _many(7));
      await h.pump(tester, _compact);
      await _openCompact(tester, h, 'Workspace 1');
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('narrows eight', (tester) async {
      final h = WorkspaceHarness(workspaces: _many(8));
      await h.pump(tester, _compact);
      await _openCompact(tester, h, 'Workspace 1');
      await tester.enterText(find.byType(TextField), 'workspace 8');
      await h.settle(tester);
      expect(_row('Workspace 8'), findsOneWidget);
      expect(_row('Workspace 2'), findsNothing);
      await tester.enterText(find.byType(TextField), 'nothing');
      await h.settle(tester);
      expect(find.text('No matching workspaces'), findsOneWidget);
      expect(find.text('Create a workspace'), findsOneWidget);
    });
  });

  group('without a list', () {
    const opener = Scaffold(body: _Opener());

    testWidgets('shows that it is loading', (tester) async {
      final h = WorkspaceHarness(source: () => const Stream.empty());
      await h.pump(tester, opener);
      await tester.tap(find.text('open'));
      await h.settle(tester);
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    });

    testWidgets('offers to try again after a failure', (tester) async {
      var loads = 0;
      final h = WorkspaceHarness(
        source: () => loads++ == 0
            ? Stream.error(StateError('offline'))
            : Stream.value([kStudio]),
      );
      await h.pump(tester, opener);
      await tester.tap(find.text('open'));
      await h.settle(tester);
      await tester.tap(find.text('Try again'));
      await h.settle(tester);
      expect(_row('Studio North'), findsOneWidget);
    });
  });

  for (final combo in kThemeMatrix) {
    testWidgets('lays out in ${combo.name}', (tester) async {
      for (final (screen, size) in [
        (_compact, TestSizes.phone),
        (_sidebar, TestSizes.desktop),
      ]) {
        final h = WorkspaceHarness(workspaces: _many(12));
        await h.pump(
          tester,
          screen,
          size: size,
          locale: combo.locale,
          brightness: combo.brightness,
        );
        await _openCompact(tester, h, 'Workspace 1');
        expectNoLayoutErrors(tester);
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  testWidgets('survives Arabic at 200% on a small phone', (tester) async {
    final h = WorkspaceHarness(workspaces: _many(12));
    await h.pump(
      tester,
      _compact,
      size: TestSizes.smallPhone,
      locale: kArabic,
      textScale: 2,
    );
    await _openCompact(tester, h, 'Workspace 1');
    // With the keyboard open.
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await h.settle(tester);
    expectNoLayoutErrors(tester);
  });
}

/// Something to open the switcher from while there is no workspace.
class _Opener extends StatelessWidget {
  const _Opener();

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => showWorkspaceSwitcher(context),
    child: const Text('open'),
  );
}
