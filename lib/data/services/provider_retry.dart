import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Decides whether a failed provider is tried again.
///
/// Riverpod 3 retries failed providers automatically, showing them as
/// "loading" in between. Errors that can never succeed on retry (permission
/// rules, bad data) should surface immediately instead of looking like a
/// slow spinner; transient ones (network) keep the default backoff.
///
/// One refusal is worth another try: a verified user is refused while their
/// ID token still says "unverified". Then the token is replaced, once for all
/// providers that failed together, and each reads again.
class ProviderRetry {
  ProviderRetry({
    required this.isVerified,
    required this.refreshToken,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final bool Function() isVerified;
  final Future<void> Function() refreshToken;
  final DateTime Function() _now;

  /// How long to wait before asking again whether the new token has arrived.
  static const retryDelay = Duration(milliseconds: 500);

  /// A new refusal within this time is a real one.
  static const refreshInterval = Duration(minutes: 5);

  static const _maxWaits = 10;

  bool _refreshing = false;
  DateTime? _refreshedAt;

  Duration? call(int retryCount, Object error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return _afterRefusal(retryCount);
        case 'unauthenticated' ||
            'not-found' ||
            'invalid-argument' ||
            'failed-precondition':
          return null;
      }
    }
    if (error is TypeError || error is FormatException) return null;
    return ProviderContainer.defaultRetry(retryCount, error);
  }

  Duration? _afterRefusal(int retryCount) {
    if (_refreshing) return retryCount < _maxWaits ? retryDelay : null;
    final refreshedAt = _refreshedAt;
    if (refreshedAt != null) {
      final age = _now().difference(refreshedAt);
      // This read may have started with the old token, just before it changed.
      if (age < retryDelay * 2 && retryCount < _maxWaits) return retryDelay;
      if (age < refreshInterval) return null;
    }
    if (retryCount > 0 || !isVerified()) return null;
    _refreshing = true;
    unawaited(_refresh());
    return retryDelay;
  }

  Future<void> _refresh() async {
    try {
      await refreshToken().timeout(const Duration(seconds: 5));
    } on Exception catch (e) {
      debugPrint('ID token refresh after a refused read failed: $e');
    } finally {
      _refreshedAt = _now();
      _refreshing = false;
    }
  }
}
