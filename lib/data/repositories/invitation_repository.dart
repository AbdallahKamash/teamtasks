import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/data/converters/firestore_mappers.dart';
import 'package:teamtasks/data/services/firestore_reads.dart';
import 'package:teamtasks/data/services/firestore_write.dart';
import 'package:teamtasks/domain/models/pending_assignment_model.dart';
import 'package:teamtasks/domain/models/user_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/l10n/app_localizations.dart';

/// Invitations: finding the invitee, sending, listing, accepting and declining.
class InvitationRepository {
  InvitationRepository(this._firestore);

  final FirebaseFirestore _firestore;

  /// Finds a registered, verified user by email through `email_lookup`,
  /// which holds only `{uid, displayName}` (the users collection is private).
  /// Asks the server: throws [NeedsConnectionException] offline.
  Future<UserModel?> getUserByEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    final doc = await requireServer(
      () => _firestore
          .collection('email_lookup')
          .doc(normalized)
          .get(kFromServer),
      operation: 'invite.lookup',
    );
    final data = doc.data();
    final uid = data?['uid'];
    if (uid is! String || uid.isEmpty) return null;
    final name = data?['displayName'];
    return UserModel(
      uid: uid,
      email: normalized,
      displayName: name is String ? name : '',
    );
  }

  /// Invitation document id: `{workspaceId}_{lowercased email}`. Fixed ids
  /// make duplicate invites impossible and let the security rules find the
  /// invite when the invitee joins.
  static String inviteId(String workspaceId, String email) =>
      '${workspaceId}_${email.trim().toLowerCase()}';

  Future<void> addPendingAssignment(PendingAssignmentModel assignment) async {
    final email = assignment.email.trim().toLowerCase();
    final id = inviteId(assignment.workspaceId, email);
    await awaitLocalCommit(
      _invites.doc(id).set(assignment.copyWith(id: id, email: email).toJson()),
      operation: 'invite.send',
    );
  }

  /// Asks the server: throws [NeedsConnectionException] offline, where the
  /// cache could miss an invitation someone else sent.
  Future<bool> isUserPending(String workspaceId, String email) async {
    final snapshot = await requireServer(
      () => _invites
          .where('workspaceId', isEqualTo: workspaceId)
          .where('email', isEqualTo: email.trim().toLowerCase())
          .limit(1)
          .get(kFromServer),
      operation: 'invite.lookup',
    );
    return snapshot.docs.isNotEmpty;
  }

  /// Withdraws an invitation that has not been answered.
  Future<void> revokeInvitation(String invitationId) async {
    await awaitLocalCommit(
      _invites.doc(invitationId).delete(),
      operation: 'invite.revoke',
    );
  }

  /// Open invitations into [workspaceId], newest first. The rules allow it
  /// to members who may invite, manage roles or delete the workspace.
  Stream<List<PendingAssignmentModel>> watchSentInvitations(
    String workspaceId,
  ) => _invites
      .where('workspaceId', isEqualTo: workspaceId)
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.docs.map((doc) => doc.toInvite()).toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
      )
      .distinctByValue();

  CollectionReference<Map<String, dynamic>> get _invites =>
      _firestore.collection('pending_assignments');

  Future<int> getPendingAssignmentsCountForRole(
    String workspaceId,
    String roleId,
  ) async {
    final snapshot = await requireServer(
      () => _invites
          .where('workspaceId', isEqualTo: workspaceId)
          .where('roleId', isEqualTo: roleId)
          .count()
          .get(),
      operation: 'roles.usage',
    );
    return snapshot.count ?? 0;
  }

  Stream<List<PendingAssignmentModel>> watchPendingAssignments(String email) {
    final normalized = email.trim().toLowerCase();
    return _firestore
        .collection('pending_assignments')
        .where('email', isEqualTo: normalized)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.toInvite()).toList())
        .distinctByValue();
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
    await awaitLocalCommit(
      _invites.doc(assignmentId).delete(),
      operation: 'invite.decline',
    );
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
    resolvedPfp ??= await _avatarOf(userId);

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

    await awaitLocalCommit(batch.commit(), operation: 'invite.accept');
  }

  /// The avatar is a nicety: joining never waits long or fails for it.
  Future<String?> _avatarOf(String userId) async {
    try {
      final doc = await getDocCacheThenServer(
        _firestore.collection('users').doc(userId),
      ).timeout(kWriteAckGrace);
      final pfp = doc.data()?['pfp'];
      return pfp is String && pfp.trim().isNotEmpty ? pfp.trim() : null;
    } on Exception {
      return null;
    }
  }
}
