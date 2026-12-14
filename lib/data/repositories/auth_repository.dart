import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:teamtasks/data/converters/firestore_mappers.dart';
import 'package:teamtasks/data/services/firestore_batch_helper.dart';
import 'package:teamtasks/data/services/firestore_timeouts.dart';
import 'package:teamtasks/models/user_model.dart';

/// Encapsulates Firebase Auth and user profile persistence, including
/// propagating profile changes to workspace member snapshots.
class AuthRepository {
  AuthRepository(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// Language for Firebase Auth's own emails (verification, password reset).
  /// Best effort: failures are logged, never shown.
  Future<void> setLanguageCode(String languageCode) async {
    try {
      await _auth.setLanguageCode(languageCode);
    } on FirebaseException catch (e) {
      debugPrint('setLanguageCode failed: ${e.code}');
    }
  }

  /// Publishes `email_lookup/{email}` = `{uid, displayName}` for [user] so
  /// others can invite them by email without reading the users collection.
  /// Only verified accounts are published (the rules require it); safe to
  /// call repeatedly.
  Future<void> syncEmailLookup(User user, {String? displayName}) async {
    final email = user.email?.trim().toLowerCase();
    if (!user.emailVerified || email == null || email.isEmpty) return;
    try {
      await _firestore.collection('email_lookup').doc(email).set({
        'uid': user.uid,
        'displayName': (displayName ?? user.displayName ?? '').trim(),
      });
    } on FirebaseException catch (e) {
      // Best effort: runs in the background and is retried on next launch.
      debugPrint('syncEmailLookup failed: ${e.code}');
    }
  }

  Stream<UserModel?> watchUserData(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;
      return snapshot.toUser();
    });
  }

  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
    String? pfp,
    DateTime? dob,
  }) async {
    final trimmedEmail = email.trim().toLowerCase();
    final trimmedName = displayName.trim();
    await _auth.createUserWithEmailAndPassword(
      email: trimmedEmail,
      password: password,
    );

    final user = _auth.currentUser;
    if (user != null) {
      // Bounded: on a stalled network the account already exists, so don't
      // hold the sign-up flow forever. Firestore still commits the queued
      // write once the connection returns.
      await Future.wait([
        user.updateDisplayName(trimmedName),
        _firestore.collection('users').doc(user.uid).set({
          'email': (user.email ?? trimmedEmail).toLowerCase(),
          'displayName': trimmedName,
          'pfp': (pfp ?? '').trim(),
          'dob': dob != null ? Timestamp.fromDate(dob) : null,
          'createdAt': FieldValue.serverTimestamp(),
        }),
      ]).timeout(const Duration(seconds: 8), onTimeout: () => const []);
    }
  }

  Future<void> updateUserMetadata({
    String? displayName,
    String? pfp,
    DateTime? dob,
    bool clearDob = false,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final updates = <String, dynamic>{};
    final memberUpdates = <String, dynamic>{};

    if (displayName != null) {
      final trimmedName = displayName.trim();
      updates['displayName'] = trimmedName;
      memberUpdates['displayName'] = trimmedName;
      await user.updateDisplayName(trimmedName);
    }

    if (pfp != null) {
      final trimmedPfp = pfp.trim();
      updates['pfp'] = trimmedPfp;
      memberUpdates['pfp'] = trimmedPfp.isEmpty ? null : trimmedPfp;
    }

    if (clearDob) {
      updates['dob'] = null;
    } else if (dob != null) {
      updates['dob'] = Timestamp.fromDate(dob);
    }

    if (updates.isEmpty) return;

    // Merge ensures missing legacy user documents never throw not-found.
    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(updates, SetOptions(merge: true));

    if (memberUpdates.isNotEmpty) {
      await _propagateMemberMetadata(user.uid, memberUpdates);
    }
    if (displayName != null) {
      await syncEmailLookup(user, displayName: displayName);
    }
  }

  Future<void> _propagateMemberMetadata(
    String uid,
    Map<String, dynamic> memberUpdates,
  ) async {
    final workspaceIds = await _workspaceIdsOf(uid);
    if (workspaceIds.isEmpty) return;

    await FirestoreBatchHelper.runChunked(_firestore, workspaceIds.toList(), (
      batch,
      workspaceId,
    ) {
      final memberRef = _firestore
          .collection('workspaces')
          .doc(workspaceId)
          .collection('members')
          .doc(uid);
      // update(), not a merge: a merge would create a membership record if
      // the user has left (the rules refuse that, failing the whole batch).
      batch.update(memberRef, memberUpdates);
    });
  }

  /// Workspaces [uid] belongs to, from their own membership records, falling
  /// back to the legacy users_workspaces doc while the query rolls out.
  Future<Set<String>> _workspaceIdsOf(String uid) async {
    try {
      final snapshot = await _firestore
          .collectionGroup('members')
          .where('uid', isEqualTo: uid)
          .get()
          .withReadTimeout();
      return {
        for (final doc in snapshot.docs)
          if (doc.reference.parent.parent case final workspace?) workspace.id,
      };
    } on FirebaseException catch (e) {
      if (e.code != 'permission-denied' && e.code != 'failed-precondition') {
        rethrow;
      }
    }
    final legacy = await _firestore
        .collection('users_workspaces')
        .doc(uid)
        .get()
        .withReadTimeout();
    final ids = <String>{};
    final list = legacy.data()?['workspaces'];
    if (list is List) {
      for (final entry in list) {
        if (entry is Map && entry['workspaceId'] is String) {
          ids.add(entry['workspaceId'] as String);
        }
      }
    }
    return ids;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.sendEmailVerification();
    }
  }

  Future<void> reloadUser() async {
    await _auth.currentUser?.reload();
  }
}
