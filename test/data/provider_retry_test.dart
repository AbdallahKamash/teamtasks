import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/services/provider_retry.dart';

FirebaseException _error(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

void main() {
  final denied = _error('permission-denied');

  test('a verified user\'s refused read succeeds with a new token', () async {
    var tokenIsFresh = false;
    var refreshes = 0;
    var reads = 0;
    final container = ProviderContainer(
      retry: ProviderRetry(
        isVerified: () => true,
        refreshToken: () async {
          refreshes++;
          tokenIsFresh = true;
        },
      ).call,
    );
    addTearDown(container.dispose);
    final provider = FutureProvider<String>((_) async {
      reads++;
      if (!tokenIsFresh) throw denied;
      return 'data';
    });
    container.listen(provider, (_, _) {});
    expect(await container.read(provider.future), 'data');
    expect((refreshes, reads), (1, 2));
  });

  test('a refused live query starts again with a new token', () async {
    var tokenIsFresh = false;
    final container = ProviderContainer(
      retry: ProviderRetry(
        isVerified: () => true,
        refreshToken: () async => tokenIsFresh = true,
      ).call,
    );
    addTearDown(container.dispose);
    final provider = StreamProvider<String>(
      (_) => tokenIsFresh ? Stream.value('data') : Stream.error(denied),
    );
    final loaded = Completer<String>();
    container.listen(provider, (_, next) {
      if (next.value case final value?) loaded.complete(value);
    });
    expect(await loaded.future.timeout(const Duration(seconds: 5)), 'data');
  });

  test('all reads refused together share one refresh', () async {
    var refreshes = 0;
    final done = Completer<void>();
    var now = DateTime(2026);
    final retry = ProviderRetry(
      isVerified: () => true,
      refreshToken: () {
        refreshes++;
        return done.future;
      },
      now: () => now,
    );
    expect(retry(0, denied), ProviderRetry.retryDelay);
    expect(retry(0, denied), ProviderRetry.retryDelay);
    expect(retry(1, denied), ProviderRetry.retryDelay, reason: 'in flight');
    done.complete();
    await pumpEventQueue();
    expect(refreshes, 1);

    // With the new token in use, a refusal is final.
    now = now.add(const Duration(minutes: 1));
    expect(retry(0, denied), isNull);
    now = now.add(ProviderRetry.refreshInterval);
    expect(retry(0, denied), isNotNull);
    expect(refreshes, 2);
  });

  test('a refresh that never helps does not retry for ever', () async {
    final retry = ProviderRetry(
      isVerified: () => true,
      refreshToken: () async => throw _error('network-request-failed'),
    );
    expect(retry(0, denied), isNotNull);
    await pumpEventQueue();
    expect(retry(20, denied), isNull);
  });

  test('an unverified user is refused at once', () {
    final retry = ProviderRetry(
      isVerified: () => false,
      refreshToken: () async => fail('must not refresh'),
    );
    expect(retry(0, denied), isNull);
  });

  test('other errors: transient ones are retried, permanent ones not', () {
    final retry = ProviderRetry(
      isVerified: () => true,
      refreshToken: () async => fail('must not refresh'),
    );
    expect(retry(0, _error('unavailable')), isNotNull);
    expect(retry(0, _error('not-found')), isNull);
    expect(retry(0, const FormatException()), isNull);
  });
}
