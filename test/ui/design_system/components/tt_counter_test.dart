import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_counter.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

void main() {
  for (final c in kThemeMatrix) {
    testWidgets('renders and grows with text: ${c.name}', (tester) async {
      await tester.pumpApp(
        const Column(
          children: [
            TTCounter(count: 1),
            TTCounter(count: 42, signal: true),
            TTCounter(count: 1000),
          ],
        ),
        locale: c.locale,
        brightness: c.brightness,
        textScale: 2,
      );
      expectNoLayoutErrors(tester);
      final single = tester.getSize(find.byType(TTCounter).first);
      expect(single.width, greaterThanOrEqualTo(40));
    });
  }

  testWidgets('caps at 99+ and hides at 0', (tester) async {
    await tester.pumpApp(const TTCounter(count: 99));
    expect(find.text('99'), findsOneWidget);
    await tester.pumpApp(const TTCounter(count: 100));
    expect(find.text('99+'), findsOneWidget);
    for (final count in [0, -1]) {
      await tester.pumpApp(Center(child: TTCounter(count: count)));
      expect(find.byType(Text), findsNothing);
      expect(tester.getSize(find.byType(TTCounter)), Size.zero);
    }
  });

  testWidgets('is ink, or signal when unread', (tester) async {
    Color? fill() =>
        (tester.widget<Container>(find.byType(Container)).decoration!
                as BoxDecoration)
            .color;
    await tester.pumpApp(const TTCounter(count: 3));
    expect(fill(), AppColors.light.textPrimary);
    await tester.pumpApp(const TTCounter(count: 3, signal: true));
    expect(fill(), AppColors.light.signal);
  });

  testWidgets('announces the real count', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(const TTCounter(count: 120));
    expect(find.bySemanticsLabel('120'), findsOneWidget);
    await tester.pumpApp(const TTCounter(count: 120, signal: true));
    expect(find.bySemanticsLabel('120 unread'), findsOneWidget);
    await tester.pumpApp(
      const TTCounter(count: 3, semanticLabel: '3 comments'),
    );
    expect(find.bySemanticsLabel('3 comments'), findsOneWidget);
    await tester.pumpApp(
      const TTCounter(count: 3, signal: true),
      locale: kArabic,
    );
    expect(find.bySemanticsLabel('3 عناصر غير مقروءة'), findsOneWidget);
    handle.dispose();
  });
}
