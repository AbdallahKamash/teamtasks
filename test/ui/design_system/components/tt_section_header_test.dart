import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';

import '../../../helpers/pump_app.dart';

void main() {
  Widget sample(Locale locale) {
    String s(String en, String ar) => locale == kArabic ? ar : en;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: TTSectionHeader(
            title: s('Overdue', 'متأخرة'),
            count: 3,
            expanded: true,
            onToggle: () {},
          ),
        ),
        TTStickySectionHeader(
          title: s('Waiting for your review', 'بانتظار مراجعتك أنت شخصيًا'),
          count: 12,
          action: TTButton(
            label: s('All', 'الكل'),
            onPressed: () {},
            variant: TTButtonVariant.ghost,
            size: TTButtonSize.sm,
          ),
        ),
      ],
    );
  }

  for (final c in kThemeMatrix) {
    testWidgets('lays out and meets the guidelines: ${c.name}', (tester) async {
      await tester.pumpApp(
        sample(c.locale),
        locale: c.locale,
        brightness: c.brightness,
        size: TestSizes.phone,
      );
      expectNoLayoutErrors(tester);
      await expectMeetsA11yGuidelines(tester);
    });
  }

  testWidgets('Arabic at 200% on a small phone does not overflow', (
    tester,
  ) async {
    await tester.pumpApp(
      sample(kArabic),
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
    );
    expectNoLayoutErrors(tester);
  });

  testWidgets('is a header that reports and toggles its expanded state', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var toggled = 0;
    await tester.pumpApp(
      TTSectionHeader(
        title: 'Overdue',
        count: 3,
        expanded: false,
        onToggle: () => toggled++,
      ),
    );
    expect(
      tester.getSemantics(find.text('Overdue')),
      matchesSemantics(
        label: 'Overdue\n3',
        isHeader: true,
        isButton: true,
        hasExpandedState: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    await tester.tap(find.text('Overdue'));
    expect(toggled, 1);
    handle.dispose();
  });

  testWidgets('sticks until the next group pushes it out', (tester) async {
    await tester.pumpApp(
      CustomScrollView(
        slivers: [
          for (final group in ['One', 'Two'])
            SliverMainAxisGroup(
              slivers: [
                TTStickySectionHeader(title: group),
                SliverList.builder(
                  itemCount: 20,
                  itemBuilder: (_, i) => TTListRow(title: Text('$group $i')),
                ),
              ],
            ),
        ],
      ),
      size: TestSizes.phone,
    );
    final scroll = find.byType(CustomScrollView);
    await tester.drag(scroll, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(TTSectionHeader).first).dy, 0);

    await tester.drag(scroll, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('One'), findsNothing);
    expect(find.text('Two').hitTestable(), findsOne);
  });
}
