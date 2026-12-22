import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_menu.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

void main() {
  Widget menu(Locale locale, ValueChanged<String> onSelected) {
    String s(String en, String ar) => locale == kArabic ? ar : en;
    return Align(
      alignment: AlignmentDirectional.topEnd,
      child: TTMenuButton<String>(
        onSelected: onSelected,
        items: [
          TTMenuItem(
            value: 'edit',
            label: s('Edit', 'تعديل'),
            icon: AppIcons.edit,
          ),
          TTMenuItem(value: 'link', label: s('Copy', 'نسخ'), enabled: false),
          TTMenuItem(
            value: 'delete',
            label: s('Delete', 'حذف'),
            icon: AppIcons.delete,
            destructive: true,
          ),
        ],
      ),
    );
  }

  Future<List<String>> open(
    WidgetTester tester, {
    Locale locale = kEnglish,
    Brightness brightness = Brightness.light,
    double textScale = 1,
    Size size = TestSizes.phone,
  }) async {
    final chosen = <String>[];
    await tester.pumpApp(
      menu(locale, chosen.add),
      locale: locale,
      brightness: brightness,
      textScale: textScale,
      size: size,
    );
    await tester.tap(find.byType(TTMenuButton<String>));
    await tester.pumpAndSettle();
    return chosen;
  }

  for (final c in kThemeMatrix) {
    for (final size in [TestSizes.phone, TestSizes.desktop]) {
      testWidgets('lays out and meets the guidelines at ${size.width}: '
          '${c.name}', (tester) async {
        await open(
          tester,
          locale: c.locale,
          brightness: c.brightness,
          size: size,
        );
        expectNoLayoutErrors(tester);
        await expectMeetsA11yGuidelines(tester);
      });
    }
  }

  testWidgets('Arabic at 200% on a small phone does not overflow', (
    tester,
  ) async {
    await open(
      tester,
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
    );
    expectNoLayoutErrors(tester);
  });

  testWidgets('is a sheet on compact widths and a popup on wider ones', (
    tester,
  ) async {
    await open(tester);
    expect(find.byType(BottomSheet), findsOne);
    expect(find.byType(TTListRow), findsNWidgets(3));

    await tester.pumpWidget(const SizedBox());
    await open(tester, size: TestSizes.desktop);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(PopupMenuItem<String>), findsNWidgets(3));
    // Opened by a button at the end edge, it stays on screen under it.
    final item = tester.getRect(find.byType(PopupMenuItem<String>).first);
    expect(item.right, greaterThan(TestSizes.desktop.width / 2));
    expect(item.right, lessThanOrEqualTo(TestSizes.desktop.width));
  });

  testWidgets('returns the choice; a disabled item does nothing', (
    tester,
  ) async {
    for (final size in [TestSizes.phone, TestSizes.desktop]) {
      final chosen = await open(tester, size: size);
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(chosen, isEmpty);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(chosen, ['delete']);
      expect(find.text('Delete'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a destructive item is drawn in signal text', (tester) async {
    await open(tester);
    expect(
      tester.widget<Text>(find.text('Delete')).style!.color,
      AppColors.light.signalText,
    );
  });

  for (final locale in [kEnglish, kArabic]) {
    for (final size in [TestSizes.phone, TestSizes.desktop]) {
      testWidgets('checks the selected item at the end edge: $locale, '
          '${size.width}', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpApp(
          TTMenuButton<int>(
            onSelected: (_) {},
            items: const [
              TTMenuItem(value: 1, label: 'Due'),
              TTMenuItem(value: 2, label: 'New', selected: true),
              TTMenuItem(value: 3, label: 'A much longer title'),
            ],
          ),
          locale: locale,
          size: size,
        );
        await tester.tap(find.byType(TTMenuButton<int>));
        await tester.pumpAndSettle();
        final rtl = locale == kArabic;
        double start(Finder f) =>
            rtl ? tester.getTopRight(f).dx : tester.getTopLeft(f).dx;
        double end(Finder f) =>
            rtl ? tester.getTopLeft(f).dx : tester.getTopRight(f).dx;

        expect(start(find.text('New')), start(find.text('Due')));
        final check = find.byIcon(AppIcons.check);
        expect(check, findsOne);
        final item = size == TestSizes.phone
            ? find.widgetWithText(TTListRow, 'New')
            : find.widgetWithText(PopupMenuItem<int>, 'New');
        final margin = size == TestSizes.phone ? AppSpace.x5 : AppSpace.x4;
        expect((end(item) - end(check)).abs(), margin);

        expect(
          tester.getSemantics(find.text('New')),
          isSemantics(label: 'New', isSelected: true, hasTapAction: true),
        );
        expect(
          tester.getSemantics(find.text('Due')),
          isNot(isSemantics(isSelected: true)),
        );
        await tester.tap(find.text('New'));
        handle.dispose();
      });
    }
  }
}
