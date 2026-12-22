import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/data/services/firestore_batch_helper.dart';
import 'package:teamtasks/data/services/late_write_errors.dart';
import 'package:teamtasks/data/services/network_signals.dart';

export 'package:teamtasks/data/services/late_write_errors.dart';

/// How long a write may wait for the server before we treat it as committed
/// locally and let Firestore sync it in the background.
const kWriteAckGrace = Duration(seconds: 2);

/// How long an operation that cannot run offline waits for the server.
const kServerTimeout = Duration(seconds: 8);

/// Reads that must not be answered from the offline cache.
const kFromServer = GetOptions(source: Source.server);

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
/// the caller can show them. Later errors go to [onLateError], or to
/// [LateWriteErrors] under the stable key [operation] when it is null.
Future<bool> awaitLocalCommit(
  Future<void> write, {
  String operation = 'firestore.write',
  Duration grace = kWriteAckGrace,
  void Function(Object error, StackTrace stackTrace)? onLateError,
}) {
  final result = Completer<bool>();
  void Function()? settlePending;

  // Both outcomes are handled here, so the chained future is safe to drop.
  unawaited(
    write.then<void>(
      (_) {
        settlePending?.call();
        NetworkSignals.reportReached();
        if (!result.isCompleted) result.complete(true);
      },
      onError: (Object error, StackTrace stackTrace) {
        settlePending?.call();
        NetworkSignals.reportError(error);
        if (!result.isCompleted) {
          result.completeError(error, stackTrace);
        } else if (onLateError != null) {
          onLateError(error, stackTrace);
        } else {
          LateWriteErrors.report(
            LateWriteError(
              operation: operation,
              error: error,
              stack: stackTrace,
            ),
          );
        }
      },
    ),
  );

  final timer = Timer(grace, () {
    if (result.isCompleted) return;
    settlePending = NetworkSignals.trackPendingWrite();
    result.complete(false);
  });
  return result.future.whenComplete(timer.cancel);
}

/// Applies [ops] in batches, each committed through [awaitLocalCommit].
/// Firestore sends queued batches in order, so the order holds offline too.
Future<void> commitInChunks(
  FirebaseFirestore firestore,
  List<void Function(WriteBatch batch)> ops, {
  required String operation,
}) async {
  for (final group in FirestoreBatchHelper.chunk(ops)) {
    final batch = firestore.batch();
    for (final op in group) {
      op(batch);
    }
    await awaitLocalCommit(batch.commit(), operation: operation);
  }
}

/// Runs [action], which needs the server (a transaction, a fresh read, an Auth
/// call), and fails with [NeedsConnectionException] instead of hanging when
/// the server cannot be reached within [timeout].
Future<T> requireServer<T>(
  Future<T> Function() action, {
  required String operation,
  Duration timeout = kServerTimeout,
}) async {
  try {
    final value = await action().timeout(timeout);
    NetworkSignals.reportReached();
    return value;
  } on Exception catch (e, stackTrace) {
    NetworkSignals.reportError(e);
    if (NetworkSignals.signalFor(e) == null) rethrow;
    Error.throwWithStackTrace(
      NeedsConnectionException(operation, e),
      stackTrace,
    );
  }
}
