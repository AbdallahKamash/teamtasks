import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:teamtasks/data/services/firestore_timeouts.dart';

/// Reads [docRef] from the local cache when it is there (instant, works
/// offline), otherwise from the server with the standard read timeout.
Future<DocumentSnapshot<Map<String, dynamic>>> getDocCacheThenServer(
  DocumentReference<Map<String, dynamic>> docRef,
) async {
  try {
    final cached = await docRef.get(const GetOptions(source: Source.cache));
    if (cached.exists && cached.data() != null) return cached;
  } on FirebaseException {
    // Not in the local cache yet: read from the server below.
  }
  return docRef.get(const GetOptions()).withReadTimeout();
}
