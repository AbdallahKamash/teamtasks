import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_tabs.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

void main() {
  const english = ['All', 'Assigned to me', 'In review', 'Completed'];
  const arabic = ['الكل', 'مسندة إليّ', 'قيد المراجعة', 'مكتملة'];

  for (final c in kThemeMatrix) {
    testWidgets('lays out and meets the guidelines: ${c.name}', (tester) async {
      await tester.pumpApp(
        TTTabs(
          labels: c.locale == kArabic ? arabic : english,
          counts: const [
            TTTabCount(12),
            TTTabCount(4),
            null,
            TTTabCount.atLeast(20),
          ],
          index: 0,
          onChanged: (_) {},
        ),
        locale: c.locale,
        brightness: c.brightness,
        // Wide enough for every tab: a clipped one fails the target check.
        size: const Size(560, 740),
      );
      expectNoLayoutErrors(tester);
      await expectMeetsA11yGuidelines(tester);
    });
  }

  testWidgets('Arabic at 200% on a small phone scrolls, not overflows', (
    tester,
  ) async {
    await tester.pumpApp(
      TTTabs(labels: arabic, index: 3, onChanged: (_) {}),
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
    );
    expectNoLayoutErrors(tester);
    // The selected tab starts far outside a 360 dp row.
    final tab = tester.getRect(find.text(arabic.last));
    expect(tab.left, greaterThanOrEqualTo(0));
    expect(tab.right, lessThanOrEqualTo(TestSizes.smallPhone.width));
  });

  for (final (locale, spoken) in [
    (kEnglish, '20 or more'),
    (kArabic, '20 أو أكثر'),
  ]) {
    testWidgets('says that a count may be higher: $locale', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        TTTabs(
          labels: const ['A', 'B'],
          counts: const [TTTabCount(20), TTTabCount.atLeast(20)],
          index: 0,
          onChanged: (_) {},
        ),
        locale: locale,
      );
      expect(find.text('20'), findsOneWidget);
      // The plus follows the number in both languages.
      expect(
        tester.widget<Text>(find.text('20+')).textDirection,
        TextDirection.ltr,
      );
      expect(tester.getSemantics(find.text('A')).label, contains('20'));
      expect(tester.getSemantics(find.text('B')).label, contains(spoken));
      handle.dispose();
    });
  }

  testWidgets('the first label sits on the page margin', (tester) async {
    await tester.pumpApp(
      TTTabs(labels: english, index: 0, onChanged: (_) {}),
      size: TestSizes.phone,
    );
    expect(tester.getTopLeft(find.text('All')).dx, AppSpace.x5);
  });

  testWidgets('reports taps and selection, and does not shift labels', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var index = 0;
    await tester.pumpApp(
      StatefulBuilder(
        builder: (context, setState) => TTTabs(
          labels: english,
          index: index,
          onChanged: (i) => setState(() => index = i),
        ),
      ),
      size: TestSizes.tablet,
    );
    final before = tester.getTopLeft(find.text('Completed'));
    await tester.tap(find.text('In review'));
    await tester.pumpAndSettle();
    expect(index, 2);
    expect(
      tester.getSemantics(find.text('In review')),
      isSemantics(isSelected: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.text('All')),
      isSemantics(isSelected: false),
    );
    expect(tester.getTopLeft(find.text('Completed')), before);
    handle.dispose();
  });
}
