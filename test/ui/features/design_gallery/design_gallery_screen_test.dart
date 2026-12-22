import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/theme/app_theme.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/design_gallery/views/design_gallery_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  /// The page never settles: it shows loading buttons and skeletons.
  Future<void> advance(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  /// Scrolls through the whole page, so that every sample is built and painted.
  Future<void> visitAll(WidgetTester tester) async {
    final position = tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(CustomScrollView),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    position.jumpTo(0);
    await advance(tester);
    while (position.pixels < position.maxScrollExtent) {
      position.jumpTo(
        (position.pixels + 400).clamp(0, position.maxScrollExtent),
      );
      await tester.pump();
      expectNoLayoutErrors(tester);
    }
    expect(find.byType(TTSkeletonList), findsOne);
  }

  for (final c in kThemeMatrix) {
    for (final size in [TestSizes.phone, TestSizes.desktop]) {
      testWidgets('shows everything at ${size.width}: ${c.name}', (
        tester,
      ) async {
        await tester.pumpApp(
          const DesignGalleryScreen(),
          locale: c.locale,
          brightness: c.brightness,
          size: size,
          scaffold: false,
          settle: false,
        );
        expectNoLayoutErrors(tester);
        await visitAll(tester);
      });
    }
  }

  testWidgets('the controls change the gallery and not the app around it', (
    tester,
  ) async {
    await tester.pumpApp(
      const DesignGalleryScreen(),
      size: TestSizes.smallPhone,
      scaffold: false,
      settle: false,
    );
    BuildContext inside() =>
        tester.element(find.byType(TTStickySectionHeader).first);

    await tester.tap(find.text('Dark'));
    await tester.tap(find.text('RTL'));
    await tester.tap(find.text('2.0'));
    await advance(tester);

    expect(inside().colors.canvas, AppColors.dark.canvas);
    expect(inside().type.body.fontFamily, AppFonts.arabic);
    expect(Directionality.of(inside()), TextDirection.rtl);
    expect(MediaQuery.textScalerOf(inside()).scale(10), 20);

    final outside = tester.element(find.byType(DesignGalleryScreen));
    expect(outside.colors.canvas, AppColors.light.canvas);
    expect(Directionality.of(outside), TextDirection.ltr);

    await visitAll(tester);
  });

  testWidgets('overlays opened from it follow its settings', (tester) async {
    await tester.pumpApp(
      const DesignGalleryScreen(),
      size: TestSizes.phone,
      scaffold: false,
      settle: false,
    );
    await tester.tap(find.text('RTL'));
    await advance(tester);
    final confirm = find.widgetWithText(TTButton, 'Confirm');
    await tester.scrollUntilVisible(
      confirm,
      400,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(confirm);
    await advance(tester);
    await tester.tap(confirm);
    await advance(tester);
    final title = find.text('اعتماد المهمة');
    expect(title, findsOne);
    expect(Directionality.of(tester.element(title)), TextDirection.rtl);
  });

  testWidgets('its snackbars follow its settings even with the app-wide '
      'messenger installed', (tester) async {
    tester.useScreen(TestSizes.phone);
    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: TTSnackbar.messengerKey,
        localizationsDelegates: kAppLocalizationDelegates,
        supportedLocales: const [kEnglish, kArabic],
        locale: kEnglish,
        theme: AppTheme.light(kEnglish),
        home: const DesignGalleryScreen(),
      ),
    );
    await tester.tap(find.text('RTL'));
    await advance(tester);
    final success = find.widgetWithText(TTButton, 'Success');
    await tester.scrollUntilVisible(
      success,
      400,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(success);
    await advance(tester);
    await tester.tap(success);
    await advance(tester);
    final message = find.text('اعتُمدت المهمة');
    expect(message, findsOne);
    expect(Directionality.of(tester.element(message)), TextDirection.rtl);
  });
}
