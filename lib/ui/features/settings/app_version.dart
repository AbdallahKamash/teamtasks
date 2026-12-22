/// The `version:` line of `pubspec.yaml`, which the platforms compile into the
/// app but which Dart code cannot read without a plugin. `app_version_test.dart`
/// fails when the two differ.
const String kAppVersion = '1.0.0+1';

/// [kAppVersion] as people read it: `1.0.0 (1)`.
String get appVersionText {
  final [name, ...build] = kAppVersion.split('+');
  return build.isEmpty ? name : '$name (${build.first})';
}
