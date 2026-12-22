import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_select.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

List<TTOption<int>> _people(int count, {bool arabic = false}) => [
  for (var i = 1; i <= count; i++)
    TTOption(
      value: i,
      label: arabic ? 'عبد الرحمن الشمري $i' : 'Person $i',
      subtitle: i.isEven ? (arabic ? 'مدير المشروع' : 'Project lead') : null,
      leading: const Icon(AppIcons.user, size: AppIconSizes.lg),
    ),
];

/// Holds the value, as a screen would, and records every change.
class _Host extends StatefulWidget {
  const _Host({
    required this.options,
    this.initial,
    this.allowNone = false,
    this.arabic = false,
    this.changes,
    this.alignment = Alignment.topCenter,
  });

  final List<TTOption<int>> options;
  final int? initial;
  final bool allowNone;
  final bool arabic;
  final List<int?>? changes;
  final Alignment alignment;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late int? _value = widget.initial;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpace.x5),
    child: Align(
      alignment: widget.alignment,
      child: TTSelect<int>(
        label: widget.arabic ? 'المسؤول عن المهمة' : 'Assignee',
        placeholder: widget.arabic ? 'اختر شخصًا' : 'Choose a person',
        options: widget.options,
        value: _value,
        allowNone: widget.allowNone,
        noneLabel: widget.arabic ? 'أي شخص' : 'Anyone',
        onChanged: (value) {
          widget.changes?.add(value);
          setState(() => _value = value);
        },
      ),
    ),
  );
}

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byType(TTFieldTrigger));
  await tester.pumpAndSettle();
}

Finder _row(String label) => find.widgetWithText(TTOptionRow, label);

