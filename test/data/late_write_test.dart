import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/data/services/firestore_write.dart';
import 'package:teamtasks/data/services/network_signals.dart';
import 'package:teamtasks/data/services/network_status_service.dart';

FirebaseException _error(String code) =>
    FirebaseException(plugin: 'cloud_firestore', code: code);

void main() {
  const grace = Duration(milliseconds: 20);

  setUp(NetworkSignals.resetPendingWrites);

  test('a late rejection reaches LateWriteErrors with its operation', () async {
    final reported = LateWriteErrors.stream.first;
    final write = Completer<void>();
    expect(
      await awaitLocalCommit(
        write.future,
        operation: 'workspace.edit',
        grace: grace,
      ),
      isFalse,
    );
    write.completeError(_error('permission-denied'));

    final late = await reported;
    expect(late.operation, 'workspace.edit');
    expect((late.error as FirebaseException).code, 'permission-denied');
  });

  test('an early rejection is thrown, not reported as late', () async {
    final reported = <LateWriteError>[];
    final sub = LateWriteErrors.stream.listen(reported.add);
    addTearDown(sub.cancel);
    await expectLater(
      awaitLocalCommit(Future.error(_error('permission-denied')), grace: grace),
      throwsA(isA<FirebaseException>()),
    );
    await pumpEventQueue();
    expect(reported, isEmpty);
  });

  group('requireServer', () {
    test('turns a stalled call into NeedsConnectionException', () {
      expect(
        requireServer(
          () => Completer<void>().future,
          operation: 'x',
          timeout: grace,
        ),
        throwsA(
          isA<NeedsConnectionException>().having(
            (e) => e.operation,
            'operation',
            'x',
          ),
        ),
      );
    });

    test('turns unavailable into NeedsConnectionException', () {
      expect(
        requireServer<void>(
          () => Future.error(_error('unavailable')),
          operation: 'x',
        ),
        throwsA(isA<NeedsConnectionException>()),
      );
    });

    test('keeps other errors as they are', () {
      expect(
        requireServer<void>(
          () => Future.error(_error('permission-denied')),
          operation: 'x',
        ),
        throwsA(isA<FirebaseException>()),
      );
    });
  });

  test('NetworkStatus follows pending writes and failed calls', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    AppConnectionStatus status() => container.read(networkStatusProvider);
    expect(status(), AppConnectionStatus.online);

    final write = Completer<void>();
    await awaitLocalCommit(write.future, grace: grace);
    await pumpEventQueue();
    expect(status(), AppConnectionStatus.syncing);

    write.complete();
    await pumpEventQueue();
    expect(status(), AppConnectionStatus.online);

    await requireServer<void>(
      () => Future.error(_error('unavailable')),
      operation: 'x',
    ).then((_) {}, onError: (_) {});
    await pumpEventQueue();
    expect(status(), AppConnectionStatus.offline);

    await awaitLocalCommit(Future.value());
    await pumpEventQueue();
    expect(status(), AppConnectionStatus.online);
  });
}
