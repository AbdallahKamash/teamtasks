import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/repositories/membership_repository.dart';
import 'package:teamtasks/data/services/data_errors.dart';

void main() {
  test('only the server can say there is no workspace', () {
    bool emits(bool fromCache, List<String> ids) =>
        shouldEmitWorkspaceIds(fromCache: fromCache, ids: ids);
    expect(emits(true, []), isFalse);
    expect(emits(false, []), isTrue);
    expect(emits(true, ['w1']), isTrue);
    expect(emits(false, ['w1']), isTrue);
  });

  group('believableWorkspaceIds', () {
    const timeout = Duration(milliseconds: 40);
    late StreamController<WorkspaceIdsSnapshot> snapshots;
    late List<Object> events;

    setUp(() {
      snapshots = StreamController();
      events = [];
      final sub = believableWorkspaceIds(
        snapshots.stream,
        timeout: timeout,
      ).listen(events.add, onError: events.add);
      addTearDown(sub.cancel);
      addTearDown(snapshots.close);
    });

    void snapshot(List<String> ids, {required bool fromCache}) =>
        snapshots.add((fromCache: fromCache, ids: ids));
    Future<void> waitOut() => Future<void>.delayed(timeout * 2);

    test('holds an empty cache until the server confirms it', () async {
      snapshot([], fromCache: true);
      await pumpEventQueue();
      expect(events, isEmpty);
      snapshot([], fromCache: false);
      await waitOut();
      expect(events, [isEmpty]);
    });

    test('says it needs a connection, then recovers', () async {
      snapshot([], fromCache: true);
      await waitOut();
      expect(events, [isA<NeedsConnectionException>()]);
      snapshot(['w1'], fromCache: false);
      await pumpEventQueue();
      expect(events.last, ['w1']);
    });

    test('shows cached workspaces at once, and only once', () async {
      snapshot(['w1'], fromCache: true);
      await pumpEventQueue();
      expect(events, [
        ['w1'],
      ]);
      snapshot(['w1'], fromCache: false);
      await waitOut();
      expect(events, hasLength(1));
    });

    test('going offline later is not an error', () async {
      snapshot([], fromCache: false);
      snapshot([], fromCache: true);
      await waitOut();
      expect(events, [isEmpty]);
    });
  });

  test('watchWorkspaceIds reads the member records', () async {
    final db = FakeFirebaseFirestore();
    final repository = MembershipRepository(db);
    expect(await repository.watchWorkspaceIds('u1').first, isEmpty);
    await db.doc('workspaces/w1/members/u1').set({'uid': 'u1'});
    expect(await repository.watchWorkspaceIds('u1').first, ['w1']);
  });
}
