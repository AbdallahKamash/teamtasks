import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_checkbox.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/motion.dart';
import '../../../helpers/pump_app.dart';

Widget _control({
  required bool on,
  required String label,
  String? subtitle,
  ValueChanged<bool>? onChanged,
}) => TTCheckbox(
  value: on,
  label: label,
  subtitle: subtitle,
  onChanged: onChanged,
);

Widget _gallery({required bool arabic}) {
  final label = arabic
      ? 'أرسل لي إشعارًا عند اعتماد المهمة'
      : 'Notify me when a task is approved';
  final subtitle = arabic
      ? 'تصلك الإشعارات على هذا الجهاز فقط'
      : 'Only on this device';
  return Column(
    children: [
      _control(on: true, label: label, subtitle: subtitle, onChanged: (_) {}),
      _control(on: false, label: label, onChanged: (_) {}),
      _control(on: true, label: label),
      _control(on: false, label: label, subtitle: subtitle),
    ],
  );
}

void main() {
  for (final m in kThemeMatrix) {
    testWidgets('renders its states, ${m.name}', (tester) async {
      await tester.pumpApp(
        _gallery(arabic: m.locale == kArabic),
        locale: m.locale,
        brightness: m.brightness,
        size: TestSizes.phone,
      );
      expectNoLayoutErrors(tester);
      await expectMeetsA11yGuidelines(tester);
    });
  }

  testWidgets('survives Arabic at 200% on a small phone', (tester) async {
    await tester.pumpApp(
      _gallery(arabic: true),
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
    );
    expectNoLayoutErrors(tester);
    await expectMeetsA11yGuidelines(tester);
  });

  testWidgets('the whole row toggles and is one node', (tester) async {
    final handle = tester.ensureSemantics();
    Object? changed;
    await tester.pumpApp(
      Align(
        alignment: Alignment.topCenter,
        child: _control(
          on: false,
          label: 'Label',
          subtitle: 'More',
          onChanged: (v) => changed = v,
        ),
      ),
    );
    final row = tester.getRect(find.byType(TTCheckbox));
    expect(row.width, 800);
    expect(row.height, greaterThanOrEqualTo(48));
    await tester.tapAt(row.centerRight - const Offset(2, 0));
    expect(changed, isTrue);
    expect(
      tester.getSemantics(find.text('Label')),
      isSemantics(
        label: 'Label\nMore',
        hasCheckedState: true,
        isChecked: false,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('on is ink, and disabled ignores taps', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(_control(on: true, label: 'Label', onChanged: (_) {}));
    final fills = tester
        .widgetList<AnimatedContainer>(
          find.descendant(
            of: find.byType(TTCheckbox),
            matching: find.byType(AnimatedContainer),
          ),
        )
        .map((c) => (c.decoration! as BoxDecoration).color);
    expect(fills, contains(AppColors.light.textPrimary));

    await tester.pumpApp(_control(on: true, label: 'Label'));
    expect(
      tester.getSemantics(find.text('Label')),
      isSemantics(
        label: 'Label',
        isChecked: true,
        isEnabled: false,
        hasTapAction: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('the check mark is drawn in, except on the first build', (
    tester,
  ) async {
    Widget box(bool on) => TTCheckbox(value: on, onChanged: (_) {}, label: 'A');
    double drawn() {
      final clip = tester.widget<ClipRect>(
        find.ancestor(
          of: find.byIcon(AppIcons.check),
          matching: find.byType(ClipRect),
        ),
      );
      return clip.clipper!.getClip(const Size.square(1)).width;
    }

    final change = await pumpChanging(tester, true, box);
    expect(drawn(), 1);
    change(false);
    await tester.pumpAndSettle();
    expect(find.byIcon(AppIcons.check), findsNothing);
    change(true);
    await tester.pump();
    expect(drawn(), 0);
    await tester.pump(AppMotion.fast ~/ 2);
    expect(drawn(), inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(drawn(), 1);
  });
}
