import 'dart:io';

import 'package:flutter/services.dart' show ByteData, FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/app_colors.dart';
import 'package:teamtasks/ui/core/design_system/tokens/app_type.dart';

List<TextStyle> _roles(AppType t) => [
  t.display,
  t.title,
  t.heading,
  t.body,
  t.bodyStrong,
  t.label,
  t.caption,
];

void main() {
  const sizes = [32.0, 22.0, 17.0, 15.0, 15.0, 13.0, 12.0];
  const lines = [40.0, 28.0, 24.0, 22.0, 22.0, 18.0, 16.0];
  const weights = [700, 600, 600, 400, 600, 500, 500];

  final latin = _roles(AppType.forLocale(const Locale('en'), AppColors.light));
  final arabic = _roles(AppType.forLocale(const Locale('ar'), AppColors.light));

  test('Latin roles match the spec table', () {
    for (var i = 0; i < latin.length; i++) {
      expect(latin[i].fontFamily, AppFonts.latin);
      expect(latin[i].fontSize, sizes[i]);
      expect(latin[i].fontSize! * latin[i].height!, closeTo(lines[i], 0.001));
      expect(latin[i].fontWeight!.value, weights[i]);
      expect(latin[i].letterSpacing, i < 2 ? -0.4 : 0);
    }
  });

  test('Arabic is one point larger, 1.6 line height, no letter spacing', () {
    for (var i = 0; i < arabic.length; i++) {
      expect(arabic[i].fontFamily, AppFonts.arabic);
      expect(arabic[i].fontSize, sizes[i] + 1);
      expect(arabic[i].height, 1.6);
      expect(arabic[i].fontWeight!.value, weights[i]);
      expect(arabic[i].letterSpacing, 0);
    }
  });

  test('each script falls back to the other family', () {
    for (final style in latin) {
      expect(style.fontFamilyFallback, [AppFonts.arabic]);
    }
    for (final style in arabic) {
      expect(style.fontFamilyFallback, [AppFonts.latin]);
    }
  });

  testWidgets('FontWeight alone drives the bundled variable fonts', (
    tester,
  ) async {
    for (final (family, path, sample) in [
      (
        AppFonts.latin,
        'assets/fonts/Inter/Inter-Variable.ttf',
        'Overdue tasks',
      ),
      (AppFonts.arabic, 'assets/fonts/Alexandria.ttf', 'المهام المتأخرة'),
    ]) {
      final bytes = File(path).readAsBytesSync();
      await tester.runAsync(
        (FontLoader(
          family,
        )..addFont(Future.value(ByteData.sublistView(bytes)))).load,
      );
      final widths = <double>[];
      for (final weight in const [
        FontWeight.w400,
        FontWeight.w500,
        FontWeight.w600,
        FontWeight.w700,
      ]) {
        final painter = TextPainter(
          text: TextSpan(
            text: sample,
            style: TextStyle(
              fontFamily: family,
              fontSize: 100,
              fontWeight: weight,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        widths.add(painter.width);
        painter.dispose();
      }
      // Real weights have different advances; an ignored weight would repeat
      // a width.
      expect(widths.toSet(), hasLength(4), reason: '$family $widths');
    }
  });

  test('tabular adds the feature and keeps existing ones', () {
    const style = TextStyle(fontFeatures: [FontFeature.enable('ss01')]);
    expect(style.tabular.fontFeatures, const [
      FontFeature.enable('ss01'),
      FontFeature.tabularFigures(),
    ]);
  });

  testWidgets('context.type falls back to the ambient locale', (tester) async {
    late AppType type;
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('ar'),
        delegates: const [
          DefaultWidgetsLocalizations.delegate,
          DefaultMaterialLocalizations.delegate,
        ],
        child: Builder(
          builder: (context) {
            type = context.type;
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pump();
    expect(type.body.fontSize, 16);
  });
}
