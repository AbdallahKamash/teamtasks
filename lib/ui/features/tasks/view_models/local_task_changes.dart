import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tells the user's own changes to tasks from those of others, which arrive
/// through the same streams. Lists animate only the latter: the user knows
/// what they just did, and wants to see the result.
final localTaskChangesProvider = Provider<LocalTaskChanges>((ref) {
  final changes = LocalTaskChanges();
  ref.onDispose(changes.dispose);
  return changes;
});

class LocalTaskChanges {
  /// How long after a write its last echo, such as a list that is read again,
  /// still counts as the user's own.
  static const settle = Duration(milliseconds: 500);

  int _running = 0;
  Timer? _settling;

  /// Whether what changes now is most likely the user's own doing.
  bool get active => _running > 0 || (_settling?.isActive ?? false);

  /// Runs [write]. The streams report a write before it ends, so it counts
  /// from its start.
  Future<T> during<T>(Future<T> Function() write) async {
    _running++;
    try {
      return await write();
    } finally {
      _running--;
      _settling?.cancel();
      _settling = Timer(settle, () {});
    }
  }

  void dispose() => _settling?.cancel();
}
