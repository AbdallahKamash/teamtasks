import 'dart:io';

import 'package:flutter/services.dart';
import 'package:teamtasks/ui/core/design_system/tokens/app_type.dart';

/// The bundled typefaces and the files of each, as `pubspec.yaml` lists them.
const appFontFiles = <String, List<String>>{
  AppFonts.latin: ['assets/fonts/Geist/Geist-Variable.ttf'],
  AppFonts.arabic: [
    'assets/fonts/IBMPlexSansArabic/IBMPlexSansArabic-Regular.ttf',
    'assets/fonts/IBMPlexSansArabic/IBMPlexSansArabic-Medium.ttf',
    'assets/fonts/IBMPlexSansArabic/IBMPlexSansArabic-SemiBold.ttf',
    'assets/fonts/IBMPlexSansArabic/IBMPlexSansArabic-Bold.ttf',
  ],
};

/// Loads the app's real typefaces, so tests measure and draw text as a device
/// does. `test/flutter_test_config.dart` calls this before every test file.
Future<void> loadAppFonts() async {
  for (final MapEntry(key: family, value: files) in appFontFiles.entries) {
    await loadFontFiles(family, files);
  }
}

/// Loads [files] as one [family]. Files that are missing are skipped.
Future<void> loadFontFiles(String family, List<String> files) async {
  final loader = FontLoader(family);
  var any = false;
  for (final path in files) {
    final file = File(path);
    if (!file.existsSync()) continue;
    // Read synchronously: widget tests run on a fake clock, where file
    // futures never complete.
    final bytes = file.readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
    any = true;
  }
  if (any) await loader.load();
}
