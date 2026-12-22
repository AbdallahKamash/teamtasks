import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../helpers/pump_app.dart';

/// The two renderings each golden is kept in. Together they cover both themes,
/// both reading directions and both typefaces.
const kGoldenVariants = <({Locale locale, Brightness brightness, String name})>[
  (locale: kEnglish, brightness: Brightness.light, name: 'en_light'),
  (locale: kArabic, brightness: Brightness.dark, name: 'ar_dark'),
];

// Golden images are drawn by the machine that runs the test, and text is not
// drawn alike on every system. So the golden tests are tagged `golden` and run
// on macOS only, where the images were made; elsewhere they are skipped.
//
// Remake the images after an intended change with
// `flutter test --update-goldens --tags golden`.

const _key = Key('golden');

extension GoldenTester on WidgetTester {
  /// Draws [child] at its natural height in a column [width] wide.
  Future<void> pumpGolden(
    Widget child, {
    required Locale locale,
    required Brightness brightness,
    double width = 400,
  }) async {
    await pumpApp(
      SingleChildScrollView(
        child: RepaintBoundary(
          key: _key,
          child: Builder(
            builder: (context) => ColoredBox(
              color: context.colors.canvas,
              child: SizedBox(width: width, child: child),
            ),
          ),
        ),
      ),
      locale: locale,
      brightness: brightness,
      reducedMotion: true,
      size: Size(width, 3000),
      settle: false,
    );
    // Long enough for anything that fades in; endless animations stop here
    // at the same frame every time.
    await pump(const Duration(seconds: 1));
  }

  Future<void> expectGolden(String name) =>
      expectLater(find.byKey(_key), matchesGoldenFile('images/$name.png'));

  /// Compares the whole screen, for a test that pumped an app itself.
  Future<void> expectScreenGolden(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('images/$name.png'),
  );
}
