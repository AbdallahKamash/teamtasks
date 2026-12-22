import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

void main() {
  for (final c in kThemeMatrix) {
    testWidgets('renders: ${c.name}', (tester) async {
      await tester.pumpApp(
        const Column(
          children: [
            TTAvatar(name: 'Lina Haddad'),
            TTAvatar(name: 'محمد العلي', size: 24),
            TTAvatar(name: '', size: 48),
          ],
        ),
        locale: c.locale,
        brightness: c.brightness,
        textScale: 2,
      );
      expectNoLayoutErrors(tester);
    });
  }

  test('initials take the first letter of up to two words', () {
    expect(Monogram.initials('omar'), 'O');
    expect(Monogram.initials('  lina   al haddad '), 'L\u200CA');
    expect(Monogram.initials('محمد العلي'), 'م\u200Cا');
    expect(Monogram.initials('\u200Fسارة'), 'س');
    expect(Monogram.initials('👩‍🚀 Nour'), '👩‍🚀\u200CN');
    expect(Monogram.initials('Lina Haddad', words: 1), 'L');
    expect(Monogram.initials('   '), '');
  });

  testWidgets('is neutral, with ink initials', (tester) async {
    await tester.pumpApp(const TTAvatar(name: 'Lina'));
    final circle = tester.widget<ColoredBox>(
      find.descendant(
        of: find.byType(TTAvatar),
        matching: find.byType(ColoredBox),
      ),
    );
    expect(circle.color, AppColors.light.surfaceSunken);
    expect(
      tester.widget<Text>(find.text('L')).style!.color,
      AppColors.light.textPrimary,
    );
  });

  testWidgets('shows initials when the picture is missing or fails', (
    tester,
  ) async {
    for (final url in [null, '', 'not a url', 'https://example.com/a.png']) {
      await tester.pumpApp(TTAvatar(name: 'Lina', imageUrl: url));
      // The test HTTP client answers every request with an error.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();
      expect(find.text('L'), findsOneWidget, reason: '$url');
      expectNoLayoutErrors(tester);
    }
  });

  testWidgets('is announced by name', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(const TTAvatar(name: 'Lina Haddad'));
    expect(find.bySemanticsLabel('Lina Haddad'), findsOneWidget);
    await tester.pumpApp(const TTAvatar(name: ' '));
    expect(find.bySemanticsLabel('Avatar'), findsOneWidget);
    handle.dispose();
  });
}
