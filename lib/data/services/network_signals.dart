import 'dart:async';

import 'package:firebase_core/firebase_core.dart';

/// What a finished read or write says about the connection.
enum NetworkSignal { reached, unreachable, timedOut }

/// Where the data layer reports what it learns about the connection.
/// `NetworkStatus` listens and turns it into the state the UI shows.
///
/// Static because writes are awaited by a plain function without a `Ref`.
abstract final class NetworkSignals {
  static final _signals = StreamController<NetworkSignal>.broadcast();
  static final _pending = StreamController<int>.broadcast();
  static int _pendingWrites = 0;
  static int _session = 0;

  static Stream<NetworkSignal> get stream => _signals.stream;

  /// Emits the number of writes still waiting for the server.
  static Stream<int> get pendingWritesStream => _pending.stream;

  static int get pendingWrites => _pendingWrites;

  static void reportReached() => _signals.add(NetworkSignal.reached);

  /// Reports [error] if it is a connection problem; ignores anything else.
  static void reportError(Object error) {
    final signal = signalFor(error);
    if (signal != null) _signals.add(signal);
  }

  static NetworkSignal? signalFor(Object error) => switch (error) {
    TimeoutException() => NetworkSignal.timedOut,
    FirebaseException(code: 'deadline-exceeded') => NetworkSignal.timedOut,
    FirebaseException(code: 'unavailable' || 'network-request-failed') =>
      NetworkSignal.unreachable,
    _ => null,
  };

  /// Counts a write that outlived its grace period until the returned
  /// function is called.
  static void Function() trackPendingWrite() {
    final session = _session;
    var done = false;
    _pending.add(++_pendingWrites);
    return () {
      if (done || session != _session) return;
      done = true;
      _pending.add(--_pendingWrites);
    };
  }

  /// Forgets pending writes. Called when the local database is cleared: those
  /// writes will never complete.
  static void resetPendingWrites() {
    _session++;
    _pendingWrites = 0;
    _pending.add(0);
  }
}
