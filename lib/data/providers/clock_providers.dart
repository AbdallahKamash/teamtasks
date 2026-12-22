import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The app's source of "now". Tests override it with a fixed moment.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The current time, refreshed at the start of every minute while watched.
///
/// Screens that word a due date ("Today", "2 d overdue") watch this so the
/// wording stays right while the screen is left open, including over midnight.
final nowProvider = Provider.autoDispose<DateTime>((ref) {
  final now = ref.watch(clockProvider)();
  final untilNextMinute = Duration(
    seconds: 60 - now.second,
    milliseconds: -now.millisecond,
  );
  final timer = Timer(untilNextMinute, ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return now;
});
