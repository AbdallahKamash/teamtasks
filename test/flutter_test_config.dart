import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the app's real typefaces before any test runs.
///
/// Without this, `flutter test` measures text with a placeholder font whose
/// glyphs are all one width, so overflow and wrapping in tests would not match
/// what a device draws.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadFont('Inter', 'assets/fonts/Inter/Inter-Variable.ttf');
  await _loadFont('Alexandria', 'assets/fonts/Alexandria.ttf');
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  if (flutterRoot != null) {
    // Icons too, so they are drawn as icons rather than empty boxes.
    await _loadFont(
      'MaterialIcons',
      '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
  }
  await testMain();
}

Future<void> _loadFont(String family, String path) async {
  final file = File(path);
  if (!file.existsSync()) return;
  final bytes = await file.readAsBytes();
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}
