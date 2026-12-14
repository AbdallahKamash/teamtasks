/// How long a one-off Firestore read may take before it fails with a
/// TimeoutException (shown to the user as a connection problem) instead of
/// hanging on a stalled network.
const kFirestoreReadTimeout = Duration(seconds: 12);

extension FirestoreReadTimeout<T> on Future<T> {
  /// Applies [kFirestoreReadTimeout] to a one-off read.
  Future<T> withReadTimeout() => timeout(kFirestoreReadTimeout);
}
