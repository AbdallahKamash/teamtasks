import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_progress.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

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

  testWidgets('animates changes, and not with reduced motion', (tester) async {
    await tester.pumpApp(const TTProgress.bar(value: 0), settle: false);
    await tester.pumpApp(const TTProgress.bar(value: 1), settle: false);
    await tester.pump(AppMotion.base ~/ 4);
    expect(barFill(tester), allOf(greaterThan(0), lessThan(1)));
    await tester.pumpAndSettle();
    expect(barFill(tester), 1);

    await tester.pumpApp(
      const TTProgress.bar(value: 0.5),
      reducedMotion: true,
      settle: false,
    );
    expect(barFill(tester), 0.5);
  });
}
