import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_swipe_action.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

const _width = 412.0;

void main() {
  late int runs;
  late List<Object?> haptics;
  setUp(() => runs = 0);

  Widget swipe({bool enabled = true, TTSwipeTone tone = TTSwipeTone.neutral}) =>
      Align(
        alignment: Alignment.topCenter,
        child: TTSwipeAction(
          label: 'Submit',
          icon: AppIcons.send,
          enabled: enabled,
          tone: tone,
          onTriggered: () => runs++,
          child: TTListRow(title: const Text('Row'), onTap: () {}),
        ),
      );

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Locale locale = kEnglish,
    Brightness brightness = Brightness.light,
    double textScale = 1,
    bool reducedMotion = false,
  }) async {
    haptics = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpApp(
      child,
      locale: locale,
      brightness: brightness,
      textScale: textScale,
      reducedMotion: reducedMotion,
      size: TestSizes.phone,
    );
  }

  final row = find.byType(TTListRow);

  /// Drags in small steps, as a finger does, and keeps it down.
  Future<TestGesture> hold(WidgetTester tester, double distance) async {
    final gesture = await tester.startGesture(tester.getCenter(row));
    // Used up by the touch slop.
    await gesture.moveBy(Offset(20 * distance.sign, 0));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(Offset(distance / 10, 0));
      await tester.pump(const Duration(milliseconds: 50));
    }
    return gesture;
  }

  for (final (locale, forward) in [(kEnglish, 1.0), (kArabic, -1.0)]) {
    testWidgets('runs past the threshold in reading direction: $locale', (
      tester,
    ) async {
      await pump(tester, swipe(), locale: locale);

      await tester.drag(row, Offset(-300 * forward, 0));
      await tester.pumpAndSettle();
      expect(runs, 0, reason: 'the wrong way');

      final gesture = await hold(tester, 250 * forward);
      expect(runs, 0, reason: 'not before letting go');
      expect(tester.getTopLeft(row).dx * forward, greaterThan(100));
      final label = tester.getCenter(find.text('Submit')).dx;
      expect(label, forward > 0 ? lessThan(206) : greaterThan(206));
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(runs, 1);
      expect(haptics, ['HapticFeedbackType.selectionClick']);
      expect(tester.getTopLeft(row).dx, 0);
      expect(find.text('Submit'), findsNothing);
    });

    testWidgets('a fast fling is enough, a slow one is not: $locale', (
      tester,
    ) async {
      await pump(tester, swipe(), locale: locale);
      await tester.fling(row, Offset(100 * forward, 0), 600);
      await tester.pumpAndSettle();
      expect(runs, 0);
      await tester.fling(row, Offset(-100 * forward, 0), 4000);
      await tester.pumpAndSettle();
      expect(runs, 0);
      await tester.fling(row, Offset(100 * forward, 0), 4000);
      await tester.pumpAndSettle();
      expect(runs, 1);
      expect(haptics, hasLength(1));
    });
  }

  testWidgets('springs back below the threshold, without a haptic', (
    tester,
  ) async {
    await pump(tester, swipe());
    final gesture = await hold(tester, _width * 0.3);
    expect(tester.getTopLeft(row).dx, greaterThan(0));
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(runs, 0);
    expect(haptics, isEmpty);
    expect(tester.getTopLeft(row).dx, 0);
  });

  testWidgets('dragging back cancels; the threshold is felt once', (
    tester,
  ) async {
    await pump(tester, swipe());
    final gesture = await hold(tester, 180);
    for (final dx in [-100.0, 100.0, -100.0]) {
      await gesture.moveBy(Offset(dx, 0));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(runs, 0);
    expect(haptics, hasLength(1));
  });

  testWidgets('a drag the system takes away does nothing', (tester) async {
    await pump(tester, swipe());
    final gesture = await hold(tester, 250);
    await gesture.cancel();
    await tester.pumpAndSettle();
    expect(runs, 0);
    expect(tester.getTopLeft(row).dx, 0);

    await tester.drag(row, const Offset(250, 0));
    await tester.pumpAndSettle();
    expect(runs, 1);
  });

  testWidgets('disabled, it stays put and has no action', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, swipe(enabled: false));
    final gesture = await hold(tester, 250);
    expect(tester.getTopLeft(row).dx, 0);
    await gesture.up();
    expect(runs, 0);
    expect(
      tester.getSemantics(row).getSemanticsData().customSemanticsActionIds,
      anyOf(isNull, isEmpty),
    );
    handle.dispose();
  });

  testWidgets('returns when it is disabled in the middle of a drag', (
    tester,
  ) async {
    await pump(tester, swipe());
    final gesture = await hold(tester, 250);
    await tester.pumpWidget(testApp(swipe(enabled: false)));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(row).dx, 0);
    await gesture.up();
    expect(runs, 0);
  });

  testWidgets('does nothing under an ancestor that ignores input', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester, IgnorePointer(child: swipe()));
    await tester.dragFrom(tester.getCenter(row), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(runs, 0);
    final data = tester.getSemantics(row).getSemanticsData();
    expect(data.hasAction(SemanticsAction.customAction), isFalse);
    handle.dispose();
  });

  testWidgets('screen readers run it from the row itself', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, swipe());
    // The merged node, not one of its parts.
    final data = tester.getSemantics(row).getSemanticsData();
    expect(data.label, 'Row');
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    tester.semantics.customAction(
      find.semantics.byPredicate((node) {
        final data = node.getSemanticsData();
        return data.label == 'Row' &&
            data.hasAction(SemanticsAction.customAction);
      }),
      const CustomSemanticsAction(label: 'Submit'),
    );
    expect(runs, 1);
    handle.dispose();
  });

  testWidgets('returns at once with reduced motion', (tester) async {
    await pump(tester, swipe(), reducedMotion: true);
    final gesture = await hold(tester, 100);
    await tester.pump(const Duration(milliseconds: 300));
    await gesture.up();
    await tester.pump();
    expect(tester.getTopLeft(row).dx, 0);
  });

  for (final c in kThemeMatrix) {
    testWidgets('every tone fits and is readable at 200%: ${c.name}', (
      tester,
    ) async {
      for (final tone in TTSwipeTone.values) {
        await pump(
          tester,
          swipe(tone: tone),
          locale: c.locale,
          brightness: c.brightness,
          textScale: 2,
        );
        final forward = c.locale == kArabic ? -1 : 1;
        for (final distance in [100.0, 250.0]) {
          final gesture = await hold(tester, distance * forward);
          expect(find.text('Submit'), findsOne);
          expectNoLayoutErrors(tester);
          await expectMeetsA11yGuidelines(tester);
          await gesture.cancel();
          await tester.pumpAndSettle();
        }
        expect(runs, 0);
      }
    });
  }
}
