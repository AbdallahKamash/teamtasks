import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

void main() {
  Widget empty(Locale locale, {VoidCallback? onAction}) => TTEmptyState(
    icon: AppIcons.inbox,
    title: locale == kArabic
        ? 'لا شيء ينتظرك اليوم'
        : 'Nothing needs you today',
    message: locale == kArabic
        ? 'ستظهر المهام الجديدة هنا.'
        : 'New tasks appear here.',
    actionLabel: locale == kArabic ? 'مهمة جديدة' : 'New task',
    onAction: onAction ?? () {},
  );

  for (final c in kThemeMatrix) {
    testWidgets('lays out and meets the guidelines: ${c.name}', (tester) async {
      await tester.pumpApp(
        empty(c.locale),
        locale: c.locale,
        brightness: c.brightness,
        size: TestSizes.phone,
      );
      expectNoLayoutErrors(tester);
      await expectMeetsA11yGuidelines(tester);
    });
  }

  testWidgets('Arabic at 200% scrolls in a short space', (tester) async {
    await tester.pumpApp(
      SizedBox(height: 220, child: empty(kArabic)),
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
    );
    expectNoLayoutErrors(tester);
  });

  testWidgets('is centred only as a whole compact screen', (tester) async {
    final title = find.text('Nothing needs you today');
    await tester.pumpApp(empty(kEnglish), size: TestSizes.phone);
    expect(tester.getCenter(title).dx, TestSizes.phone.width / 2);

    await tester.pumpApp(
      ListView(children: [empty(kEnglish)]),
      size: TestSizes.phone,
    );
    expect(tester.getTopLeft(title).dx, AppSpace.x5);

    await tester.pumpApp(empty(kEnglish), size: TestSizes.desktop);
    expect(tester.getTopLeft(title).dx, AppSpace.x8);
  });

  testWidgets('the action fires', (tester) async {
    var tapped = 0;
    await tester.pumpApp(empty(kEnglish, onAction: () => tapped++));
    await tester.tap(find.text('New task'));
    expect(tapped, 1);
  });

  testWidgets('fill works in the space left under a large top bar', (
    tester,
  ) async {
    for (final scale in [1.0, 2.0]) {
      await tester.pumpApp(
        const CustomScrollView(
          slivers: [
            TTTopBar.large(title: 'Today'),
            SliverFillRemaining(
              hasScrollBody: false,
              child: TTEmptyState(
                icon: AppIcons.inbox,
                title: 'Nothing needs you today',
                fill: true,
              ),
            ),
          ],
        ),
        textScale: scale,
        size: TestSizes.phone,
      );
      expectNoLayoutErrors(tester);
      expect(
        tester.getCenter(find.text('Nothing needs you today')).dx,
        TestSizes.phone.width / 2,
      );
    }
  });

  testWidgets('fits a short, wide pane at 200% in a filling sliver', (
    tester,
  ) async {
    await tester.pumpApp(
      const CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: TTEmptyState(
              icon: AppIcons.tasks,
              title: 'A title that needs a second line at this width',
              message: 'And a message that needs a second line as well here.',
              fill: true,
            ),
          ),
        ],
      ),
      size: const Size(740, 200),
      textScale: 2,
    );
    expectNoLayoutErrors(tester);
  });
}
