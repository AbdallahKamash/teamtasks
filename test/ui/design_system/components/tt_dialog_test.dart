import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

void main() {
  Future<List<bool>> ask(
    WidgetTester tester, {
    Locale locale = kEnglish,
    Brightness brightness = Brightness.light,
    double textScale = 1,
    Size size = TestSizes.phone,
    String? typeToConfirm,
    bool destructive = false,
  }) async {
    String s(String en, String ar) => locale == kArabic ? ar : en;
    final answers = <bool>[];
    await tester.pumpApp(
      Builder(
        builder: (context) => TTButton(
          label: s('Open', 'افتح'),
          onPressed: () async => answers.add(
            await showTTConfirm(
              context,
              title: s('Delete workspace', 'حذف مساحة العمل'),
              message: s('Every task is deleted.', 'ستُحذف كل المهام.'),
              confirmLabel: s('Delete', 'حذف'),
              destructive: destructive,
              typeToConfirm: typeToConfirm,
            ),
          ),
        ),
      ),
      locale: locale,
      brightness: brightness,
      textScale: textScale,
      size: size,
    );
    await tester.tap(find.byType(TTButton));
    await tester.pumpAndSettle();
    return answers;
  }

  TTButton button(WidgetTester tester, String label) =>
      tester.widget(find.widgetWithText(TTButton, label));

  for (final c in kThemeMatrix) {
    for (final size in [TestSizes.phone, TestSizes.desktop]) {
      testWidgets('lays out and meets the guidelines at ${size.width}: '
          '${c.name}', (tester) async {
        await ask(
          tester,
          locale: c.locale,
          brightness: c.brightness,
          size: size,
          destructive: true,
        );
        expectNoLayoutErrors(tester);
        await expectMeetsA11yGuidelines(tester);
      });
    }
  }

  testWidgets('Arabic at 200% on a small phone does not overflow, even above '
      'the keyboard', (tester) async {
    await ask(
      tester,
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
      typeToConfirm: 'النور',
    );
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expectNoLayoutErrors(tester);
  });

  testWidgets('is a sheet on compact widths and a 440 dialog on wider ones', (
    tester,
  ) async {
    await ask(tester);
    expect(find.byType(BottomSheet), findsOne);
    expect(find.byType(Dialog), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await ask(tester, size: TestSizes.desktop);
    expect(find.byType(BottomSheet), findsNothing);
    final title = tester.getRect(find.text('Delete workspace'));
    expect(title.width, kTTDialogMaxWidth - 2 * AppSpace.x6);
    expect(title.center.dx, TestSizes.desktop.width / 2);
  });

  testWidgets('returns true when confirmed and false otherwise', (
    tester,
  ) async {
    for (final size in [TestSizes.phone, TestSizes.desktop]) {
      final ways = <(bool, Future<void> Function())>[
        (true, () => tester.tap(find.text('Delete'))),
        (false, () => tester.tap(find.text('Cancel'))),
        (false, () => tester.sendKeyEvent(LogicalKeyboardKey.escape)),
        (false, () => tester.tapAt(const Offset(5, 5))),
        (false, () => tester.binding.handlePopRoute()),
      ];
      for (final (expected, act) in ways) {
        final answers = await ask(tester, size: size);
        await act();
        await tester.pumpAndSettle();
        expect(answers, [expected]);
        await tester.pumpWidget(const SizedBox());
      }
    }
  });

  testWidgets('typeToConfirm gates the button and the keyboard action', (
    tester,
  ) async {
    final answers = await ask(tester, typeToConfirm: 'Al Noor');
    expect(find.textContaining('Al Noor'), findsOne);
    expect(button(tester, 'Delete').onPressed, isNull);

    await tester.enterText(find.byType(EditableText), 'al noor');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(button(tester, 'Delete').onPressed, isNull);
    expect(answers, isEmpty);

    await tester.enterText(find.byType(EditableText), 'Al Noor');
    await tester.pumpAndSettle();
    expect(button(tester, 'Delete').onPressed, isNotNull);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(answers, [true]);
  });

  testWidgets('only a destructive confirm uses the destructive button', (
    tester,
  ) async {
    await ask(tester);
    expect(button(tester, 'Delete').variant, TTButtonVariant.primary);
    await tester.pumpWidget(const SizedBox());
    await ask(tester, destructive: true);
    expect(button(tester, 'Delete').variant, TTButtonVariant.destructive);
  });

  testWidgets('showTTDialog shows its content and returns the popped value', (
    tester,
  ) async {
    for (final size in [TestSizes.phone, TestSizes.desktop]) {
      String? result;
      await tester.pumpApp(
        Builder(
          builder: (context) => TTButton(
            label: 'Open',
            onPressed: () async => result = await showTTDialog<String>(
              context,
              title: 'Reason',
              builder: (_) => const Text('Tell Sara why'),
              actions: (context, {required stacked}) => [
                TTButton(
                  label: 'Send',
                  expand: stacked,
                  onPressed: () => Navigator.pop(context, 'sent'),
                ),
              ],
            ),
          ),
        ),
        size: size,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Tell Sara why'), findsOne);
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      expect(result, 'sent');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
