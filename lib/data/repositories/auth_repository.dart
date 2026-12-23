import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/data/converters/firestore_dates.dart';
import 'package:teamtasks/data/converters/firestore_mappers.dart';
import 'package:teamtasks/data/repositories/membership_repository.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/data/services/firestore_batch_helper.dart';
import 'package:teamtasks/data/services/firestore_reads.dart';
import 'package:teamtasks/data/services/firestore_write.dart';
import 'package:teamtasks/domain/models/user_model.dart';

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
      await awaitLocalCommit(
        _firestore.collection('email_lookup').doc(email).set({
          'uid': user.uid,
          'displayName': (displayName ?? user.displayName ?? '').trim(),
        }),
        operation: 'account.lookup',
        onLateError: (e, _) => debugPrint('syncEmailLookup failed late: $e'),
      );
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
    }).distinctByValue();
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
      unawaited(_updateAuthName(user, trimmedName));
      await awaitLocalCommit(
        _firestore.collection('users').doc(user.uid).set({
          'email': (user.email ?? trimmedEmail).toLowerCase(),
          'displayName': trimmedName,
          'pfp': (pfp ?? '').trim(),
          'dob': dayToTimestampOrNull(dob),
          'createdAt': FieldValue.serverTimestamp(),
        }),
        operation: 'account.create',
      );
    }
  }

  /// Saves the edited profile fields, then copies the name and avatar to the
  /// user's member records. Works offline: only the profile write itself can
  /// fail the call.
  Future<void> updateUserMetadata({
    String? displayName,
    String? pfp,
    DateTime? dob,
    bool clearDob = false,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw const NotSignedInException();

    final updates = <String, dynamic>{};
    final memberUpdates = <String, dynamic>{};

    if (displayName != null) {
      final trimmedName = displayName.trim();
      updates['displayName'] = trimmedName;
      memberUpdates['displayName'] = trimmedName;
    }

    if (pfp != null) {
      final trimmedPfp = pfp.trim();
      updates['pfp'] = trimmedPfp;
      memberUpdates['pfp'] = trimmedPfp.isEmpty ? null : trimmedPfp;
    }

    if (clearDob) {
      updates['dob'] = null;
    } else if (dob != null) {
      updates['dob'] = dayToTimestampOrNull(dob);
    }

    if (updates.isEmpty) return;

    // Merge ensures missing legacy user documents never throw not-found.
    await awaitLocalCommit(
      _firestore.collection('users').doc(user.uid).set({
        ...updates,
        ...await _emailForMerge(user),
      }, SetOptions(merge: true)),
      operation: 'profile.save',
    );

    if (displayName != null) {
      // Auth keeps its own copy of the name, used until the profile loads.
      // Changing it needs the network, so it never holds up the save.
      unawaited(_updateAuthName(user, displayName.trim()));
      unawaited(syncEmailLookup(user, displayName: displayName));
    }
    if (memberUpdates.isNotEmpty) {
      unawaited(_propagateMemberMetadata(user.uid, memberUpdates));
    }
  }

  /// The merge creates the profile when there is none, and a profile without
  /// `email` is incomplete. An existing document is left alone: the rules
  /// refuse any change to its email, including adding it.
  Future<Map<String, dynamic>> _emailForMerge(User user) async {
    final email = user.email?.trim().toLowerCase();
    if (email == null || email.isEmpty) return const {};
    try {
      final doc = await getDocCacheThenServer(
        _firestore.collection('users').doc(user.uid),
      ).timeout(kWriteAckGrace);
      if (doc.exists) return const {};
    } on Exception catch (e) {
      // Offline and never loaded here: most likely it exists with this email.
      debugPrint('Profile not readable before saving: $e');
    }
    return {'email': email};
  }

  Future<void> _updateAuthName(User user, String name) async {
    try {
      await user.updateDisplayName(name);
    } on Exception catch (e) {
      debugPrint('Auth display name not updated: $e');
    }
  }

  /// Runs after the profile is saved. Each membership is written on its own,
  /// so one the user has just left cannot fail the others.
  Future<void> _propagateMemberMetadata(
    String uid,
    Map<String, dynamic> memberUpdates,
  ) async {
    try {
      final workspaceIds = await _workspaceIdsOf(uid);
      await Future.wait([
        for (final workspaceId in workspaceIds)
          // update(), not a merge: a merge would create a membership record
          // if the user has left.
          awaitLocalCommit(
            _firestore
                .collection('workspaces')
                .doc(workspaceId)
                .collection('members')
                .doc(uid)
                .update(memberUpdates),
            operation: 'profile.members',
          ),
      ]);
    } on Exception catch (e, stack) {
      LateWriteErrors.report(
        LateWriteError(operation: 'profile.members', error: e, stack: stack),
      );
    }
  }

  /// Workspaces [uid] belongs to, from their own membership records. Falls
  /// back to the offline cache without a connection.
  Future<Set<String>> _workspaceIdsOf(String uid) async {
    final query = _firestore
        .collectionGroup('members')
        .where('uid', isEqualTo: uid);
    QuerySnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await requireServer(
        () => query.get(kFromServer),
        operation: 'profile.members',
      );
    } on NeedsConnectionException {
      snapshot = await query.get(const GetOptions(source: Source.cache));
    }
    return MembershipRepository.workspaceIdsFromMemberships(snapshot).toSet();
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

  /// Asks the server whether the email is verified and, if so, replaces the
  /// ID token. Returns true only once both are done.
  ///
  /// The security rules read `email_verified` from the token, which keeps its
  /// old value for up to an hour: without the refresh, a user who has just
  /// verified is refused every read of workspace data.
  Future<bool> refreshVerification() async {
    await _auth.currentUser?.reload();
    final user = _auth.currentUser;
    if (user == null || !user.emailVerified) return false;
    await user.getIdToken(true);
    return true;
  }

  /// Replaces the ID token of a verified user if it still says unverified,
  /// for example because the app was closed right after verifying. Gives up
  /// quietly when offline, so a cold start is never held up for long.
  Future<void> ensureVerifiedToken(User user) async {
    if (!user.emailVerified) return;
    try {
      final token = await user.getIdTokenResult().timeout(_tokenTimeout);
      if (token.claims?['email_verified'] == true) return;
      await user.getIdToken(true).timeout(_tokenTimeout);
    } on Exception catch (e) {
      debugPrint('ID token not refreshed: $e');
    }
  }

  static const _tokenTimeout = Duration(seconds: 3);

  bool get isVerified => _auth.currentUser?.emailVerified ?? false;

  /// Forces a new ID token, so the rules see the account as it is now.
  Future<void> refreshToken() async {
    await _auth.currentUser?.getIdToken(true);
  }

  Future<User> _reauthenticate(
    String currentPassword, {
    required String operation,
  }) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) throw const NotSignedInException();
    await requireServer(
      () => user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: currentPassword),
      ),
      operation: operation,
    );
    return user;
  }

  /// Throws a [FirebaseAuthException] for a wrong or weak password, and
  /// [NeedsConnectionException] offline.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    const operation = 'account.password';
    final user = await _reauthenticate(currentPassword, operation: operation);
    await requireServer(
      () => user.updatePassword(newPassword),
      operation: operation,
    );
  }

  /// Deletes the account and everything the rules let its owner remove.
  ///
  /// Throws [AccountDeletionBlockedException], before anything is removed,
  /// while the user still administers a workspace. [beforeRemoval] runs once
  /// nothing stands in the way, for leaving the signed-in screens: they would
  /// otherwise show the data disappearing.
  Future<void> deleteAccount({
    required String currentPassword,
    Future<void> Function()? beforeRemoval,
  }) async {
    const operation = 'account.delete';
    final user = await _reauthenticate(currentPassword, operation: operation);
    final uid = user.uid;

    // The rules hide memberships from unverified users, who have none.
    final workspaceIds = user.emailVerified
        ? await _workspacesToLeave(uid, operation: operation)
        : const <String>[];

    await beforeRemoval?.call();
    final membership = MembershipRepository(_firestore);
    for (final id in workspaceIds) {
      // Acknowledged by the server, not just queued: a queued write would be
      // refused once the account is gone.
      await requireServer(
        () => membership.leaveBatch(id, uid: uid).commit(),
        operation: operation,
      );
    }

    // Each step below is independent: what the rules or a missing document
    // refuse must not leave the account half deleted.
    await _bestEffort('invitations', () => _deleteOwnInvitations(user));
    await _bestEffort('notifications', () => _deleteOwnNotifications(uid));
    await _bestEffort('email_lookup', () => _deleteEmailLookup(user));
    await _bestEffort(
      'users_workspaces',
      () => _firestore.collection('users_workspaces').doc(uid).delete(),
    );
    await _bestEffort('users', () => _deleteProfile(uid));

    await requireServer(user.delete, operation: operation);
  }

  /// Throws [AccountDeletionBlockedException] if any may not be left.
  Future<List<String>> _workspacesToLeave(
    String uid, {
    required String operation,
  }) async {
    final memberships = await requireServer(
      () => _firestore
          .collectionGroup('members')
          .where('uid', isEqualTo: uid)
          .get(kFromServer),
      operation: operation,
    );
    final membership = MembershipRepository(_firestore);
    final ids = MembershipRepository.workspaceIdsFromMemberships(memberships);

    final blocking = <BlockingWorkspace>[];
    for (final id in ids) {
      final block = await membership.leaveBlock(id, uid: uid);
      if (block != null) blocking.add(block);
    }
    if (blocking.isNotEmpty) throw AccountDeletionBlockedException(blocking);
    return ids;
  }

  Future<void> _deleteOwnInvitations(User user) async {
    final email = user.email?.trim().toLowerCase();
    if (email == null || !user.emailVerified) return;
    final invites = await _firestore
        .collection('pending_assignments')
        .where('email', isEqualTo: email)
        .limit(FirestoreBatchHelper.maxBatchSize)
        .get(kFromServer);
    final batch = _firestore.batch();
    for (final doc in invites.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<void> _deleteOwnNotifications(String uid) async {
    while (true) {
      final page = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: uid)
          .limit(FirestoreBatchHelper.maxBatchSize)
          .get(kFromServer);
      if (page.docs.isEmpty) return;
      final batch = _firestore.batch();
      for (final doc in page.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      if (page.docs.length < FirestoreBatchHelper.maxBatchSize) return;
    }
  }

  Future<void> _deleteEmailLookup(User user) async {
    final email = user.email?.trim().toLowerCase();
    if (email == null || email.isEmpty) return;
    await _firestore.collection('email_lookup').doc(email).delete();
  }

  /// Rules that forbid deleting a profile still allow emptying it.
  Future<void> _deleteProfile(String uid) async {
    final profile = _firestore.collection('users').doc(uid);
    try {
      await profile.delete();
    } on FirebaseException catch (e) {
      if (e.code != 'permission-denied') rethrow;
      debugPrint('Profile not deletable under these rules; emptying it.');
      await profile.update({'displayName': '', 'pfp': '', 'dob': null});
    }
  }

  Future<void> _bestEffort(String what, Future<void> Function() action) async {
    try {
      await action().timeout(kServerTimeout);
    } on Exception catch (e) {
      debugPrint('Account deletion left $what behind: $e');
    }
  }
}
