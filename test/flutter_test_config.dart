import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'helpers/fonts.dart';

/// Loads the app's real typefaces before any test runs.
///
/// Without this, `flutter test` measures text with a placeholder font whose
/// glyphs are all one width, so overflow and wrapping in tests would not match
/// what a device draws.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await loadAppFonts();
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    // Icons too, so they are drawn as icons rather than empty boxes.
    await loadFontFiles('MaterialIcons', [
      '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
  }
  await testMain();
}
