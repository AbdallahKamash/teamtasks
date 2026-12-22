import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_date_field.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_select.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

final _now = DateTime(2026, 3, 27, 15, 30);

Widget _field({
  DateTime? value,
  ValueChanged<DateTime?>? onChanged,
  DateTime? firstDate,
  DateTime? lastDate,
  String label = 'Due date',
  String? errorText,
  bool enabled = true,
}) => Padding(
  padding: const EdgeInsets.all(AppSpace.x5),
  child: TTDateField(
    label: label,
    value: value,
    onChanged: enabled ? onChanged ?? (_) {} : null,
    firstDate: firstDate,
    lastDate: lastDate,
    errorText: errorText,
    clock: () => _now,
  ),
);

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byType(TTTappable));
  await tester.pumpAndSettle();
}

Finder _row(String label) => find.widgetWithText(TTOptionRow, label);

void main() {
  for (final m in kThemeMatrix) {
    for (final size in [TestSizes.phone, TestSizes.tablet]) {
      testWidgets('renders closed and open, ${m.name}, ${size.width}', (
        tester,
      ) async {
        await tester.pumpApp(
          _field(
            label: m.locale == kArabic ? 'تاريخ الاستحقاق' : 'Due date',
            value: DateTime(2026, 3, 28),
            firstDate: _now,
            lastDate: DateTime(2026, 3, 30),
          ),
          locale: m.locale,
          brightness: m.brightness,
          size: size,
        );
        await expectMeetsA11yGuidelines(tester);
        await _open(tester);
        expectNoLayoutErrors(tester);
        await expectMeetsA11yGuidelines(tester);
      });
    }
  }

  testWidgets('survives Arabic at 200% on a small phone', (tester) async {
    await tester.pumpApp(
      _field(
        label: 'تاريخ الاستحقاق',
        value: DateTime(2026, 9, 30),
        errorText: 'اختر تاريخًا بعد اليوم حتى يتمكن الفريق من إنجاز المهمة',
      ),
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
    );
    expectNoLayoutErrors(tester);
    await _open(tester);
    expectNoLayoutErrors(tester);
    await expectMeetsA11yGuidelines(tester);
    await tester.scrollUntilVisible(
      _row('اختر تاريخًا…'),
      80,
      scrollable: find.descendant(
        of: find.byType(TTPickerBody),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(_row('اختر تاريخًا…'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    expectNoLayoutErrors(tester);
  });

  testWidgets('formats the date for the locale, with Western digits', (
    tester,
  ) async {
    await tester.pumpApp(_field(value: DateTime(2026, 3, 28)));
    expect(find.text('Sat, Mar 28, 2026'), findsOneWidget);
    await tester.pumpApp(_field(value: DateTime(2026, 3, 28)), locale: kArabic);
    expect(find.textContaining('مارس'), findsOneWidget);
    expect(find.textContaining('28'), findsOneWidget);
    await tester.pumpApp(_field());
    expect(find.text('No date'), findsOneWidget);
  });

  testWidgets('quick choices report local midnights across a clock change', (
    tester,
  ) async {
    for (final (label, expected) in [
      ('Today', DateTime(2026, 3, 27)),
      ('Tomorrow', DateTime(2026, 3, 28)),
      ('Next week', DateTime(2026, 4, 3)),
      ('No date', null),
    ]) {
      final changes = <DateTime?>[];
      await tester.pumpApp(
        _field(value: DateTime(2026, 5), onChanged: changes.add),
        size: TestSizes.phone,
      );
      await _open(tester);
      await tester.tap(_row(label));
      await tester.pumpAndSettle();
      expect(changes, [expected], reason: label);
    }
  });

  testWidgets('dismissing changes nothing', (tester) async {
    final changes = <DateTime?>[];
    await tester.pumpApp(
      _field(value: DateTime(2026, 5), onChanged: changes.add),
      size: TestSizes.phone,
    );
    await _open(tester);
    await tester.tapAt(const Offset(200, 5));
    await tester.pumpAndSettle();
    expect(find.byType(TTOptionRow), findsNothing);
    expect(changes, isEmpty);

    await _open(tester);
    await tester.tap(_row('Pick a date…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
  });

  testWidgets('picks any day in the platform picker', (tester) async {
    final changes = <DateTime?>[];
    await tester.pumpApp(
      // Outside the range on purpose: the picker must still open.
      _field(value: DateTime(2020), firstDate: _now, onChanged: changes.add),
      size: TestSizes.phone,
    );
    await _open(tester);
    await tester.tap(_row('Pick a date…'));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('30'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(changes, [DateTime(2026, 3, 30)]);
  });

  testWidgets('marks the current choice and disables days out of range', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(
      _field(
        value: DateTime(2026, 3, 28, 18),
        firstDate: DateTime(2026, 3, 28),
        lastDate: DateTime(2026, 3, 31),
      ),
      size: TestSizes.phone,
    );
    await _open(tester);
    expect(
      tester.getSemantics(find.text('Tomorrow')),
      isSemantics(isSelected: true, isEnabled: true),
    );
    for (final label in ['Today', 'Next week']) {
      expect(
        tester.getSemantics(find.text(label)),
        isSemantics(isSelected: false, isEnabled: false),
        reason: label,
      );
    }
    handle.dispose();
  });

  testWidgets('is a button with a value, and can be disabled', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(_field(value: DateTime(2026, 3, 28), enabled: false));
    expect(
      tester.getSemantics(find.text('Sat, Mar 28, 2026')),
      isSemantics(
        label: 'Due date',
        value: 'Sat, Mar 28, 2026',
        isButton: true,
        isEnabled: false,
      ),
    );
    await _open(tester);
    expect(find.byType(TTOptionRow), findsNothing);
    handle.dispose();
  });
}
