import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/services/network_signals.dart';

part 'network_status_service.g.dart';

/// User-facing connectivity and sync status for Firestore streams & mutations.
enum AppConnectionStatus { online, syncing, offline, degraded }

/// Signature for lightweight reachability checks.
typedef ConnectivityProbe = Future<bool> Function();

Future<bool> _defaultConnectivityProbe() async {
  if (kIsWeb) return true;
  try {
    final result = await InternetAddress.lookup(
      'firestore.googleapis.com',
    ).timeout(const Duration(seconds: 4));
    return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
  } on SocketException {
    return false;
  } on TimeoutException {
    return false;
  } on Exception catch (e) {
    // Inconclusive: assume online rather than show a false offline banner,
    // but say why. Programming errors (Error) are no longer swallowed.
    debugPrint('Connectivity check inconclusive: $e');
    return true;
  }
}

@Riverpod(keepAlive: true)
ConnectivityProbe connectivityProbe(Ref ref) => _defaultConnectivityProbe;

@Riverpod(keepAlive: true)
class NetworkStatus extends _$NetworkStatus {
  bool _hasPendingWrites = false;
  bool _isSyncing = false;
  bool _isFromCache = false;
  bool _timedOutRecently = false;
  bool _reachable = true;

  @override
  AppConnectionStatus build() {
    final signals = NetworkSignals.stream.listen((signal) {
      switch (signal) {
        case NetworkSignal.reached:
          _reachable = true;
          _timedOutRecently = false;
          _recompute();
        case NetworkSignal.unreachable:
          reportNetworkFailure();
        case NetworkSignal.timedOut:
          reportNetworkFailure(timedOut: true);
      }
    });
    final pending = NetworkSignals.pendingWritesStream.listen(
      (count) => markSyncing(count > 0),
    );
    ref.onDispose(() {
      unawaited(signals.cancel());
      unawaited(pending.cancel());
    });
    _isSyncing = NetworkSignals.pendingWrites > 0;
    return _isSyncing
        ? AppConnectionStatus.syncing
        : AppConnectionStatus.online;
  }

  void reportSnapshotMetadata({
    required bool isFromCache,
    required bool hasPendingWrites,
  }) {
    _isFromCache = isFromCache;
    _hasPendingWrites = hasPendingWrites;
    if (!isFromCache) {
      _timedOutRecently = false;
      _reachable = true;
    }
    _recompute();
  }

  /// Whether any write is still waiting for the server.
  void markSyncing(bool pending) {
    _isSyncing = pending;
    _recompute();
  }

  void reportNetworkFailure({bool timedOut = false}) {
    if (timedOut) {
      _timedOutRecently = true;
    } else {
      _reachable = false;
    }
    _recompute();
  }

  Future<bool> recheck() async {
    final ok = await ref.read(connectivityProbeProvider)();
    if (!ref.mounted) return ok;
    _reachable = ok;
    if (ok) {
      _timedOutRecently = false;
    }
    _recompute();
    return ok;
  }

  void _recompute() {
    if (!_reachable) {
      state = AppConnectionStatus.offline;
    } else if (_hasPendingWrites || _isSyncing) {
      state = AppConnectionStatus.syncing;
    } else if (_timedOutRecently || _isFromCache) {
      state = AppConnectionStatus.degraded;
    } else {
      state = AppConnectionStatus.online;
    }
  }
}
