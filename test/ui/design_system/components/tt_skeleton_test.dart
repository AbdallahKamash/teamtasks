import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';

import '../../../helpers/pump_app.dart';

void main() {
  double opacity(WidgetTester tester) => tester
      .widget<FadeTransition>(
        find.descendant(
          of: find.byType(TTSkeletonGroup),
          matching: find.byType(FadeTransition),
        ),
      )
      .opacity
      .value;

  for (final c in kThemeMatrix) {
    testWidgets('lays out: ${c.name}', (tester) async {
      await tester.pumpApp(
        const TTSkeletonList(),
        locale: c.locale,
        brightness: c.brightness,
        size: TestSizes.smallPhone,
        settle: false,
      );
      expectNoLayoutErrors(tester);
    });
  }

  testWidgets('is cut off, not overflowing, at 200% in a short space', (
    tester,
  ) async {
    await tester.pumpApp(
      const SizedBox(height: 200, child: TTSkeletonList()),
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
      settle: false,
    );
    expectNoLayoutErrors(tester);
  });

  testWidgets('pulses', (tester) async {
    await tester.pumpApp(const TTSkeletonList(), settle: false);
    final before = opacity(tester);
    await tester.pump(const Duration(milliseconds: 500));
    expect(opacity(tester), isNot(before));
  });

  testWidgets('stands still under reduced motion', (tester) async {
    await tester.pumpApp(const TTSkeletonList(), reducedMotion: true);
    expect(opacity(tester), 1);
    await tester.pump(const Duration(milliseconds: 500));
    expect(opacity(tester), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('reads Loading once and nothing else', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(const TTSkeletonList(rows: 3), reducedMotion: true);
    expect(find.semantics.byLabel('Loading'), findsOne);
    handle.dispose();
  });

  testWidgets('a skeleton row is as tall as a real row', (tester) async {
    await tester.pumpApp(
      const Column(
        children: [
          TTSkeletonRow(),
          TTListRow(title: Text('A'), subtitle: Text('B')),
        ],
      ),
    );
    expect(
      tester.getSize(find.byType(TTSkeletonRow)).height,
      tester.getSize(find.byType(TTListRow).last).height,
    );
  });
}
