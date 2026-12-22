import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/due_chip.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

void main() {
  // A Wednesday.
  final now = DateTime(2026, 6, 10, 12);

  final cases = <({DateTime due, String en, String ar, String spoken})>[
    (
      due: DateTime(2026, 6, 7, 9),
      en: '3 d overdue',
      ar: 'متأخرة 3 أيام',
      spoken: '3 days overdue',
    ),
    (
      due: DateTime(2026, 6, 9, 9),
      en: '1 d overdue',
      ar: 'متأخرة يومًا واحدًا',
      spoken: '1 day overdue',
    ),
    (
      due: DateTime(2026, 6, 8, 9),
      en: '2 d overdue',
      ar: 'متأخرة يومين',
      spoken: '2 days overdue',
    ),
    (
      due: DateTime(2026, 5, 30, 9),
      en: '11 d overdue',
      ar: 'متأخرة 11 يومًا',
      spoken: '11 days overdue',
    ),
    (
      due: DateTime(2026, 6, 10, 9),
      en: 'Overdue',
      ar: 'متأخرة',
      spoken: 'Overdue',
    ),
    (
      due: DateTime(2026, 6, 10, 18),
      en: 'Today',
      ar: 'اليوم',
      spoken: 'Due Today',
    ),
    (
      due: DateTime(2026, 6, 11, 9),
      en: 'Tomorrow',
      ar: 'غدًا',
      spoken: 'Due Tomorrow',
    ),
    (
      due: DateTime(2026, 6, 15, 9),
      en: 'Mon 15',
      ar: 'الاثنين 15',
      spoken: 'Due Mon 15',
    ),
    (
      due: DateTime(2026, 6, 30, 9),
      en: 'Jun 30',
      ar: '30 يونيو',
      spoken: 'Due Jun 30',
    ),
    (
      due: DateTime(2027, 4, 6, 9),
      en: 'Apr 6, 2027',
      ar: '6 أبريل 2027',
      spoken: 'Due Apr 6, 2027',
    ),
  ];

  testWidgets('words in English and Arabic', (tester) async {
    final handle = tester.ensureSemantics();
    for (final c in cases) {
      await tester.pumpApp(DueChip(dueAt: c.due, now: now));
      expect(find.text(c.en), findsOneWidget);
      expect(find.bySemanticsLabel(c.spoken), findsOneWidget);
      await tester.pumpApp(
        DueChip(dueAt: c.due, now: now),
        locale: kArabic,
      );
      expect(find.text(c.ar), findsOneWidget);
    }
    handle.dispose();
  });

  for (final c in kThemeMatrix) {
    testWidgets('fits at 200% text: ${c.name}', (tester) async {
      await tester.pumpApp(
        Column(
          children: [
            for (final dense in [false, true])
              for (final due in cases)
                DueChip(dueAt: due.due, now: now, dense: dense),
          ],
        ),
        locale: c.locale,
        brightness: c.brightness,
        textScale: 2,
        size: const Size(360, 1200),
      );
      expectNoLayoutErrors(tester);
    });
  }

  testWidgets('colour follows urgency, with a clock when overdue', (
    tester,
  ) async {
    const colors = AppColors.light;
    Future<void> expectLook(
      DateTime due,
      Color color, {
      required bool clock,
      bool completed = false,
    }) async {
      await tester.pumpApp(DueChip(dueAt: due, now: now, completed: completed));
      expect(tester.widget<Text>(find.byType(Text)).style!.color, color);
      expect(
        find.byIcon(AppIcons.clock),
        clock ? findsOneWidget : findsNothing,
      );
    }

    final past = DateTime(2026, 6, 7);
    final today = DateTime(2026, 6, 10, 18);
    await expectLook(past, colors.signalText, clock: true);
    await expectLook(today, colors.caution, clock: false);
    await expectLook(DateTime(2026, 6, 11), colors.textSecondary, clock: false);
    for (final due in [past, today]) {
      await expectLook(
        due,
        colors.textSecondary,
        clock: false,
        completed: true,
      );
    }
  });

  testWidgets('shows nothing without a due date', (tester) async {
    await tester.pumpApp(Center(child: DueChip(dueAt: null, now: now)));
    expect(find.byType(Text), findsNothing);
    expect(tester.getSize(find.byType(DueChip)), Size.zero);
  });
}
