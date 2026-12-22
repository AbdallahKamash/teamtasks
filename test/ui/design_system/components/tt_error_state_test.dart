import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';

import '../../../helpers/pump_app.dart';

void main() {
  for (final c in kThemeMatrix) {
    testWidgets('lays out and meets the guidelines: ${c.name}', (tester) async {
      await tester.pumpApp(
        TTErrorState(
          message: c.locale == kArabic
              ? 'تعذّر تحميل المهام'
              : 'The tasks did not load',
          details: 'unavailable',
          onRetry: () {},
        ),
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
      TTErrorState(message: 'تعذّر تحميل المهام', onRetry: () {}),
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
    );
    expectNoLayoutErrors(tester);
  });

  testWidgets('offers a localised retry only when it can retry', (
    tester,
  ) async {
    var retries = 0;
    await tester.pumpApp(
      TTErrorState(message: 'تعذّر التحميل', onRetry: () => retries++),
      locale: kArabic,
    );
    await tester.tap(find.text('أعد المحاولة'));
    expect(retries, 1);

    await tester.pumpApp(const TTErrorState(message: 'Failed'));
    expect(find.text('Try again'), findsNothing);
  });
}
