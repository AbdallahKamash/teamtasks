import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// How often widgets of each type are built from now on. Only the framework's
/// own hook: nothing in the app counts.
class RebuildCounter {
  RebuildCounter() {
    debugOnRebuildDirtyWidget = (element, _) {
      final type = element.widget.runtimeType;
      _counts[type] = (_counts[type] ?? 0) + 1;
    };
  }

  final _counts = <Type, int>{};

  int of(Type type) => _counts[type] ?? 0;

  void reset() => _counts.clear();

  /// Before the test ends: the framework checks that its hooks are unset.
  void stop() => debugOnRebuildDirtyWidget = null;
}

/// Runs [action] and returns how often each widget was built by it.
Future<RebuildCounter> countRebuilds(
  WidgetTester tester,
  Future<void> Function() action,
) async {
  final counter = RebuildCounter();
  try {
    await action();
  } finally {
    counter.stop();
  }
  return counter;
}
