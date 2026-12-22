import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_menu.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_page.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_tabs.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

void main() {
  Widget large(Locale locale, {VoidCallback? onSearch, Widget? bottom}) {
    String s(String en, String ar) => locale == kArabic ? ar : en;
    return CustomScrollView(
      slivers: [
        TTTopBar.large(
          title: s('Preventive maintenance', 'الصيانة الوقائية'),
          subtitle: s('12 open', '12 مهمة مفتوحة'),
          actions: [
            TTIconButton(
              icon: AppIcons.search,
              label: s('Search', 'بحث'),
              onPressed: onSearch ?? () {},
            ),
          ],
          bottom: bottom,
        ),
        SliverList.builder(
          itemCount: 40,
          itemBuilder: (_, i) => TTListRow(title: Text('$i')),
        ),
      ],
    );
  }

  Widget small(Locale locale) => Scaffold(
    appBar: TTTopBar.small(
      title: locale == kArabic
          ? 'تفاصيل المهمة الطويلة جدًا'
          : 'A rather long task detail title',
      leading: TTIconButton(
        icon: AppIcons.close,
        label: 'Close',
        onPressed: () {},
      ),
    ),
    body: const SizedBox(key: Key('body')),
  );

  for (final c in kThemeMatrix) {
    testWidgets('both forms lay out and meet the guidelines: ${c.name}', (
      tester,
    ) async {
      for (final bar in [large(c.locale), small(c.locale)]) {
        await tester.pumpApp(
          bar,
          locale: c.locale,
          brightness: c.brightness,
          size: TestSizes.phone,
        );
        expectNoLayoutErrors(tester);
        await expectMeetsA11yGuidelines(tester);
      }
    });
  }

  testWidgets('Arabic at 200% on a small phone keeps whole titles', (
    tester,
  ) async {
    await tester.pumpApp(
      large(kArabic),
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
      scaffold: false,
    );
    expectNoLayoutErrors(tester);

    await tester.pumpApp(
      small(kArabic),
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
      scaffold: false,
    );
    expectNoLayoutErrors(tester);
    // The body starts below the text, so no line is cut off.
    expect(
      tester.getTopLeft(find.byKey(const Key('body'))).dy,
      greaterThanOrEqualTo(
        tester.getBottomLeft(find.textContaining('تفاصيل')).dy,
      ),
    );
  });

  testWidgets('the large title collapses into the bar and stays pinned', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var searches = 0;
    await tester.pumpApp(
      large(
        kEnglish,
        onSearch: () => searches++,
        bottom: TTTabs(labels: const ['A', 'B'], index: 0, onChanged: (_) {}),
      ),
      size: TestSizes.phone,
      scaffold: false,
    );
    // Bar title first, large title second; only one is ever read.
    final titles = find.text('Preventive maintenance');
    expect(titles, findsNWidgets(2));
    expect(find.semantics.byLabel('Preventive maintenance'), findsOne);
    expect(tester.getTopLeft(titles.at(1)).dx, AppSpace.x5);
    final tabsTop = tester.getTopLeft(find.byType(TTTabs)).dy;

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('Preventive maintenance'), findsOne);
    expect(tester.getTopLeft(titles.first).dx, AppSpace.x5);
    expect(tester.getTopLeft(find.byType(TTTabs)).dy, TTTopBar.minHeight);
    expect(tabsTop, greaterThan(TTTopBar.minHeight));

    await tester.tap(find.byType(TTIconButton));
    expect(searches, 1);
    handle.dispose();
  });

  testWidgets('the small bar offers a localised way back when it can pop', (
    tester,
  ) async {
    await tester.pumpApp(
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  const Scaffold(appBar: TTTopBar.small(title: 'Detail')),
            ),
          ),
          child: const Text('open'),
        ),
      ),
      locale: kArabic,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final back = find.byWidgetPredicate(
      (w) => w is TTIconButton && w.label == 'رجوع',
    );
    expect(back, findsOne);
    expect(AppIcons.back.matchTextDirection, isTrue);
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(find.text('Detail'), findsNothing);
  });

  testWidgets('the small bar draws its hairline only when scrolled under', (
    tester,
  ) async {
    await tester.pumpApp(
      Scaffold(
        appBar: const TTTopBar.small(title: 'Detail'),
        body: ListView.builder(
          itemCount: 40,
          itemBuilder: (_, i) => TTListRow(title: Text('$i')),
        ),
      ),
      scaffold: false,
    );
    Color rule() {
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(TTTopBar),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      return ((box.decoration as BoxDecoration).border! as Border).bottom.color;
    }

    expect(rule().a, 0);
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(rule(), AppColors.light.line);
  });

  group('the collapsed title', () {
    Future<RenderParagraph> collapsed(
      WidgetTester tester,
      String title, {
      double textScale = 2,
      int actions = 4,
    }) async {
      await tester.pumpApp(
        CustomScrollView(
          slivers: [
            TTTopBar.large(
              title: title,
              actions: [
                for (var i = 0; i < actions; i++)
                  TTIconButton(
                    icon: AppIcons.search,
                    label: '$i',
                    onPressed: () {},
                  ),
              ],
            ),
            SliverList.builder(
              itemCount: 40,
              itemBuilder: (_, i) => TTListRow(title: Text('$i')),
            ),
          ],
        ),
        locale: kArabic,
        textScale: textScale,
        size: TestSizes.smallPhone,
        scaffold: false,
      );
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
      await tester.pumpAndSettle();
      expectNoLayoutErrors(tester);
      return tester.renderObject<RenderParagraph>(
        find
            .descendant(
              of: find.text(title).first,
              matching: find.byType(RichText),
            )
            .first,
      );
    }

    double sizeOf(RenderParagraph text) =>
        text.textScaler.scale(text.text.style!.fontSize!);

    for (final title in ['المهام', 'الإعدادات', 'مساحة العمل']) {
      testWidgets('is whole in Arabic at 200% on 360 dp: $title', (
        tester,
      ) async {
        final text = await collapsed(tester, title);
        expect(text.didExceedMaxLines, isFalse);
        expect(
          sizeOf(text),
          greaterThanOrEqualTo(
            tester.element(find.text(title).first).type.heading.fontSize!,
          ),
        );
      });
    }

    testWidgets('keeps its size where it fits', (tester) async {
      for (final scale in [1.0, 2.0]) {
        final text = await collapsed(
          tester,
          'المهام',
          textScale: scale,
          actions: 1,
        );
        final title = tester.element(find.text('المهام').first).type.title;
        expect(sizeOf(text), title.fontSize! * scale);
      }
    });
  });

  testWidgets('a quiet small bar steps back', (tester) async {
    await tester.pumpApp(
      const Scaffold(appBar: TTTopBar.small(title: 'Studio', quiet: true)),
      scaffold: false,
    );
    final style = tester.widget<Text>(find.text('Studio')).style!;
    expect(
      style.fontSize,
      tester.element(find.text('Studio')).type.label.fontSize,
    );
    expect(style.color, AppColors.light.textSecondary);
  });

  for (final locale in [kEnglish, kArabic]) {
    testWidgets('a reading bar lines up with the reading page: $locale', (
      tester,
    ) async {
      for (final size in [
        TestSizes.phone,
        TestSizes.tablet,
        TestSizes.desktop,
      ]) {
        for (final withIcons in [false, true]) {
          final button = TTIconButton(
            icon: AppIcons.close,
            label: 'Close',
            onPressed: () {},
          );
          await tester.pumpApp(
            Scaffold(
              appBar: TTTopBar.small(
                title: 'T',
                reading: true,
                leading: withIcons ? button : null,
                actions: [if (withIcons) button],
              ),
              body: const TTPage(
                reading: true,
                child: SizedBox(key: Key('column'), height: 10),
              ),
            ),
            locale: locale,
            size: size,
            scaffold: false,
          );
          final column = tester.getRect(find.byKey(const Key('column')));
          final start = locale == kArabic ? column.right : column.left;
          final end = locale == kArabic ? column.left : column.right;
          double startOf(Finder f) => locale == kArabic
              ? tester.getTopRight(f).dx
              : tester.getTopLeft(f).dx;
          double endOf(Finder f) => locale == kArabic
              ? tester.getTopLeft(f).dx
              : tester.getTopRight(f).dx;
          if (withIcons) {
            final icons = find.byIcon(AppIcons.close);
            expect(startOf(icons.first), start);
            expect(endOf(icons.last), end);
          } else {
            expect(startOf(find.text('T')), start);
          }
        }
      }
    });
  }
  for (final locale in [kEnglish, kArabic]) {
    for (final width in [360.0, 600.0, 840.0, 1200.0]) {
      testWidgets('the last action ends on the column: $locale, $width dp', (
        tester,
      ) async {
        final save = locale == kArabic ? 'حفظ' : 'Save';
        final box = find.descendant(
          of: find.byType(TTButton),
          matching: find.byType(Material),
        );
        final cases = <(Widget, Finder)>[
          (
            TTIconButton(
              icon: AppIcons.search,
              label: 'Find',
              onPressed: () {},
            ),
            find.byIcon(AppIcons.search),
          ),
          (
            TTMenuButton(
              label: 'More',
              items: const [TTMenuItem(value: 1, label: 'One')],
              onSelected: (_) {},
            ),
            find.descendant(
              of: find.byType(TTMenuButton<int>),
              matching: find.byType(Icon),
            ),
          ),
          for (final size in TTButtonSize.values)
            for (final variant in TTButtonVariant.values)
              (
                TTButton(
                  label: save,
                  size: size,
                  variant: variant,
                  onPressed: () {},
                ),
                // Without a box of its own, the label is the edge one sees.
                variant == TTButtonVariant.ghost ? find.text(save) : box,
              ),
        ];
        for (final (action, edge) in cases) {
          await tester.pumpApp(
            Scaffold(
              appBar: TTTopBar.small(
                title: 'T',
                reading: true,
                actions: [action],
              ),
              body: const TTPage(
                reading: true,
                child: SizedBox(key: Key('column'), height: 10),
              ),
            ),
            locale: locale,
            size: Size(width, 800),
            scaffold: false,
          );
          expectNoLayoutErrors(tester);
          final column = tester.getRect(find.byKey(const Key('column')));
          final seen = tester.getRect(edge);
          expect(
            locale == kArabic ? seen.left : seen.right,
            moreOrLessEquals(locale == kArabic ? column.left : column.right),
            reason: '$action',
          );
        }
      });
    }
  }
}
