import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import 'pump_app.dart';

void main() {
  for (final c in kThemeMatrix) {
    testWidgets('testApp provides theme and direction: ${c.name}', (
      tester,
    ) async {
      late TextDirection direction;
      late Color canvas;
      await tester.pumpApp(
        Builder(
          builder: (context) {
            direction = Directionality.of(context);
            canvas = context.colors.canvas;
            return const SizedBox();
          },
        ),
        locale: c.locale,
        brightness: c.brightness,
        size: TestSizes.smallPhone,
      );
      expect(
        direction,
        c.locale == kArabic ? TextDirection.rtl : TextDirection.ltr,
      );
      expect(
        canvas,
        c.brightness == Brightness.light
            ? AppColors.light.canvas
            : AppColors.dark.canvas,
      );
      expectNoLayoutErrors(tester);
    });
  }
}