void main() {
  for (final m in kThemeMatrix) {
    for (final (name, size) in [
      ('sheet', TestSizes.phone),
      ('popover', TestSizes.tablet),
    ]) {
      testWidgets('renders closed and open as a $name, ${m.name}', (
        tester,
      ) async {
        final arabic = m.locale == kArabic;
        await tester.pumpApp(
          _Host(
            options: _people(9, arabic: arabic),
            initial: 2,
            allowNone: true,
            arabic: arabic,
          ),
          locale: m.locale,
          brightness: m.brightness,
          size: size,
        );
        await expectMeetsA11yGuidelines(tester);
        await _open(tester);
        expectNoLayoutErrors(tester);
        expect(
          find.byType(BottomSheet),
          name == 'sheet' ? findsOneWidget : findsNothing,
        );
        await expectMeetsA11yGuidelines(tester);
      });
    }
  }

  testWidgets('survives Arabic at 200%, as a sheet and with a keyboard', (
    tester,
  ) async {
    await tester.pumpApp(
      _Host(
        options: _people(12, arabic: true),
        initial: 1,
        allowNone: true,
        arabic: true,
      ),
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
    );
    await _open(tester);
    expectNoLayoutErrors(tester);
    await expectMeetsA11yGuidelines(tester);

    tester.view.viewInsets = const FakeViewPadding(bottom: 480);
    await tester.pumpAndSettle();
    expectNoLayoutErrors(tester);
  });

  testWidgets('survives Arabic at 200% as a popover', (tester) async {
    await tester.pumpApp(
      _Host(options: _people(12, arabic: true), arabic: true),
      locale: kArabic,
      textScale: 2,
      size: const Size(600, 500),
    );
    await _open(tester);
    expect(find.byType(BottomSheet), findsNothing);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expectNoLayoutErrors(tester);
  });

  testWidgets('is a button named by its label, with a value', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(_Host(options: _people(3), initial: 1));
    expect(
      tester.getSemantics(find.text('Person 1')),
      isSemantics(
        label: 'Assignee',
        value: 'Person 1',
        isButton: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  for (final (name, size) in [
    ('sheet', TestSizes.phone),
    ('popover', TestSizes.tablet),
  ]) {
    testWidgets('picks, clears and dismisses in a $name', (tester) async {
      final handle = tester.ensureSemantics();
      final changes = <int?>[];
      await tester.pumpApp(
        _Host(options: _people(3), allowNone: true, changes: changes),
        size: size,
      );
      expect(find.text('Anyone'), findsOneWidget);

      await _open(tester);
      await tester.tap(_row('Person 2'));
      await tester.pumpAndSettle();
      expect(changes, [2]);
      expect(find.text('Person 2'), findsOneWidget);

      await _open(tester);
      expect(
        find.descendant(
          of: _row('Person 2'),
          matching: find.byIcon(AppIcons.check),
        ),
        findsOneWidget,
      );
      expect(find.byIcon(AppIcons.check), findsOneWidget);
      expect(
        tester.getSemantics(
          find.descendant(
            of: _row('Person 2'),
            matching: find.text('Person 2'),
          ),
        ),
        isSemantics(isButton: true, isSelected: true),
      );

      // Dismissing is not the same as choosing nobody.
      await tester.tapAt(Offset(size.width / 2, size.height > 1000 ? 1170 : 5));
      await tester.pumpAndSettle();
      expect(find.byType(TTOptionRow), findsNothing);
      expect(changes, [2]);

      await _open(tester);
      await tester.tap(_row('Anyone'));
      await tester.pumpAndSettle();
      expect(changes, [2, null]);
      handle.dispose();
    });
  }

  testWidgets('escape closes the popover', (tester) async {
    await tester.pumpApp(_Host(options: _people(9)), size: TestSizes.desktop);
    await _open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(TTOptionRow), findsNothing);
  });

  testWidgets('searches only past seven options', (tester) async {
    await tester.pumpApp(_Host(options: _people(7)), size: TestSizes.phone);
    await _open(tester);
    expect(find.byType(TextField), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpApp(
      _Host(options: _people(8), allowNone: true),
      size: TestSizes.phone,
    );
    await _open(tester);
    await tester.enterText(find.byType(TextField), 'person 8');
    await tester.pumpAndSettle();
    expect(find.byType(TTOptionRow), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'LEAD');
    await tester.pumpAndSettle();
    expect(find.byType(TTOptionRow), findsNWidgets(4));

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No results'), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    expect(find.text('No results'), findsNothing);
    expect(_row('Anyone'), findsOneWidget);
  });

  for (final locale in [kEnglish, kArabic]) {
    testWidgets('the popover hangs from the field, ${locale.languageCode}', (
      tester,
    ) async {
      await tester.pumpApp(
        _Host(options: _people(3)),
        locale: locale,
        size: TestSizes.tablet,
      );
      await _open(tester);
      final field = tester.getRect(find.byType(TTFieldTrigger));
      final list = tester.getRect(find.byType(TTPickerBody));
      expect(list.top, greaterThan(field.bottom));
      expect(list.width, 400);
      if (locale == kArabic) {
        expect(list.right, field.right);
      } else {
        expect(list.left, field.left);
      }
    });
  }

  testWidgets('the popover opens upwards at the bottom of the window', (
    tester,
  ) async {
    await tester.pumpApp(
      _Host(options: _people(3), alignment: Alignment.bottomCenter),
      size: TestSizes.tablet,
    );
    await _open(tester);
    expect(
      tester.getRect(find.byType(TTPickerBody)).bottom,
      lessThan(tester.getRect(find.byType(TTFieldTrigger)).top),
    );
  });

  testWidgets('shows an error, and does nothing when disabled', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(
      TTSelect<int>(
        label: 'Assignee',
        placeholder: 'Choose a person',
        options: _people(3),
        value: null,
        onChanged: null,
        errorText: 'Choose who does this',
      ),
    );
    expect(
      tester.getSemantics(find.text('Choose who does this')),
      isSemantics(isLiveRegion: true),
    );
    expect(
      tester.getSemantics(find.text('Choose a person')),
      isSemantics(label: 'Assignee', isButton: true, isEnabled: false),
    );
    await _open(tester);
    expect(find.byType(TTOptionRow), findsNothing);
    handle.dispose();
  });

  testWidgets('a form can move the focus to it', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    final changes = <int?>[];
    await tester.pumpApp(
      TTSelect<int>(
        label: 'Assignee',
        options: _people(2),
        value: null,
        onChanged: changes.add,
        focusNode: focus,
      ),
      size: TestSizes.phone,
    );
    focus.requestFocus();
    await tester.pump();
    expect(focus.hasPrimaryFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Person 2'));
    await tester.pumpAndSettle();
    expect(changes, [2]);
  });
}
