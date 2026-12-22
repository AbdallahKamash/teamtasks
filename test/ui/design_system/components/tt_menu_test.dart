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
}
