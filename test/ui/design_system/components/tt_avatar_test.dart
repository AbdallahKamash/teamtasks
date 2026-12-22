import 'dart:io';

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show ByteData, FontLoader;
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
    expect(Monogram.initials('محمد العلي'), 'م');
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

  testWidgets('initials stay clear of the edge of the circle', (tester) async {
    for (final (family, path) in [
      ('Inter', 'assets/fonts/Inter/Inter-Variable.ttf'),
      ('Alexandria', 'assets/fonts/Alexandria.ttf'),
    ]) {
      final font = ByteData.sublistView(File(path).readAsBytesSync());
      await (FontLoader(family)..addFont(Future.value(font))).load();
    }
    for (final size in [24.0, 28.0, 32.0, 40.0, 56.0]) {
      for (final name in ['أحمد سالم', 'صالح شاهين', 'محمد', 'William Moore']) {
        await tester.pumpApp(
          Center(
            child: RepaintBoundary(
              key: const Key('picture'),
              child: TTAvatar(name: name, size: size),
            ),
          ),
          locale: kArabic,
        );
        const ratio = 4.0;
        final pixels = await tester.runAsync(() async {
          final image = await tester
              .renderObject<RenderRepaintBoundary>(
                find.byKey(const Key('picture')),
              )
              .toImage(pixelRatio: ratio);
          return image.toByteData();
        });
        final side = (size * ratio).round();
        final middle = Offset(side / 2, side / 2);
        var inked = 0;
        var nearEdge = 0;
        for (var y = 0; y < side; y++) {
          for (var x = 0; x < side; x++) {
            final at = (y * side + x) * 4;
            // Opaque and dark: a letter, not the circle or its soft edge.
            if (pixels!.getUint8(at + 3) < 255) continue;
            if (pixels.getUint8(at) > 128) continue;
            inked++;
            final reach = (Offset(x + 0.5, y + 0.5) - middle).distance;
            if (reach > side / 2 * 0.9) nearEdge++;
          }
        }
        expect(inked, greaterThan(0), reason: '$name at $size');
        expect(nearEdge, 0, reason: '$name at $size');
      }
    }
  });
}
