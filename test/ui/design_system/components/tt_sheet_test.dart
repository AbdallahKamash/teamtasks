import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_sheet.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

void main() {
  Future<void> open(
    WidgetTester tester, {
    WidgetBuilder? builder,
    Locale locale = kEnglish,
    Brightness brightness = Brightness.light,
    double textScale = 1,
    Size size = TestSizes.phone,
    bool expand = false,
    ValueChanged<Object?>? onClosed,
  }) async {
    await tester.pumpApp(
      Builder(
        builder: (context) => TTButton(
          label: locale == kArabic ? 'افتح' : 'Open',
          onPressed: () async {
            final result = await showTTSheet<String>(
              context,
              title: locale == kArabic ? 'إسناد المهمة إلى' : 'Assign to',
              expand: expand,
              builder:
                  builder ??
                  (context) => TTButton(
                    label: locale == kArabic ? 'سارة' : 'Sara',
                    onPressed: () => Navigator.pop(context, 'sara'),
                  ),
            );
            onClosed?.call(result);
          },
        ),
      ),
      locale: locale,
      brightness: brightness,
      textScale: textScale,
      size: size,
    );
    await tester.tap(find.byType(TTButton));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOne);
  }

  for (final c in kThemeMatrix) {
    testWidgets('lays out and meets the guidelines: ${c.name}', (tester) async {
      await open(tester, locale: c.locale, brightness: c.brightness);
      expectNoLayoutErrors(tester);
      await expectMeetsA11yGuidelines(tester);
    });
  }

  testWidgets('Arabic at 200% scrolls on a small phone', (tester) async {
    await open(
      tester,
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
      builder: (_) =>
          Column(children: [for (var i = 0; i < 30; i++) Text('خيار رقم $i')]),
    );
    expectNoLayoutErrors(tester);
    expect(find.byType(SingleChildScrollView), findsOne);
  });

  testWidgets('returns the value it was popped with', (tester) async {
    Object? result = 'open';
    await open(tester, onClosed: (value) => result = value);
    await tester.tap(find.text('Sara'));
    await tester.pumpAndSettle();
    expect(result, 'sara');
  });

  testWidgets('the close button, Escape and the scrim close it with null', (
    tester,
  ) async {
    final ways = <Future<void> Function()>[
      () => tester.tap(find.byType(TTIconButton)),
      () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
      () => tester.tapAt(const Offset(10, 10)),
      () => tester.binding.handlePopRoute(),
    ];
    for (final close in ways) {
      Object? result = 'open';
      await open(tester, onClosed: (value) => result = value);
      await close();
      await tester.pumpAndSettle();
      expect(result, isNull);
      expect(find.text('Assign to'), findsNothing);
    }
  });

  testWidgets('stays above the keyboard', (tester) async {
    await open(tester, builder: (_) => const TextField());
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.byType(TextField)).dy,
      lessThanOrEqualTo(TestSizes.phone.height - 300),
    );
    expectNoLayoutErrors(tester);
  });

  testWidgets('is at most 640 wide and centred on a wide screen', (
    tester,
  ) async {
    await open(tester, size: TestSizes.desktop);
    final sheet = tester.getRect(find.byType(BottomSheet));
    final title = tester.getRect(find.text('Assign to'));
    expect(sheet.center.dx, TestSizes.desktop.width / 2);
    expect(
      title.left,
      (TestSizes.desktop.width - kTTSheetMaxWidth) / 2 + AppSpace.x8,
    );
  });

  testWidgets('expand fills the height', (tester) async {
    await open(tester, expand: true);
    expect(tester.getTopLeft(find.byType(BottomSheet)).dy, 0);
  });

  testWidgets('Tab does not leave the sheet', (tester) async {
    await open(tester);
    for (var i = 0; i < 6; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        find.ancestor(
          of: find.byWidget(primaryFocus!.context!.widget),
          matching: find.byType(BottomSheet),
        ),
        findsOne,
      );
    }
  });
}
