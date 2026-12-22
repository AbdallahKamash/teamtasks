import 'dart:async';

import 'package:flutter/foundation.dart';

/// A write the server refused after the app had already moved on.
@immutable
class LateWriteError {
  const LateWriteError({
    required this.operation,
    required this.error,
    this.stack,
  });

  /// Stable key such as `task.submit`, for choosing what to tell the user.
  final String operation;
  final Object error;
  final StackTrace? stack;

  @override
  String toString() => 'LateWriteError($operation: $error)';
}

/// Collects writes that failed after `awaitLocalCommit` returned, so the app
/// shell can tell the user. Without it the change just disappears again.
abstract final class LateWriteErrors {
  static final _errors = StreamController<LateWriteError>.broadcast();

  static Stream<LateWriteError> get stream => _errors.stream;

  static void report(LateWriteError e) {
    debugPrint('$e');
    _errors.add(e);
  }
}
