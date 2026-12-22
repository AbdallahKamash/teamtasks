import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records the haptics asked of the platform during a test, by the last part of
/// their name: `selectionClick`, `successNotification`, …
///
/// ```dart
/// final haptics = recordHaptics(tester);
/// await tester.tap(find.byType(TTSwitch));
/// expect(haptics, ['selectionClick']);
/// ```
List<String> recordHaptics(WidgetTester tester) {
  final given = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'HapticFeedback.vibrate') {
      given.add('${call.arguments ?? 'vibrate'}'.split('.').last);
    }
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return given;
}
