import 'dart:async';

import 'package:flutter/foundation.dart';

/// How long a write may wait for the server before we treat it as committed
/// locally and let Firestore sync it in the background.
const kWriteAckGrace = Duration(seconds: 2);

/// Waits for a Firestore [write] to be acknowledged, but never longer than
/// [grace].
///
/// Firestore applies a write to its local cache immediately, yet the returned
/// future only completes once the server acknowledges it, which never happens
/// while offline. Awaiting it directly leaves save buttons spinning forever.
///
/// Returns `true` when the server acknowledged in time and `false` when the
/// write is still pending (it will sync when the connection returns). Errors
/// that arrive within [grace], such as `permission-denied`, are rethrown so
/// the caller can show them; errors after that go to [onLateError], or are
/// logged when it is null.
Future<bool> awaitLocalCommit(
  Future<void> write, {
  Duration grace = kWriteAckGrace,
  void Function(Object error, StackTrace stackTrace)? onLateError,
}) {
  final result = Completer<bool>();

  // Both outcomes are handled here, so the chained future is safe to drop.
  unawaited(
    write.then<void>(
      (_) {
        if (!result.isCompleted) result.complete(true);
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!result.isCompleted) {
          result.completeError(error, stackTrace);
        } else if (onLateError != null) {
          onLateError(error, stackTrace);
        } else {
          debugPrint('Firestore write failed after going pending: $error');
        }
      },
    ),
  );

  final timer = Timer(grace, () {
    if (!result.isCompleted) result.complete(false);
  });
  return result.future.whenComplete(timer.cancel);
}
