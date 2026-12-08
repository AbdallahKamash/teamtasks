import 'package:cloud_firestore/cloud_firestore.dart';

/// Commits large sets of Firestore write operations in atomic batches of at most
/// [maxBatchSize] operations (Firestore's hard limit is 500 per batch).
abstract final class FirestoreBatchHelper {
  static const int maxBatchSize = 450;

  /// Splits [items] into chunks of at most [chunkSize].
  static List<List<T>> chunk<T>(List<T> items, [int chunkSize = maxBatchSize]) {
    if (items.isEmpty) return const [];
    final chunks = <List<T>>[];
    for (var i = 0; i < items.length; i += chunkSize) {
      final end = (i + chunkSize).clamp(0, items.length);
      chunks.add(items.sublist(i, end));
    }
    return chunks;
  }

  /// Applies [apply] for each item across chunked `WriteBatch` commits.
  static Future<void> runChunked<T>(
    FirebaseFirestore firestore,
    List<T> items,
    void Function(WriteBatch batch, T item) apply,
  ) async {
    for (final group in chunk(items)) {
      final batch = firestore.batch();
      for (final item in group) {
        apply(batch, item);
      }
      await batch.commit();
    }
  }
}
