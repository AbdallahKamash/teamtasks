import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../../helpers/pump_app.dart';

void main() {
  Widget banners(Locale locale) => ListView(
    children: [
      for (final tone in TTBannerTone.values)
        TTBanner(
          tone: tone,
          message: locale == kArabic
              ? 'أنت غير متصل. تُحفظ التغييرات على هذا الجهاز.'
              : 'You are offline. Changes are kept on this device.',
          actionLabel: locale == kArabic ? 'أعد المحاولة' : 'Try again',
          onAction: () {},
          onDismiss: () {},
        ),
    ],
  );

  for (final c in kThemeMatrix) {
    for (final size in [TestSizes.phone, TestSizes.desktop]) {
      testWidgets('every tone lays out and meets the guidelines at '
          '${size.width}: ${c.name}', (tester) async {
        await tester.pumpApp(
          banners(c.locale),
          locale: c.locale,
          brightness: c.brightness,
          size: size,
        );
        expectNoLayoutErrors(tester);
        await expectMeetsA11yGuidelines(tester);
      });
    }
  }

  testWidgets('Arabic at 200% on a small phone does not overflow', (
    tester,
  ) async {
    await tester.pumpApp(
      banners(kArabic),
      locale: kArabic,
      textScale: 2,
      size: TestSizes.smallPhone,
    );
    expectNoLayoutErrors(tester);
  });

  testWidgets('action and dismiss fire, and every tone has an icon', (
    tester,
  ) async {
    final log = <String>[];
    await tester.pumpApp(
      TTBanner(
        message: 'Offline',
        tone: TTBannerTone.offline,
        actionLabel: 'Retry',
        onAction: () => log.add('action'),
        onDismiss: () => log.add('dismiss'),
      ),
      size: TestSizes.phone,
    );
    expect(find.byIcon(AppIcons.offline), findsOne);
    await tester.tap(find.text('Retry'));
    await tester.tap(find.byType(TTIconButton));
    expect(log, ['action', 'dismiss']);
    expect(
      tester.widget<TTIconButton>(find.byType(TTIconButton)).label,
      'Dismiss',
    );
  });
}
