import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'pump_app.dart';

/// Pumps [builder] and returns how to give it another value.
///
/// Pumping the whole app a second time also restarts the animation of its
/// theme, which would hide whether a component is still moving. This changes
/// only the component.
Future<void Function(T value)> pumpChanging<T>(
  WidgetTester tester,
  T initial,
  Widget Function(T value) builder, {
  Locale locale = kEnglish,
  Size? size,
  bool reducedMotion = false,
  bool iosReducedMotion = false,
}) async {
  final value = ValueNotifier<T>(initial);
  addTearDown(value.dispose);
  await tester.pumpApp(
    ValueListenableBuilder<T>(
      valueListenable: value,
      builder: (_, value, _) => builder(value),
    ),
    locale: locale,
    size: size,
    reducedMotion: reducedMotion,
    iosReducedMotion: iosReducedMotion,
  );
  return (T next) => value.value = next;
}

/// Asserts that whatever was just started has come to rest after [duration].
///
/// Every animated component has a test that it does so within
/// `AppMotion.fast` under reduced motion:
///
/// ```dart
/// final change = await pumpChanging(
///   tester,
///   false,
///   (on) => TTSwitch(value: on, onChanged: (_) {}, label: 'Sound'),
///   reducedMotion: true,
/// );
/// change(true);
/// await expectSettlesWithin(tester, AppMotion.fast);
/// ```
///
/// It pumps the frames itself: do not pump between the change and this call,
/// and never `pumpAndSettle`, which waits for however long it takes.
Future<void> expectSettlesWithin(WidgetTester tester, Duration duration) async {
  // The change is built, and its animations start with the frame after.
  await tester.pump();
  await tester.pump();
  // An animation ends with the first frame past its duration.
  await tester.pump(duration + const Duration(milliseconds: 1));
  expect(
    tester.hasRunningAnimations,
    isFalse,
    reason: 'Still moving after ${duration.inMilliseconds} ms.',
  );
}
