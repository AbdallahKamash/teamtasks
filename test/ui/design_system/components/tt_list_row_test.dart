import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

void main() {
  Widget list(Locale locale) {
    String s(String en, String ar) => locale == kArabic ? ar : en;
    return ListView(
      children: [
        TTListRow(
          leading: const Icon(AppIcons.clock, size: AppIconSizes.sm),
          title: Text(
            s(
              'Send the monthly inventory to the warehouse for signature',
              'إرسال الجرد الشهري إلى المستودع وانتظار توقيعهم عليه',
            ),
          ),
          subtitle: Text(s('Sara Haddad', 'سارة حداد')),
          meta: Text(s('12 Dec', '12 ديسمبر')),
          trailing: TTIconButton(
            icon: AppIcons.more,
            label: s('More', 'المزيد'),
            onPressed: () {},
          ),
          onTap: () {},
        ),
        TTListRow(title: Text(s('Lobby', 'المدخل')), onTap: () {}),
        TTListRow(
          title: Text(s('Selected', 'محدد')),
          selected: true,
          onTap: () {},
        ),
      ],
    );
  }

  for (final c in kThemeMatrix) {
    testWidgets('lays out and meets the guidelines: ${c.name}', (tester) async {
      await tester.pumpApp(
        list(c.locale),
        locale: c.locale,
        brightness: c.brightness,
        size: TestSizes.phone,
      );
      expectNoLayoutErrors(tester);
      await expectMeetsA11yGuidelines(tester);
    });
  }

  testWidgets('Arabic at 200% on a small phone does not overflow', (
    tester,
  ) async {
    await tester.pumpApp(
      list(kArabic),
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
    );
    expectNoLayoutErrors(tester);
  });

  testWidgets('is 56 dp with one line, 72 with a subtitle, 48 when dense', (
    tester,
  ) async {
    await tester.pumpApp(
      ListView(
        children: const [
          TTListRow(key: Key('one'), title: Text('One')),
          TTListRow(key: Key('two'), title: Text('Two'), subtitle: Text('Sub')),
          TTListRow(key: Key('dense'), title: Text('Dense'), dense: true),
        ],
      ),
    );
    double height(String key) => tester.getSize(find.byKey(Key(key))).height;
    expect(height('one'), 56);
    expect(height('two'), 72);
    expect(height('dense'), 48);
  });

  testWidgets('starts on the page margin in both directions', (tester) async {
    await tester.pumpApp(
      const TTListRow(title: Text('Lobby')),
      size: TestSizes.phone,
    );
    expect(tester.getTopLeft(find.text('Lobby')).dx, AppSpace.x5);

    await tester.pumpApp(
      const TTListRow(title: Text('المدخل')),
      locale: kArabic,
      size: TestSizes.phone,
    );
    expect(
      tester.getTopRight(find.text('المدخل')).dx,
      TestSizes.phone.width - AppSpace.x5,
    );
  });

  testWidgets('is one button node; the trailing button keeps its own', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final log = <String>[];
    await tester.pumpApp(
      TTListRow(
        title: const Text('Lobby lights'),
        subtitle: const Text('Sara'),
        selected: true,
        onTap: () => log.add('row'),
        onLongPress: () => log.add('long'),
        trailing: TTIconButton(
          icon: AppIcons.more,
          label: 'More',
          onPressed: () => log.add('more'),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.text('Lobby lights')),
      matchesSemantics(
        label: 'Lobby lights\nSara',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        isFocusable: true,
        hasTapAction: true,
        hasLongPressAction: true,
        hasFocusAction: true,
      ),
    );
    expect(find.semantics.byLabel('More'), findsOne);

    await tester.tap(find.text('Lobby lights'));
    await tester.longPress(find.text('Lobby lights'));
    await tester.tap(find.byType(TTIconButton));
    expect(log, ['row', 'long', 'more']);
    handle.dispose();
  });

  testWidgets('semanticLabel replaces the visible text', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(
      TTListRow(
        title: const Text('Lobby'),
        meta: const Text('4'),
        semanticLabel: 'Lobby, four tasks',
        onTap: () {},
      ),
    );
    expect(find.semantics.byLabel('Lobby, four tasks'), findsOne);
    expect(find.semantics.byLabel(RegExp('^4')), findsNothing);
    handle.dispose();
  });
}
