import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_progress.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/motion.dart';
import '../../../helpers/pump_app.dart';

void main() {
  double barFill(WidgetTester tester) => tester
      .widget<FractionallySizedBox>(find.byType(FractionallySizedBox))
      .widthFactor!;

  for (final c in kThemeMatrix) {
    testWidgets('renders: ${c.name}', (tester) async {
      await tester.pumpApp(
        const Column(
          children: [
            TTProgress.bar(value: 0.4),
            TTProgress.ring(value: 0.4),
            TTProgress.ring(value: 1, size: 32),
          ],
        ),
        locale: c.locale,
        brightness: c.brightness,
        size: TestSizes.smallPhone,
      );
      expectNoLayoutErrors(tester);
      expect(tester.getSize(find.byType(TTProgress).first), const Size(360, 3));
    });
  }

  testWidgets('the bar fills from the start edge', (tester) async {
    final fill = find.descendant(
      of: find.byType(FractionallySizedBox),
      matching: find.byType(ColoredBox),
    );
    await tester.pumpApp(
      const TTProgress.bar(value: 0.25),
      size: TestSizes.smallPhone,
    );
    expect(tester.getRect(fill), const Rect.fromLTWH(0, 0, 90, 3));
    await tester.pumpApp(const TTProgress.bar(value: 0.25), locale: kArabic);
    expect(tester.getRect(fill), const Rect.fromLTWH(270, 0, 90, 3));
  });

  testWidgets('announces a percentage', (tester) async {
    final handle = tester.ensureSemantics();
    for (final (value, percent) in [
      (0.0, '0%'),
      (0.29, '29%'),
      (0.999, '99%'),
      (1.0, '100%'),
      (7.0, '100%'),
      (-1.0, '0%'),
      (double.nan, '0%'),
    ]) {
      for (final progress in [
        TTProgress.bar(value: value, semanticLabel: 'Checklist'),
        TTProgress.ring(value: value, semanticLabel: 'Checklist'),
      ]) {
        await tester.pumpApp(progress);
        expect(
          tester.getSemantics(find.byType(TTProgress)),
          matchesSemantics(label: 'Checklist', value: percent),
        );
      }
    }
    handle.dispose();
  });

  testWidgets('moves to a new value, but not to the first', (tester) async {
    final change = await pumpChanging(
      tester,
      0.8,
      (value) => TTProgress.bar(value: value),
    );
    change(0.2);
    await tester.pump();
    expect(barFill(tester), 0.8);
    await tester.pump(AppMotion.base ~/ 2);
    expect(barFill(tester), inExclusiveRange(0.2, 0.8));
    await tester.pumpAndSettle();
    expect(barFill(tester), 0.2);

    await tester.pumpWidget(testApp(const TTProgress.bar(value: 0.6)));
    await tester.pumpWidget(
      testApp(const TTProgress.bar(key: Key('new'), value: 0.6)),
    );
    expect(barFill(tester), 0.6);
  });

  testWidgets('reduced motion fades without moving', (tester) async {
    final change = await pumpChanging(
      tester,
      0.8,
      (value) => TTProgress.bar(value: value),
      reducedMotion: true,
    );
    change(0.2);
    await tester.pump();
    await tester.pump(AppMotion.fast ~/ 2);
    expect(
      tester
          .widgetList<FractionallySizedBox>(find.byType(FractionallySizedBox))
          .map((bar) => bar.widthFactor),
      [0.8, 0.2],
    );
    await tester.pumpAndSettle();
    expect(barFill(tester), 0.2);
  });
}
