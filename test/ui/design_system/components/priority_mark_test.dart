import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/ui/core/design_system/components/priority_mark.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

void main() {
  final ticks = find.descendant(
    of: find.byType(PriorityMark),
    matching: find.byType(CustomPaint),
  );

  for (final c in kThemeMatrix) {
    testWidgets('every priority renders: ${c.name}', (tester) async {
      await tester.pumpApp(
        Column(
          children: [
            for (final p in TaskPriority.values) ...[
              PriorityMark(priority: p),
              PriorityMark(priority: p, showLabel: true),
            ],
          ],
        ),
        locale: c.locale,
        brightness: c.brightness,
        textScale: 2,
        size: TestSizes.smallPhone,
      );
      expectNoLayoutErrors(tester);
    });
  }

  test('tick counts rise with urgency', () {
    expect(PriorityMark.ticksOf(TaskPriority.normal), 1);
    expect(PriorityMark.ticksOf(TaskPriority.suggestion), 2);
    expect(PriorityMark.ticksOf(TaskPriority.urgent), 3);
    expect(PriorityMark.ticksOf(TaskPriority.veryUrgent), 4);
  });

  testWidgets('fills the counted ticks and keeps its width', (tester) async {
    const colors = AppColors.light;
    for (final p in TaskPriority.values) {
      await tester.pumpApp(Center(child: PriorityMark(priority: p)));
      final fill = p == TaskPriority.veryUrgent
          ? colors.signal
          : colors.textPrimary;
      final filled = PriorityMark.ticksOf(p);
      final pattern = paints;
      for (var i = 0; i < PriorityMark.tickCount; i++) {
        pattern.rect(color: i < filled ? fill : colors.lineStrong);
      }
      expect(ticks, pattern, reason: p.name);
      expect(tester.getSize(ticks), const Size.square(14));
    }
  });

  testWidgets('muted never draws the signal and reads the same', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    const colors = AppColors.light;
    await tester.pumpApp(
      const Center(
        child: PriorityMark(
          priority: TaskPriority.veryUrgent,
          showLabel: true,
          muted: true,
        ),
      ),
    );
    final pattern = paints;
    for (var i = 0; i < PriorityMark.tickCount; i++) {
      pattern.rect(color: colors.textTertiary);
    }
    expect(ticks, pattern);
    expect(
      tester.widget<Text>(find.text('Very urgent')).style!.color,
      isNot(colors.signalText),
    );
    expect(find.bySemanticsLabel('Very urgent'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the tallest tick is at the reading end', (tester) async {
    const mark = Center(child: PriorityMark(priority: TaskPriority.normal));
    await tester.pumpApp(mark);
    expect(
      ticks,
      paints
        ..rect(rect: const Rect.fromLTRB(0, 14 - 14 * 0.4, 2, 14))
        ..rect()
        ..rect()
        ..rect(rect: const Rect.fromLTRB(12, 0, 14, 14)),
    );
    await tester.pumpApp(mark, locale: kArabic);
    expect(
      ticks,
      paints
        ..rect(rect: const Rect.fromLTRB(12, 14 - 14 * 0.4, 14, 14))
        ..rect()
        ..rect()
        ..rect(rect: const Rect.fromLTRB(0, 0, 2, 14)),
    );
  });

  testWidgets('says the priority once', (tester) async {
    final handle = tester.ensureSemantics();
    for (final showLabel in [false, true]) {
      await tester.pumpApp(
        PriorityMark(priority: TaskPriority.veryUrgent, showLabel: showLabel),
      );
      expect(find.bySemanticsLabel('Very urgent'), findsOneWidget);
    }
    await tester.pumpApp(
      const PriorityMark(priority: TaskPriority.urgent),
      locale: kArabic,
    );
    expect(find.bySemanticsLabel('عاجلة'), findsOneWidget);
    handle.dispose();
  });
}
