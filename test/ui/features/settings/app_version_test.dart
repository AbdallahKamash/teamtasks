import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/ui/features/settings/app_version.dart';

void main() {
  test('the version is the one in pubspec.yaml', () {
    final line = File(
      'pubspec.yaml',
    ).readAsLinesSync().singleWhere((line) => line.startsWith('version:'));
    expect(kAppVersion, line.substring('version:'.length).trim());
  });

  test('the build number is set apart', () {
    final [name, build] = kAppVersion.split('+');
    expect(appVersionText, '$name ($build)');
  });
}
