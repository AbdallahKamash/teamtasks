import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/ui/core/design_system/components/status_glyph.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/haptics.dart';
import '../../../helpers/motion.dart';
import '../../../helpers/pump_app.dart';

void main() {
  DialPainter painter(WidgetTester tester) =>
      tester
              .widget<CustomPaint>(
                find.descendant(
                  of: find.byType(StatusGlyph),
                  matching: find.byType(CustomPaint),
                ),
              )
              .painter!
          as DialPainter;

  Future<List<int>> pixels(WidgetTester tester, DialPainter dial) async {
    final bytes = await tester.runAsync(() async {
      final recorder = PictureRecorder();
      dial.paint(Canvas(recorder), const Size.square(48));
      final image = await recorder.endRecording().toImage(48, 48);
      return image.toByteData();
    });
    return bytes!.buffer.asUint8List();
  }

  for (final c in kThemeMatrix) {
    testWidgets('every status renders: ${c.name}', (tester) async {
      await tester.pumpApp(
        Column(
          children: [
            for (final status in TaskStatus.values) ...[
              for (final size in [12.0, 16.0, 32.0])
                StatusGlyph(status: status, size: size),
              StatusLabel(status: status),
            ],
          ],
        ),
        locale: c.locale,
        brightness: c.brightness,
      );
      expectNoLayoutErrors(tester);
    });
  }

  test('every status has its own shape', () {
    expect(TaskStatus.values.map(StatusGlyph.shapeOf).toSet(), hasLength(5));
    expect(StatusGlyph.shapeOf(TaskStatus.assigned).sweep, 0);
    expect(StatusGlyph.shapeOf(TaskStatus.submittedForReview).sweep, 0.25);
    expect(StatusGlyph.shapeOf(TaskStatus.underReview).sweep, 0.5);
    expect(StatusGlyph.shapeOf(TaskStatus.completed).tick, 1);
    expect(StatusGlyph.shapeOf(TaskStatus.rejected).slash, 1);
  });

  testWidgets('statuses differ on screen when all inks are one colour', (
    tester,
  ) async {
    final drawn = <String>{};
    for (final status in TaskStatus.values) {
      final dial = DialPainter(
        shape: StatusGlyph.shapeOf(status),
        ink: const Color(0xFF000000),
        signal: const Color(0xFF000000),
        paper: const Color(0xFFFFFFFF),
      );
      drawn.add((await pixels(tester, dial)).join(','));
    }
    expect(drawn, hasLength(TaskStatus.values.length));
  });

  testWidgets('only rejected uses signal', (tester) async {
    for (final status in TaskStatus.values) {
      await tester.pumpApp(StatusGlyph(status: status, animate: false));
      final rejected = status == TaskStatus.rejected;
      expect(
        find.byType(CustomPaint).last,
        paints..circle(
          color: rejected
              ? AppColors.light.signal
              : AppColors.light.textPrimary,
        ),
        reason: status.name,
      );
    }
  });

  testWidgets('the dial does not mirror in Arabic', (tester) async {
    const glyph = StatusGlyph(status: TaskStatus.submittedForReview);
    await tester.pumpApp(glyph);
    final ltr = await pixels(tester, painter(tester));
    await tester.pumpApp(glyph, locale: kArabic);
    expect(await pixels(tester, painter(tester)), ltr);
    expect(
      find.descendant(
        of: find.byType(StatusGlyph),
        matching: find.byType(Transform),
      ),
      findsNothing,
    );
    // The filled quarter is the one after 12 o'clock.
    int alphaAt(int x, int y) => ltr[(y * 48 + x) * 4 + 3];
    expect(alphaAt(32, 16), 255);
    expect(alphaAt(16, 16), 0);
  });

  Finder dials() => find.descendant(
    of: find.byType(StatusGlyph),
    matching: find.byType(CustomPaint),
  );

  testWidgets('a status change sweeps, but the first status does not', (
    tester,
  ) async {
    final change = await pumpChanging(
      tester,
      TaskStatus.underReview,
      (status) => StatusGlyph(status: status),
    );
    expect(painter(tester).shape.sweep, 0.5);

    change(TaskStatus.assigned);
    await tester.pump();
    await tester.pump(AppMotion.base ~/ 4);
    final early = painter(tester).shape.sweep;
    expect(early, inExclusiveRange(0, 0.5));
    await tester.pump(AppMotion.base ~/ 4);
    expect(painter(tester).shape.sweep, inExclusiveRange(0, early));
    await tester.pumpAndSettle();
    expect(painter(tester).shape.sweep, 0);
  });

  testWidgets('the first frame shows the status at rest', (tester) async {
    await tester.pumpWidget(
      testApp(const StatusGlyph(status: TaskStatus.completed)),
    );
    expect(painter(tester).shape, StatusGlyph.shapeOf(TaskStatus.completed));
  });

  testWidgets('another change on the way goes on from there', (tester) async {
    final change = await pumpChanging(
      tester,
      TaskStatus.assigned,
      (status) => StatusGlyph(status: status),
    );
    change(TaskStatus.completed);
    await tester.pump();
    await tester.pump(AppMotion.base ~/ 2);
    final reached = painter(tester).shape.sweep;
    change(TaskStatus.underReview);
    await tester.pump();
    expect(painter(tester).shape.sweep, reached);
    await tester.pumpAndSettle();
    expect(painter(tester).shape, StatusGlyph.shapeOf(TaskStatus.underReview));
  });

  testWidgets('reduced motion fades to the new status without sweeping', (
    tester,
  ) async {
    final change = await pumpChanging(
      tester,
      TaskStatus.assigned,
      (status) => StatusGlyph(status: status),
      reducedMotion: true,
    );
    change(TaskStatus.underReview);
    await tester.pump();
    await tester.pump(AppMotion.fast ~/ 2);
    expect(
      [
        for (final paint in tester.widgetList<CustomPaint>(dials()))
          (paint.painter! as DialPainter).shape,
      ],
      [
        StatusGlyph.shapeOf(TaskStatus.assigned),
        StatusGlyph.shapeOf(TaskStatus.underReview),
      ],
    );
    await tester.pumpAndSettle();
    expect(painter(tester).shape.sweep, 0.5);
  });

  testWidgets('hapticOnChange is felt once, when the dial has arrived', (
    tester,
  ) async {
    final haptics = recordHaptics(tester);
    for (final reduced in [false, true]) {
      haptics.clear();
      final change = await pumpChanging(
        tester,
        TaskStatus.assigned,
        (status) => StatusGlyph(
          key: ValueKey(reduced),
          status: status,
          hapticOnChange: true,
        ),
        reducedMotion: reduced,
      );
      expect(haptics, isEmpty);
      change(TaskStatus.completed);
      await tester.pump();
      await tester.pump(AppMotion.fast ~/ 2);
      expect(haptics, isEmpty);
      await tester.pumpAndSettle();
      expect(haptics, ['selectionClick']);
    }
  });

  testWidgets('a change is not felt by default', (tester) async {
    final haptics = recordHaptics(tester);
    final change = await pumpChanging(
      tester,
      TaskStatus.assigned,
      (status) => StatusGlyph(status: status),
    );
    change(TaskStatus.completed);
    await tester.pumpAndSettle();
    expect(haptics, isEmpty);
  });

  testWidgets('says the status once', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(const StatusGlyph(status: TaskStatus.rejected));
    expect(find.bySemanticsLabel('Rejected'), findsOneWidget);

    await tester.pumpApp(
      const StatusGlyph(status: TaskStatus.rejected, semanticLabel: 'Returned'),
    );
    expect(find.bySemanticsLabel('Returned'), findsOneWidget);

    await tester.pumpApp(const StatusLabel(status: TaskStatus.rejected));
    expect(find.bySemanticsLabel('Rejected'), findsOneWidget);

    await tester.pumpApp(
      const StatusGlyph(status: TaskStatus.rejected),
      locale: kArabic,
    );
    expect(find.bySemanticsLabel('مرفوضة'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('labels fit in Arabic at 200% text', (tester) async {
    await tester.pumpApp(
      Column(
        children: [for (final s in TaskStatus.values) StatusLabel(status: s)],
      ),
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
    );
    expectNoLayoutErrors(tester);
  });
}
