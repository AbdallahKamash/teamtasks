import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/services/firestore_write.dart';

void main() {
  const grace = Duration(milliseconds: 50);

  group('awaitLocalCommit', () {
    test('returns true when the server acknowledges in time', () async {
      expect(
        await awaitLocalCommit(Future<void>.value(), grace: grace),
        isTrue,
      );
    });

    test('returns false instead of hanging when the write never completes '
        '(offline)', () async {
      final result = await awaitLocalCommit(
        Completer<void>().future,
        grace: grace,
      ).timeout(const Duration(seconds: 1));
      expect(result, isFalse);
    });

    test('rethrows an error that arrives within the grace period', () {
      expect(
        awaitLocalCommit(
          Future<void>.error(StateError('permission-denied')),
          grace: grace,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('reports an error that arrives after the grace period', () async {
      final write = Completer<void>();
      Object? lateError;

      final result = await awaitLocalCommit(
        write.future,
        grace: grace,
        onLateError: (e, _) => lateError = e,
      );
      expect(result, isFalse);

      write.completeError(StateError('rejected by server'));
      await Future<void>.delayed(Duration.zero);
      expect(lateError, isA<StateError>());
    });
  });
}
