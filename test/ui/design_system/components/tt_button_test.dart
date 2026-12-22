import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

Finder _surface() => find
    .descendant(of: find.byType(TTButton), matching: find.byType(Material))
    .first;

void main() {
  for (final m in kThemeMatrix) {
    testWidgets('renders every variant and size, ${m.name}', (tester) async {
      await tester.pumpApp(
        Column(
          children: [
            for (final variant in TTButtonVariant.values)
              for (final size in TTButtonSize.values)
                TTButton(
                  label: m.locale == kArabic ? 'حفظ التغييرات' : 'Save changes',
                  icon: AppIcons.check,
                  variant: variant,
                  size: size,
                  onPressed: () {},
                ),
            const TTButton(label: 'Disabled', onPressed: null),
          ],
        ),
        locale: m.locale,
        brightness: m.brightness,
        size: TestSizes.phone,
      );
      expectNoLayoutErrors(tester);
      await expectMeetsA11yGuidelines(tester);
    });
  }

  testWidgets('sizes set the visual height and the target stays 48 dp', (
    tester,
  ) async {
    for (final (size, height) in [
      (TTButtonSize.sm, 36.0),
      (TTButtonSize.md, 44.0),
      (TTButtonSize.lg, 52.0),
    ]) {
      var taps = 0;
      await tester.pumpApp(
        Center(
          child: TTButton(label: 'Save', size: size, onPressed: () => taps++),
        ),
      );
      expect(tester.getSize(_surface()).height, height);
      final target = tester.getRect(find.byType(TTButton));
      expect(target.height, greaterThanOrEqualTo(48));
      await tester.tapAt(target.topCenter + const Offset(0, 1));
      expect(taps, 1);
    }
  });

  testWidgets('primary is ink on paper in both themes', (tester) async {
    for (final brightness in Brightness.values) {
      await tester.pumpApp(
        TTButton(label: 'Save', onPressed: () {}),
        brightness: brightness,
      );
      final colors = AppColors.of(brightness);
      expect(tester.widget<Material>(_surface()).color, colors.textPrimary);
      expect(
        tester
            .renderObject<RenderParagraph>(find.text('Save'))
            .text
            .style!
            .color,
        colors.canvas,
      );
    }
  });

  testWidgets('loading keeps the size, blocks taps and says so', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    Widget build({required bool loading}) => Center(
      child: TTButton(
        label: 'Send',
        icon: AppIcons.send,
        loading: loading,
        onPressed: () => taps++,
      ),
    );
    await tester.pumpApp(build(loading: false));
    final idle = tester.getRect(_surface());

    await tester.pumpApp(build(loading: true), settle: false);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.getRect(_surface()), idle);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(TTButton));
    expect(taps, 0);
    expect(
      tester.getSemantics(find.byType(TTButton)),
      isSemantics(
        label: 'Send',
        value: 'Loading',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
      ),
    );
    handle.dispose();
  });

  for (final (label, locale) in [
    ("I've verified — continue", kEnglish),
    ('تحققت من بريدي — متابعة', kArabic),
  ]) {
    for (final expand in [false, true]) {
      testWidgets('a long label wraps at 200% on 360 dp, loading or not '
          '($locale, expand: $expand)', (tester) async {
        Widget build({required bool loading}) => Padding(
          padding: const EdgeInsets.all(AppSpace.x5),
          child: Center(
            child: TTButton(
              label: label,
              icon: AppIcons.check,
              expand: expand,
              loading: loading,
              onPressed: () {},
            ),
          ),
        );
        Future<void> pump({required bool loading}) => tester.pumpApp(
          build(loading: loading),
          locale: locale,
          textScale: 2,
          size: TestSizes.smallPhone,
          settle: false,
        );
        await pump(loading: false);
        expectNoLayoutErrors(tester);
        final text = tester.renderObject<RenderParagraph>(find.text(label));
        expect(text.didExceedMaxLines, isFalse);
        final line = text.getFullHeightForCaret(const TextPosition(offset: 0));
        expect(text.size.height, greaterThan(line * 1.5));
        final idle = tester.getRect(_surface());
        expect(idle.height, greaterThan(text.size.height));
        if (expand) expect(idle.width, 320);
        final icon = tester.getRect(find.byIcon(AppIcons.check));
        final words = tester.getRect(find.text(label));
        expect(icon.center.dy, moreOrLessEquals(words.center.dy, epsilon: 1));
        expect(
          locale == kArabic ? icon.left - words.right : words.left - icon.right,
          moreOrLessEquals(AppSpace.x2),
        );
        await expectMeetsA11yGuidelines(tester);

        await pump(loading: true);
        expect(tester.getRect(_surface()), idle);
      });
    }
  }

  testWidgets('gives up after the second line', (tester) async {
    await tester.pumpApp(
      TTButton(label: 'word ' * 60, onPressed: () {}),
      size: TestSizes.smallPhone,
    );
    expectNoLayoutErrors(tester);
    expect(
      tester
          .renderObject<RenderParagraph>(find.textContaining('word'))
          .didExceedMaxLines,
      isTrue,
    );
  });

  testWidgets('exposes label, role and enabled state', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(
      TTButton(label: 'Save', semanticLabel: 'Save task', onPressed: () {}),
    );
    expect(
      tester.getSemantics(find.byType(TTButton)),
      isSemantics(
        label: 'Save task',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    await tester.pumpApp(const TTButton(label: 'Save', onPressed: null));
    expect(
      tester.getSemantics(find.byType(TTButton)),
      isSemantics(label: 'Save', isButton: true, isEnabled: false),
    );
    handle.dispose();
  });

  testWidgets('keyboard focus draws the ring without moving anything', (
    tester,
  ) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await tester.pumpApp(
      Center(
        child: TTButton(
          label: 'Save',
          variant: TTButtonVariant.secondary,
          onPressed: () {},
        ),
      ),
    );
    final before = tester.getRect(_surface());
    Finder ring() => find.byWidgetPredicate(
      (w) => w is CustomPaint && w.foregroundPainter is TTFocusRingPainter,
    );
    expect(ring(), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(ring(), findsOneWidget);
    expect(tester.getRect(_surface()), before);
  });

  testWidgets('taps give a selection haptic', (tester) async {
    final calls = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') calls.add(call.arguments);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpApp(TTButton(label: 'Save', onPressed: () {}));
    await tester.tap(find.byType(TTButton));
    expect(calls, ['HapticFeedbackType.selectionClick']);
  });

  testWidgets('survives Arabic at 200% on a small phone', (tester) async {
    await tester.pumpApp(
      Column(
        children: [
          for (final size in TTButtonSize.values)
            TTButton(
              label: 'إرسال المهمة إلى المدير لمراجعتها واعتمادها',
              icon: AppIcons.send,
              size: size,
              expand: size == TTButtonSize.lg,
              onPressed: () {},
            ),
        ],
      ),
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
    );
    expectNoLayoutErrors(tester);
    await expectMeetsA11yGuidelines(tester);
  });
}
