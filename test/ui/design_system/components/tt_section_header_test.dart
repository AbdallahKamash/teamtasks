import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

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

  group('scrollToSection', () {
    late Map<String, GlobalKey> keys;
    final body = GlobalKey();

    Future<ScrollPosition> pump(
      WidgetTester tester, {
      bool bar = true,
      bool reducedMotion = false,
    }) async {
      keys = {
        for (final name in ['One', 'Two', 'Three']) name: GlobalKey(),
      };
      await tester.pumpApp(
        CustomScrollView(
          slivers: [
            if (bar)
              const PinnedHeaderSliver(
                child: SizedBox(height: 80, child: Text('Bar')),
              ),
            SliverToBoxAdapter(key: body, child: const SizedBox(height: 100)),
            for (final MapEntry(key: name, value: key) in keys.entries)
              SliverMainAxisGroup(
                key: key,
                slivers: [
                  TTStickySectionHeader(title: name),
                  SliverList.builder(
                    itemCount: 30,
                    // Later rows are taller, which spoils any estimate.
                    itemBuilder: (_, i) => SizedBox(height: 40.0 + 2 * i),
                  ),
                ],
              ),
          ],
        ),
        size: TestSizes.phone,
        reducedMotion: reducedMotion,
      );
      return tester.state<ScrollableState>(find.byType(Scrollable)).position;
    }

    double top(WidgetTester tester, String title) =>
        tester.getTopLeft(find.widgetWithText(TTSectionHeader, title)).dy;

    for (final reducedMotion in [false, true]) {
      testWidgets('puts the section under the pinned bar, both ways '
          '(reduced motion: $reducedMotion)', (tester) async {
        await pump(tester, reducedMotion: reducedMotion);
        for (final name in ['Three', 'One', 'Two']) {
          unawaited(
            scrollToSection(
              keys[name]!.currentContext!,
              firstContent: body.currentContext,
            ),
          );
          await tester.pumpAndSettle();
          expect(top(tester, name), moreOrLessEquals(80, epsilon: 1));
        }
      });
    }

    testWidgets('needs no bar', (tester) async {
      await pump(tester, bar: false);
      unawaited(scrollToSection(keys['Two']!.currentContext!));
      await tester.pumpAndSettle();
      expect(top(tester, 'Two'), moreOrLessEquals(0, epsilon: 1));
    });

    testWidgets('gives way to the user', (tester) async {
      final position = await pump(tester);
      unawaited(
        scrollToSection(
          keys['Three']!.currentContext!,
          firstContent: body.currentContext,
        ),
      );
      await tester.pump();
      await tester.pump(AppMotion.fast);
      position.jumpTo(10);
      await tester.pumpAndSettle();
      expect(position.pixels, 10);
    });
  });
}
