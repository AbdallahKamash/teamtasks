import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/workspace_plate.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/color_picker/workspace_palette.dart';
import 'package:teamtasks/ui/features/workspace/views/workspace_form_screen.dart';

import '../../../../helpers/haptics.dart';
import '../../../../helpers/pump_app.dart';
import '../home/workspace_fixture.dart';

const _create = WorkspaceFormScreen();
const _edit = WorkspaceFormScreen(workspaceId: 'w1');

Finder get _name => find.byType(TextField).first;
Finder get _description => find.byType(TextField).last;

String _textOf(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).controller!.text;

bool _hasFocus(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field).focusNode!.hasFocus;

WorkspacePlate _plate(WidgetTester tester) =>
    tester.widget(find.byType(WorkspacePlate));

Future<void> _back(WidgetTester tester, WorkspaceHarness h) async {
  await tester.binding.handlePopRoute();
  await h.settle(tester);
}

Future<void> _submit(
  WidgetTester tester,
  WorkspaceHarness h,
  String label,
) async {
  await tester.tap(find.widgetWithText(TTButton, label));
  await h.settle(tester);
}

void main() {
  group('create', () {
    testWidgets('saves, selects the workspace and opens Today', (tester) async {
      final h = WorkspaceHarness();
      await h.pump(tester, _create, pushed: true);
      await tester.enterText(_name, '  Bookshop ');
      await tester.enterText(_description, 'Orders and stock');
      await tester.tap(find.bySemanticsLabel('Green'));
      await h.settle(tester);
      final haptics = recordHaptics(tester);
      await _submit(tester, h, 'Create');
      // The tap, then the workspace being made: no third for the message.
      expect(haptics, ['selectionClick', 'mediumImpact']);
      final created = h.workspaceRepository.created.single;
      expect(created.name, 'Bookshop');
      expect(created.description, 'Orders and stock');
      expect(created.color, '#2e7f45');
      expect(h.selectedId, 'new');
      expect(h.location, AppRoutes.today);
      expect(find.text('Workspace created'), findsOneWidget);
    });

    testWidgets('asks for a name and goes to it', (tester) async {
      final h = WorkspaceHarness();
      await h.pump(tester, _create);
      await tester.tap(_description);
      await h.settle(tester);
      // On leaving the field.
      expect(find.text('Enter a name'), findsOneWidget);
      await _submit(tester, h, 'Create');
      expect(h.workspaceRepository.created, isEmpty);
      expect(_hasFocus(tester, _name), isTrue);
      await tester.enterText(_name, 'B');
      await h.settle(tester);
      expect(find.text('Enter a name'), findsNothing);
    });

    testWidgets('goes to a description the rules would refuse', (tester) async {
      final h = WorkspaceHarness();
      await h.pump(tester, _create);
      await tester.enterText(_name, 'Bookshop');
      // One character to read, seven to the rules.
      await tester.enterText(_description, '👨‍👩‍👧‍👦' * 40);
      await _submit(tester, h, 'Create');
      expect(h.workspaceRepository.created, isEmpty);
      expect(find.text('Use 250 characters or fewer'), findsOneWidget);
      expect(_hasFocus(tester, _description), isTrue);
    });

    testWidgets('the plate follows the name and the colour', (tester) async {
      final h = WorkspaceHarness();
      await h.pump(tester, _create);
      await tester.enterText(_name, 'Bookshop');
      await tester.tap(find.bySemanticsLabel('Teal'));
      await h.settle(tester);
      expect(_plate(tester).name, 'Bookshop');
      expect(_plate(tester).color, WorkspaceColor.teal.color);
    });

    testWidgets('typing goes on after a failure, in large text', (
      tester,
    ) async {
      final h = WorkspaceHarness();
      h.workspaceRepository.error = const NeedsConnectionException('x');
      await h.pump(tester, _create, size: TestSizes.smallPhone, textScale: 2);
      await tester.enterText(_name, 'Bookshop');
      await _submit(tester, h, 'Create');
      expect(find.byType(TTBanner), findsOneWidget);

      await tester.showKeyboard(_name);
      final before = tester.state(find.byType(EditableText).first);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.resetViewInsets);
      await h.settle(tester);
      expect(tester.state(find.byType(EditableText).first), same(before));
      expect(tester.testTextInput.hasAnyClients, isTrue);
    });

    testWidgets('says when it needs a connection, and keeps the text', (
      tester,
    ) async {
      final h = WorkspaceHarness();
      h.workspaceRepository.error = const NeedsConnectionException('x');
      await h.pump(tester, _create);
      await tester.enterText(_name, 'Bookshop');
      await _submit(tester, h, 'Create');
      expect(
        find.textContaining('This needs an internet connection.'),
        findsOneWidget,
      );
      expect(_textOf(tester, _name), 'Bookshop');
    });
  });

  testWidgets('each swatch has its own name and tells whether it is chosen', (
    tester,
  ) async {
    final h = WorkspaceHarness();
    await h.pump(tester, _create);
    final labels = [
      'Blue',
      'Indigo',
      'Purple',
      'Rose',
      'Brown',
      'Amber',
      'Olive',
      'Green',
      'Teal',
      'Slate',
    ];
    for (final label in labels) {
      final swatch = find.bySemanticsLabel(label);
      expect(swatch, findsOneWidget);
      expect(tester.getSize(swatch), const Size(48, 48));
      expect(
        tester.getSemantics(swatch),
        isSemantics(
          label: label,
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: label == 'Blue',
          hasTapAction: true,
        ),
      );
    }
  });

  group('edit', () {
    testWidgets('starts from the workspace and saves only what changed', (
      tester,
    ) async {
      final h = WorkspaceHarness(
        workspaces: [
          fakeWorkspace(
            'w1',
            'Studio',
            color: '#123456',
            description: 'Old',
            logoUrl: 'not a link',
          ),
        ],
      );
      await h.pump(tester, _edit, pushed: true);
      expect(_textOf(tester, _name), 'Studio');
      expect(_textOf(tester, _description), 'Old');
      expect(
        tester.getSemantics(find.bySemanticsLabel('Current color')),
        isSemantics(isChecked: true, hasCheckedState: true),
      );
      await tester.enterText(_name, 'Studio North');
      // Meanwhile somebody else rewrites the description.
      h.list.add([
        h.list.value.single.copyWith(description: 'New', name: 'Atelier'),
      ]);
      await h.settle(tester);
      expect(_textOf(tester, _name), 'Studio North');
      await _submit(tester, h, 'Save');
      final saved = h.workspaceRepository.updated.single;
      expect(saved.name, 'Studio North');
      expect(saved.description, 'New');
      expect(saved.color, '#123456');
      expect(saved.logoUrl, 'not a link');
      expect(find.text('below'), findsOneWidget);
      expect(find.text('Workspace updated'), findsOneWidget);
    });

    testWidgets('can clear the description', (tester) async {
      final h = WorkspaceHarness(
        workspaces: [fakeWorkspace('w1', 'Studio', description: 'Old')],
      );
      await h.pump(tester, _edit, pushed: true);
      await tester.enterText(_description, '');
      await _submit(tester, h, 'Save');
      expect(h.workspaceRepository.updated.single.description ?? '', isEmpty);
    });

    testWidgets('an untouched form follows a live update', (tester) async {
      final h = WorkspaceHarness();
      await h.pump(tester, _edit, pushed: true);
      h.list.add([kStudio.copyWith(name: 'Atelier')]);
      await h.settle(tester);
      expect(_textOf(tester, _name), 'Atelier');
      await _back(tester, h);
      expect(find.text('below'), findsOneWidget);
    });

    testWidgets('goes to the workspace page when nothing is below it', (
      tester,
    ) async {
      final h = WorkspaceHarness(workspaces: [fakeWorkspace('w1', 'Studio')]);
      await h.pump(tester, _edit);
      await tester.enterText(_name, 'Atelier');
      await _submit(tester, h, 'Save');
      expect(h.workspaceRepository.updated, hasLength(1));
      expect(h.location, AppRoutes.workspace);
    });

    testWidgets('explains a missing workspace', (tester) async {
      final h = WorkspaceHarness(workspaces: [kOffice]);
      await h.pump(tester, _edit);
      expect(find.text('This workspace no longer exists'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      await _submit(tester, h, 'Go to my workspace');
      expect(h.location, AppRoutes.workspace);
    });

    testWidgets('explains a missing permission', (tester) async {
      final h = WorkspaceHarness(permissions: kPlain);
      await h.pump(tester, _edit);
      expect(find.text('You cannot edit this workspace'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('shows that it is loading, then offers to try again', (
      tester,
    ) async {
      final h = WorkspaceHarness(membersSource: () => const Stream.empty());
      await h.pump(tester, _edit);
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      await tester.pump(const Duration(minutes: 1));
      expect(find.text('Try again'), findsOneWidget);
    });
  });

  group('going back', () {
    testWidgets('does not ask when nothing changed', (tester) async {
      final h = WorkspaceHarness();
      await h.pump(tester, _create, pushed: true);
      await tester.enterText(_name, 'B');
      await tester.enterText(_name, '');
      await h.settle(tester);
      await _back(tester, h);
      expect(find.text('below'), findsOneWidget);
    });

    testWidgets('asks from the arrow in the bar, too', (tester) async {
      final h = WorkspaceHarness();
      await h.pump(tester, _create, pushed: true);
      await tester.enterText(_name, 'Bookshop');
      await h.settle(tester);
      await tester.tap(find.byIcon(AppIcons.back));
      await h.settle(tester);
      expect(find.text('Discard changes?'), findsOneWidget);
    });

    testWidgets('asks before it discards', (tester) async {
      final h = WorkspaceHarness();
      await h.pump(tester, _create, pushed: true);
      await tester.enterText(_name, 'Bookshop');
      await h.settle(tester);
      await _back(tester, h);
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await h.settle(tester);
      expect(_textOf(tester, _name), 'Bookshop');
      await _back(tester, h);
      await tester.tap(find.text('Discard'));
      await h.settle(tester);
      expect(find.text('below'), findsOneWidget);
    });
  });

  for (final combo in kThemeMatrix) {
    testWidgets('lays out in ${combo.name}', (tester) async {
      for (final size in [TestSizes.phone, TestSizes.desktop]) {
        for (final screen in [_create, _edit]) {
          final h = WorkspaceHarness();
          await h.pump(
            tester,
            screen,
            size: size,
            locale: combo.locale,
            brightness: combo.brightness,
          );
          expectNoLayoutErrors(tester);
          await tester.pumpWidget(const SizedBox());
        }
      }
    });
  }

  testWidgets('survives Arabic at 200% on a small phone', (tester) async {
    final h = WorkspaceHarness();
    await h.pump(
      tester,
      _create,
      size: TestSizes.smallPhone,
      locale: kArabic,
      textScale: 2,
    );
    await _submit(tester, h, 'إنشاء');
    expect(find.text('أدخل اسمًا'), findsOneWidget);
    // With the keyboard open.
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await h.settle(tester);
    expectNoLayoutErrors(tester);
  });

  testWidgets('meets the accessibility guidelines', (tester) async {
    final h = WorkspaceHarness();
    await h.pump(tester, _create);
    await expectMeetsA11yGuidelines(tester);
  });
}
