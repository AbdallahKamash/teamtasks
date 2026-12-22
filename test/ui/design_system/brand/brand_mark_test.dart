import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/brand/brand_mark.dart';
import 'package:teamtasks/ui/core/design_system/brand/brand_wordmark.dart';

const _boundary = Key('boundary');

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  Brightness brightness = Brightness.light,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: Directionality(
        textDirection: direction,
        child: Center(
          child: RepaintBoundary(key: _boundary, child: child),
        ),
      ),
    ),
  );
}

/// The pixels of the pumped widget as RGBA, one device pixel per logical one.
Future<Uint8List> _pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundary),
  );
  final data = await tester.runAsync(() async {
    final image = await boundary.toImage();
    return image.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
  });
  return data!.buffer.asUint8List();
}

Color _at(Uint8List pixels, int side, double x, double y) {
  final i = ((y * side).floor() * side + (x * side).floor()) * 4;
  return Color.fromARGB(pixels[i + 3], pixels[i], pixels[i + 1], pixels[i + 2]);
}

void main() {
  group('BrandMark', () {
    for (final (brightness, ink, signal) in [
      (Brightness.light, BrandMarkColors.ink, BrandMarkColors.signal),
      (Brightness.dark, BrandMarkColors.darkInk, BrandMarkColors.darkSignal),
    ]) {
      testWidgets('draws the dial and hand in ${brightness.name} colours', (
        tester,
      ) async {
        await _pump(tester, const BrandMark(size: 100), brightness: brightness);
        final pixels = await _pixels(tester);

        expect(tester.getSize(find.byType(BrandMark)), const Size(100, 100));
        expect(_at(pixels, 100, 0.75, 0.30), ink, reason: 'filled quarter');
        expect(_at(pixels, 100, 0.06, 0.50), ink, reason: 'ring');
        expect(_at(pixels, 100, 0.50, 0.35), signal, reason: 'hand');
        expect(
          _at(pixels, 100, 0.50, 0.50),
          signal,
          reason: 'base of the hand',
        );
        expect(_at(pixels, 100, 0.44, 0.50).a, 0, reason: 'no dot');
        expect(_at(pixels, 100, 0.25, 0.30).a, 0, reason: 'empty dial');
        expect(_at(pixels, 100, 0.56, 0.35).a, 0, reason: 'gap');
      });
    }

    testWidgets('does not mirror in right-to-left layouts', (tester) async {
      await _pump(tester, const BrandMark(size: 100));
      final ltr = await _pixels(tester);
      await _pump(
        tester,
        const BrandMark(size: 100),
        direction: TextDirection.rtl,
      );
      final rtl = await _pixels(tester);

      expect(rtl, orderedEquals(ltr));
    });

    testWidgets('brightness overrides the theme', (tester) async {
      await _pump(
        tester,
        const BrandMark(size: 100, brightness: Brightness.dark),
      );
      final pixels = await _pixels(tester);

      expect(_at(pixels, 100, 0.75, 0.30), BrandMarkColors.darkInk);
    });

    testWidgets('is announced as TeamTasks', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, const BrandMark());

      expect(find.bySemanticsLabel('TeamTasks'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('BrandWordmark', () {
    for (final (direction, title) in [
      (TextDirection.ltr, 'TeamTasks'),
      (TextDirection.rtl, 'تيم تاسكس'),
    ]) {
      testWidgets('puts the mark on the start side in ${direction.name}', (
        tester,
      ) async {
        await _pump(tester, BrandWordmark(title: title), direction: direction);
        final mark = tester.getCenter(find.byType(BrandMark)).dx;
        final text = tester.getCenter(find.text(title)).dx;

        expect(mark < text, direction == TextDirection.ltr);
        expect(
          tester.widget<Text>(find.text(title)).style!.fontWeight,
          FontWeight.w600,
        );
      });
    }

    testWidgets('names the app once', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, const BrandWordmark(title: 'TeamTasks'));

      expect(find.bySemanticsLabel('TeamTasks'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('wraps instead of overflowing at 200% text', (tester) async {
      await _pump(
        tester,
        const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: SizedBox(
            width: 120,
            child: BrandWordmark(title: 'Team Tasks'),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
