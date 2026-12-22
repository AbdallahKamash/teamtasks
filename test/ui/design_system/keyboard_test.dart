import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_checkbox.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_chip.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_date_field.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_menu.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_radio.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_segmented.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_select.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_sheet.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_switch.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_tabs.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../helpers/pump_app.dart';

/// Each control on its own, calling back when it is activated.
final _controls = <String, Widget Function(VoidCallback done)>{
  'TTButton': (done) => TTButton(label: 'A', onPressed: done),
  'TTIconButton': (done) =>
      TTIconButton(icon: AppIcons.add, label: 'A', onPressed: done),
  'TTChip': (done) =>
      TTChip(label: 'A', selected: false, onSelected: (_) => done()),
  'TTCheckbox': (done) =>
      TTCheckbox(value: false, label: 'A', onChanged: (_) => done()),
  'TTSwitch': (done) =>
      TTSwitch(value: false, label: 'A', onChanged: (_) => done()),
  'TTRadio': (done) =>
      TTRadio(value: 1, groupValue: 2, label: 'A', onChanged: (_) => done()),
  'TTSegmented': (done) => TTSegmented(
    segments: const [
      TTSegment(value: 1, label: 'A'),
      TTSegment(value: 2, label: 'B'),
    ],
    selected: 2,
    onChanged: (_) => done(),
  ),
  'TTTabs': (done) =>
      TTTabs(labels: const ['A'], index: 0, onChanged: (_) => done()),
  'TTListRow': (done) => TTListRow(title: const Text('A'), onTap: done),
  'TTOptionRow': (done) => TTOptionRow(label: 'A', onTap: done),
  'TTSectionHeader': (done) =>
      TTSectionHeader(title: 'A', expanded: true, onToggle: done),
  'TTFieldTrigger': (done) => TTFieldTrigger(
    label: 'Field',
    valueText: 'A',
    trailingIcon: AppIcons.add,
    onTap: done,
  ),
};

/// Everything that opens over a page.
final _overlays = <String, void Function(BuildContext)>{
  'showTTSheet': (context) => showTTSheet<void>(
    context,
    title: 'Sheet',
    builder: (_) => TTButton(label: 'Inside', onPressed: () {}),
  ),
  'showTTConfirm': (context) => showTTConfirm(
    context,
    title: 'Sure?',
    message: 'Really.',
    confirmLabel: 'Yes',
  ),
  'showTTMenu': (context) => showTTMenu<int>(
    context,
    items: const [
      TTMenuItem(value: 1, label: 'One'),
      TTMenuItem(value: 2, label: 'Two'),
    ],
  ),
  'showTTPicker': (context) => showTTPicker<int>(
    context: context,
    title: 'Pick',
    builder: (context, title) => TTPickerBody(
      title: title,
      itemCount: 2,
      itemBuilder: (context, i) => TTOptionRow(label: '$i', onTap: () {}),
    ),
  ),
  'showTTDateChoices': (context) => showTTDateChoices(context, title: 'Due'),
};

Finder _rings() => find.byWidgetPredicate(
  (w) => w is CustomPaint && w.foregroundPainter is TTFocusRingPainter,
);

String _focusedText(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(
        of: find.byElementPredicate(
          (e) => e == FocusManager.instance.primaryFocus!.context,
        ),
        matching: find.byType(Text),
      ),
    )
    .map((text) => text.data)
    .join(' ');

void main() {
  setUp(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional,
  );
  tearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );

  for (final MapEntry(key: name, value: build) in _controls.entries) {
    testWidgets('$name: one stop, a ring, Enter and Space, a hand', (
      tester,
    ) async {
      var done = 0;
      final control = build(() => done++);
      await tester.pumpApp(
        Align(alignment: AlignmentDirectional.topStart, child: control),
      );
      expect(_rings(), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_rings(), findsOne);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(done, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(done, 2);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      final text = find.descendant(
        of: find.byWidget(control),
        matching: find.text('A'),
      );
      await mouse.moveTo(
        tester.getCenter(
          text.evaluate().isEmpty ? find.byWidget(control) : text.first,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.click,
      );
    });
  }

  for (final locale in [kEnglish, kArabic]) {
    final forward = locale == kArabic
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    final back = locale == kArabic
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;

    for (final (name, widget) in [
      (
        'TTSegmented',
        TTSegmented(
          segments: const [
            TTSegment(value: 1, label: 'One'),
            TTSegment(value: 2, label: 'Two'),
          ],
          selected: 1,
          onChanged: (_) {},
        ),
      ),
      (
        'TTTabs',
        TTTabs(labels: const ['One', 'Two'], index: 0, onChanged: (_) {}),
      ),
    ]) {
      testWidgets('$name: arrows follow the eye: ${locale.languageCode}', (
        tester,
      ) async {
        await tester.pumpApp(widget, locale: locale);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_focusedText(tester), startsWith('One'));
        await tester.sendKeyEvent(forward);
        await tester.pump();
        expect(_focusedText(tester), startsWith('Two'));
        await tester.sendKeyEvent(back);
        await tester.pump();
        expect(_focusedText(tester), startsWith('One'));
      });
    }
  }

  testWidgets('TTRadio: arrows go up and down the group', (tester) async {
    await tester.pumpApp(
      Column(
        children: [
          for (final (i, label) in ['One', 'Two'].indexed)
            TTRadio(value: i, groupValue: 0, label: label, onChanged: (_) {}),
        ],
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(_focusedText(tester), 'Two');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(_focusedText(tester), 'One');
  });

  for (final MapEntry(key: name, value: open) in _overlays.entries) {
    for (final size in [TestSizes.phone, TestSizes.desktop]) {
      testWidgets('$name at ${size.width} dp: arrows, ring, Escape, return', (
        tester,
      ) async {
        await tester.pumpApp(
          Align(
            alignment: AlignmentDirectional.topStart,
            child: Builder(
              builder: (context) =>
                  TTButton(label: 'Open', onPressed: () => open(context)),
            ),
          ),
          size: size,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final opener = FocusManager.instance.primaryFocus;
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();

        // The answers of a wide dialog stand side by side.
        final next = name == 'showTTConfirm'
            ? LogicalKeyboardKey.tab
            : LogicalKeyboardKey.arrowDown;
        final seen = <FocusNode?>{};
        for (var i = 0; i < 2; i++) {
          await tester.sendKeyEvent(next);
          await tester.pumpAndSettle();
          expect(_rings(), findsOne);
          seen.add(FocusManager.instance.primaryFocus);
        }
        expect(seen, hasLength(2));
        expect(seen, isNot(contains(opener)));

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(
          ModalRoute.of(tester.element(find.text('Open')))!.isCurrent,
          isTrue,
        );
        expect(FocusManager.instance.primaryFocus, opener);
        expect(_rings(), findsOne);
      });
    }
  }

  for (final brightness in Brightness.values) {
    test('the ring stands out from every ground: ${brightness.name}', () {
      final colors = AppColors.of(brightness);
      for (final ground in [
        colors.canvas,
        colors.surface,
        colors.surfaceSunken,
      ]) {
        final a = colors.focus.computeLuminance() + 0.05;
        final b = ground.computeLuminance() + 0.05;
        expect(a > b ? a / b : b / a, greaterThanOrEqualTo(3));
      }
    });
  }
}
