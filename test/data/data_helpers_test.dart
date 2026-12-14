import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/repositories/membership_repository.dart';
import 'package:teamtasks/data/services/firestore_batch_helper.dart';

void main() {
  group('FirestoreBatchHelper', () {
    test('chunk splits items cleanly at exact and partial boundaries', () {
      expect(FirestoreBatchHelper.chunk<int>([]), isEmpty);

      final items = List<int>.generate(10, (i) => i);
      expect(FirestoreBatchHelper.chunk(items, 4), [
        [0, 1, 2, 3],
        [4, 5, 6, 7],
        [8, 9],
      ]);
      expect(FirestoreBatchHelper.chunk(items, 10), [items]);
    });
  });

  group('MembershipRepository.workspaceIdsFrom', () {
    test('extracts sorted deduplicated IDs from workspaces map list', () {
      final ids = MembershipRepository.workspaceIdsFrom({
        'workspaces': [
          {'workspaceId': 'w_b'},
          {'workspaceId': 'w_a'},
          {'workspaceId': 'w_b'},
          {'invalid': 123},
        ],
      });
      expect(ids, ['w_a', 'w_b']);
    });

    test('supports legacy workspaceIds list and null input', () {
      expect(MembershipRepository.workspaceIdsFrom(null), isEmpty);
      expect(
        MembershipRepository.workspaceIdsFrom({
          'workspaceIds': ['w2', 'w1', 'w2'],
        }),
        ['w1', 'w2'],
      );
    });
  });
}
