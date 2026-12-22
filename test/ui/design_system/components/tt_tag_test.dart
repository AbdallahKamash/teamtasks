import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_tag.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

void main() {
  for (final c in kThemeMatrix) {
    testWidgets('every tone reads and fits at 200% text: ${c.name}', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        Column(
          children: [
            for (final tone in TTTagTone.values)
              TTTag(
                label: c.locale == kArabic
                    ? 'بانتظار موافقة مدير القسم'
                    : 'Waiting for the department manager',
                icon: AppIcons.clock,
                tone: tone,
              ),
          ],
        ),
        locale: c.locale,
        brightness: c.brightness,
        textScale: 2,
        size: TestSizes.smallPhone,
      );
      expectNoLayoutErrors(tester);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }

  testWidgets('each tone uses its subtle background', (tester) async {
    const colors = AppColors.light;
    for (final (tone, color) in [
      (TTTagTone.neutral, colors.surfaceSunken),
      (TTTagTone.signal, colors.signalSubtle),
      (TTTagTone.positive, colors.positiveSubtle),
      (TTTagTone.caution, colors.cautionSubtle),
    ]) {
      await tester.pumpApp(TTTag(label: 'New', tone: tone));
      final box = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(TTTag),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect((box.decoration as BoxDecoration).color, color);
      expect(find.byType(Icon), findsNothing);
    }
  });
}
