import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:teamtasks/data/converters/firestore_mappers.dart';
import 'package:teamtasks/data/services/firestore_reads.dart';
import 'package:teamtasks/data/services/firestore_timeouts.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/models/pending_assignment_model.dart';
import 'package:teamtasks/models/user_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';

/// Invitations: finding the invitee, sending, listing, accepting and declining.
class InvitationRepository {
  InvitationRepository(this._firestore);

  final FirebaseFirestore _firestore;

  /// Finds a registered, verified user by email through `email_lookup`,
  /// which holds only `{uid, displayName}` (the users collection is private).
  Future<UserModel?> getUserByEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    final doc = await _firestore
        .collection('email_lookup')
        .doc(normalized)
        .get()
        .withReadTimeout();
    final data = doc.data();
    final uid = data?['uid'];
    if (doc.exists && uid is String && uid.isNotEmpty) {
      return UserModel(
        uid: uid,
        email: normalized,
        displayName: (data?['displayName'] as String?) ?? '',
      );
    }
    return _legacyUserByEmail(normalized);
  }

  /// Transition fallback for accounts that have not opened a version which
  /// publishes `email_lookup` yet. The new Firestore rules (guide step 68)
  /// forbid this query, so it then finds nobody. Remove once all active
  /// users have a lookup entry.
  Future<UserModel?> _legacyUserByEmail(String normalized) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: normalized)
          .limit(1)
          .get()
          .withReadTimeout();
      if (snapshot.docs.isEmpty) return null;
      final doc = snapshot.docs.first;
      return doc.toUser();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return null;
      rethrow;
    }
  }

  /// Invitation document id: `{workspaceId}_{lowercased email}`. Fixed ids
  /// make duplicate invites impossible and let the security rules find the
  /// invite when the invitee joins.
  static String inviteId(String workspaceId, String email) =>
      '${workspaceId}_${email.trim().toLowerCase()}';

  Future<void> addPendingAssignment(PendingAssignmentModel assignment) async {
    final email = assignment.email.trim().toLowerCase();
    final id = inviteId(assignment.workspaceId, email);
    await _firestore
        .collection('pending_assignments')
        .doc(id)
        .set(assignment.copyWith(id: id, email: email).toJson())
        .withReadTimeout();
  }

  Future<bool> isUserPending(String workspaceId, String email) async {
    final snapshot = await _firestore
        .collection('pending_assignments')
        .where('workspaceId', isEqualTo: workspaceId)
        .where('email', isEqualTo: email.trim().toLowerCase())
        .limit(1)
        .get()
        .withReadTimeout();
    return snapshot.docs.isNotEmpty;
  }

  Future<int> getPendingAssignmentsCountForRole(
    String workspaceId,
    String roleId,
  ) async {
    final snapshot = await _firestore
        .collection('pending_assignments')
        .where('workspaceId', isEqualTo: workspaceId)
        .where('roleId', isEqualTo: roleId)
        .count()
        .get()
        .withReadTimeout();
    return snapshot.count ?? 0;
  }

  Stream<List<PendingAssignmentModel>> watchPendingAssignments(String email) {
    final normalized = email.trim().toLowerCase();
    return _firestore
        .collection('pending_assignments')
        .where('email', isEqualTo: normalized)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.toInvite()).toList());
  }

  Future<PendingAssignmentModel?> getPendingAssignmentById(String id) async {
    final doc = await getDocCacheThenServer(
      _firestore.collection('pending_assignments').doc(id),
    );
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return doc.toInvite();
  }

  Future<void> rejectAssignment(String assignmentId) async {
    await _firestore
        .collection('pending_assignments')
        .doc(assignmentId)
        .delete();
  }

  Future<void> acceptAssignment(
    PendingAssignmentModel assignment,
    String userId,
    String? displayName,
    String? email, {
    String? pfp,
    String? fallbackDisplayName,
  }) async {
    var resolvedPfp = (pfp != null && pfp.trim().isNotEmpty)
        ? pfp.trim()
        : null;
    if (resolvedPfp == null) {
      final userDoc = await _firestore
          .collection('users')
          .doc(userId)
          .get()
          .withReadTimeout();
      final rawPfp = userDoc.data()?['pfp'] as String?;
      if (rawPfp != null && rawPfp.trim().isNotEmpty) {
        resolvedPfp = rawPfp.trim();
      }
    }

    final member = WorkspaceMemberModel(
      uid: userId,
      email: email ?? assignment.email,
      displayName:
          displayName ??
          fallbackDisplayName ??
          lookupAppLocalizations(const Locale('ar')).defaultUserName,
      pfp: resolvedPfp,
      joinedAt: DateTime.now(),
      roleId: assignment.roleId,
    );

    final batch = _firestore.batch()
      ..set(
        _firestore
            .collection('workspaces')
            .doc(assignment.workspaceId)
            .collection('members')
            .doc(userId),
        member.toJson(),
      )
      ..set(_firestore.collection('users_workspaces').doc(userId), {
        'workspaces': FieldValue.arrayUnion([
          {'workspaceId': assignment.workspaceId},
        ]),
      }, SetOptions(merge: true))
      ..delete(_firestore.collection('pending_assignments').doc(assignment.id));

    await batch.commit();
  }
}
