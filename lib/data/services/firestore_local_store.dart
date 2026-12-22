import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:teamtasks/data/services/network_signals.dart';

/// Firestore's database on this device, which is shared by every account that
/// signs in here.
class FirestoreLocalStore {
  FirestoreLocalStore(this._firestore);

  final FirebaseFirestore _firestore;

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
      await _firestore.terminate();
      NetworkSignals.resetPendingWrites();
      await _firestore.clearPersistence();
      return true;
    } on FirebaseException catch (e) {
      debugPrint('Local Firestore data not cleared: ${e.code}');
      return false;
    }
  }
}
