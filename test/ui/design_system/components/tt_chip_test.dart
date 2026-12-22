import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_chip.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

Widget _chips({required bool arabic, int count = 6}) => TTChipRow(
  children: [
    for (var i = 0; i < count; i++)
      TTChip(
        label: arabic ? 'بانتظار المراجعة' : 'Waiting for review',
        icon: i.isEven ? AppIcons.clock : null,
        count: i == 1 ? 12 : null,
        selected: i < 2,
        onSelected: i == 2 ? null : (_) {},
      ),
  ],
);

void main() {
  for (final m in kThemeMatrix) {
    testWidgets('renders its states, ${m.name}', (tester) async {
      await tester.pumpApp(
        Wrap(
          children: [
            for (final selected in [true, false]) ...[
              TTChip(
                label: m.locale == kArabic ? 'متأخرة' : 'Overdue',
                icon: AppIcons.clock,
                count: 3,
                selected: selected,
                onSelected: (_) {},
              ),
              TTChip(label: 'Off', selected: selected, onSelected: null),
            ],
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

  testWidgets('survives Arabic at 200% on a small phone', (tester) async {
    await tester.pumpApp(
      Column(
        children: [
          _chips(arabic: true),
          TTChip(
            label: 'مشروع باسم طويل جدًا لا تتسع له الشاشة الصغيرة أبدًا',
            count: 1200,
            selected: false,
            onSelected: (_) {},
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

  testWidgets('looks 32 dp tall, takes taps in 48 dp and says its state', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    bool? next;
    await tester.pumpApp(
      Center(
        child: TTChip(
          label: 'Overdue',
          count: 3,
          selected: true,
          onSelected: (v) => next = v,
        ),
      ),
    );
    final surface = find
        .descendant(of: find.byType(TTChip), matching: find.byType(Material))
        .first;
    expect(tester.getSize(surface).height, 32);
    expect(tester.widget<Material>(surface).color, AppColors.light.textPrimary);
    final target = tester.getRect(find.byType(TTChip));
    expect(target.height, 48);
    await tester.tapAt(target.bottomCenter - const Offset(0, 1));
    expect(next, isFalse);
    expect(
      tester.getSemantics(find.byType(TextButton)),
      isSemantics(label: 'Overdue, 3', isButton: true, isSelected: true),
    );
    handle.dispose();
  });

  for (final locale in [kEnglish, kArabic]) {
    testWidgets('fades only where there is more, ${locale.languageCode}', (
      tester,
    ) async {
      await tester.pumpApp(
        _chips(arabic: locale == kArabic),
        locale: locale,
        size: TestSizes.phone,
      );
      TTChipRowState state() => tester.state(find.byType(TTChipRow));
      expect(state().fades, (start: false, end: true));

      final first = tester.getRect(find.byType(TTChip).first);
      final page = tester.getRect(find.byType(TTChipRow));
      expect(
        locale == kArabic ? page.right - first.right : first.left - page.left,
        AppSpace.x5,
      );

      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      position.jumpTo(position.maxScrollExtent / 2);
      await tester.pumpAndSettle();
      expect(state().fades, (start: true, end: true));
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(state().fades, (start: true, end: false));
    });
  }

  testWidgets('a row that fits does not fade', (tester) async {
    await tester.pumpApp(
      _chips(arabic: false, count: 1),
      size: TestSizes.phone,
    );
    expect(tester.state<TTChipRowState>(find.byType(TTChipRow)).fades, (
      start: false,
      end: false,
    ));
  });
}
