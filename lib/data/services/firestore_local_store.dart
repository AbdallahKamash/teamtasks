import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:teamtasks/data/services/network_signals.dart';

/// Firestore's database on this device, which is shared by every account that
/// signs in here.
class FirestoreLocalStore {
  FirestoreLocalStore(this._firestore);

  final FirebaseFirestore _firestore;

  static const clearTimeout = Duration(seconds: 3);

  /// Gives queued writes up to [timeout] to reach the server. Returns whether
  /// they all did.
  Future<bool> flush({Duration timeout = const Duration(seconds: 3)}) async {
    try {
      await _firestore.waitForPendingWrites().timeout(timeout);
      return true;
    } on TimeoutException {
      return false;
    } on FirebaseException catch (e) {
      debugPrint('Waiting for pending writes failed: ${e.code}');
      return false;
    }
  }

  /// Deletes everything stored on this device, unsent writes included.
  /// Returns whether that worked; Firestore stays usable either way.
  ///
  /// Clearing needs a stopped client. The plugin starts a new one on the next
  /// call, with the settings (and emulator host) kept on the Dart side. The
  /// web SDK cannot be started again after a stop, so there the database is
  /// left alone.
  Future<bool> clear() async {
    if (kIsWeb) return false;
    try {
      // Bounded: the user waits behind the curtain.
      await _firestore.terminate().timeout(clearTimeout);
      NetworkSignals.resetPendingWrites();
      await _firestore.clearPersistence().timeout(clearTimeout);
      return true;
    } on Exception catch (e) {
      debugPrint('Local Firestore data not cleared: $e');
      return false;
    }
  }
}
