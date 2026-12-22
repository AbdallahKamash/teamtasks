import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_segmented.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

Widget _gallery({required bool arabic}) {
  final labels = arabic
      ? ['مقترحة', 'عادية', 'عاجلة', 'عاجلة جدًا']
      : ['Suggestion', 'Normal', 'Urgent', 'Very urgent'];
  return Column(
    spacing: AppSpace.x4,
    children: [
      for (final (count, icon, enabled) in [
        (2, AppIcons.clock, true),
        (3, null, true),
        (4, null, true),
        (3, null, false),
      ])
        TTSegmented<int>(
          segments: [
            for (var i = 0; i < count; i++)
              TTSegment(value: i, label: labels[i], icon: icon),
          ],
          selected: 1,
          onChanged: enabled ? (_) {} : null,
        ),
    ],
  );
}

void main() {
  for (final m in kThemeMatrix) {
    testWidgets('renders its states, ${m.name}', (tester) async {
      await tester.pumpApp(
        _gallery(arabic: m.locale == kArabic),
        locale: m.locale,
        brightness: m.brightness,
        size: TestSizes.phone,
      );
      expectNoLayoutErrors(tester);
      await expectMeetsA11yGuidelines(tester);
    });
  }

  testWidgets('survives Arabic at 200% on a small phone', (tester) async {
    await tester.pumpApp(
      _gallery(arabic: true),
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
    );
    expectNoLayoutErrors(tester);
    await expectMeetsA11yGuidelines(tester);
  });

  testWidgets('segments are equal, exclusive and report a new choice', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final changes = <int>[];
    await tester.pumpApp(
      Align(
        alignment: Alignment.topCenter,
        child: TTSegmented<int>(
          semanticLabel: 'View',
          segments: const [
            TTSegment(value: 0, label: 'A'),
            TTSegment(value: 1, label: 'A much longer one'),
          ],
          selected: 0,
          onChanged: changes.add,
        ),
      ),
    );
    final surfaces = find.byType(TTTappable);
    expect(tester.getSize(surfaces.at(0)), tester.getSize(surfaces.at(1)));
    expect(
      tester.widget<TTTappable>(surfaces.at(0)).color,
      AppColors.light.textPrimary,
    );
    expect(
      tester.getSemantics(find.text('A')),
      isSemantics(
        label: 'A',
        isButton: true,
        isSelected: true,
        isInMutuallyExclusiveGroup: true,
      ),
    );
    expect(find.bySemanticsLabel('View'), findsOneWidget);
    await tester.tap(find.text('A'));
    await tester.tap(find.text('A much longer one'));
    expect(changes, [1]);
    handle.dispose();
  });

  for (final brightness in Brightness.values) {
    testWidgets('focus shows on the selected segment, ${brightness.name}', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.pumpApp(
        TTSegmented<int>(
          segments: const [
            TTSegment(value: 0, label: 'A'),
            TTSegment(value: 1, label: 'B'),
          ],
          selected: 0,
          onChanged: (_) {},
        ),
        brightness: brightness,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final painter = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((paint) => paint.foregroundPainter)
          .whereType<TTFocusRingPainter>()
          .single;
      final colors = AppColors.of(brightness);
      expect(
        tester.widget<TTTappable>(find.byType(TTTappable).first).color,
        colors.textPrimary,
      );
      expect(painter.color, colors.canvas);
    });
  }
}
