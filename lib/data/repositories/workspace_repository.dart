import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/rxdart.dart';
import 'package:teamtasks/data/services/firestore_batch_helper.dart';
import 'package:teamtasks/data/services/firestore_timeouts.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/models/pending_assignment_model.dart';
import 'package:teamtasks/models/permissions_model.dart';
import 'package:teamtasks/models/user_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/models/workspace_model.dart';

/// Handles workspace CRUD, role permissions, member management, and invitations.
class WorkspaceRepository {
  WorkspaceRepository(this._firestore);

  final FirebaseFirestore _firestore;

  static const int _whereInLimit = 30;

  /// Extracts sorted, deduplicated workspace IDs from a `users_workspaces` doc.
  static List<String> workspaceIdsFrom(Map<String, dynamic>? data) {
    if (data == null) return const [];
    final ids = <String>[];
    final list = data['workspaces'];
    if (list is List) {
      for (final w in list) {
        if (w is Map && w['workspaceId'] is String) {
          ids.add(w['workspaceId'] as String);
        }
      }
    } else if (data['workspaceIds'] is List) {
      ids.addAll(List<String>.from(data['workspaceIds'] as List));
    }
    return ids.toSet().toList()..sort();
  }

  /// Ids of the workspaces [userId] belongs to, from their own membership
  /// records (collection-group query on `members`, see firestore.rules).
  ///
  /// Falls back to the legacy `users_workspaces` doc when the query is
  /// refused or its index is still building, so workspaces never vanish
  /// while rules or indexes roll out.
  Stream<List<String>> watchWorkspaceIds(String userId) {
    final legacy = _firestore
        .collection('users_workspaces')
        .doc(userId)
        .snapshots()
        .map((doc) => workspaceIdsFrom(doc.data()));
    return _firestore
        .collectionGroup('members')
        .where('uid', isEqualTo: userId)
        .snapshots()
        .map(workspaceIdsFromMemberships)
        .onErrorResume((error, stackTrace) {
          if (_isRolloutError(error)) return legacy;
          return Stream.error(error, stackTrace);
        });
  }

  /// Workspace ids from a `members` collection-group snapshot: each member
  /// doc lives at `workspaces/{workspaceId}/members/{uid}`.
  static List<String> workspaceIdsFromMemberships(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final ids = <String>{
      for (final doc in snapshot.docs)
        if (doc.reference.parent.parent case final workspace?) workspace.id,
    };
    return ids.toList()..sort();
  }

  /// Errors expected while the membership query rolls out: rules that don't
  /// allow it yet, or an index that is still building.
  static bool _isRolloutError(Object error) =>
      error is FirebaseException &&
      (error.code == 'permission-denied' ||
          error.code == 'failed-precondition');

  Stream<List<WorkspaceModel>> watchWorkspacesByIds(List<String> workspaceIds) {
    if (workspaceIds.isEmpty) return Stream.value(const []);

    Stream<List<WorkspaceModel>> query(List<String> ids) => _firestore
        .collection('workspaces')
        .where(FieldPath.documentId, whereIn: ids)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => WorkspaceModel.fromJson({...doc.data(), 'id': doc.id}),
              )
              .toList(),
        );

    List<WorkspaceModel> newestFirst(Iterable<WorkspaceModel> all) =>
        all.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    if (workspaceIds.length <= _whereInLimit) {
      return query(workspaceIds).map(newestFirst);
    }

    final chunks = FirestoreBatchHelper.chunk(workspaceIds, _whereInLimit);
    return Rx.combineLatestList(
      chunks.map(query),
    ).map((lists) => newestFirst(lists.expand((l) => l)));
  }

  /// Extracts rolePermissions cleanly regardless of map type or legacy keys.
  static Map<String, dynamic> rolePermissionsFromDoc(
    Map<String, dynamic>? data,
  ) {
    if (data == null) return const {};
    final perms = data['rolePermissions'] ?? data['permissions'];
    if (perms is Map<String, dynamic>) return perms;
    if (perms is Map) {
      return perms.map((k, v) => MapEntry(k.toString(), v));
    }
    return const {};
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> _getDocCacheThenServer(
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

  Future<WorkspaceModel?> getWorkspaceById(String id) async {
    final doc = await _getDocCacheThenServer(
      _firestore.collection('workspaces').doc(id),
    );
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return WorkspaceModel.fromJson({...data, 'id': doc.id});
  }

  Stream<WorkspaceModel?> watchWorkspaceById(String id) {
    return _firestore.collection('workspaces').doc(id).snapshots().map((doc) {
      final data = doc.data();
      if (!doc.exists || data == null) return null;
      return WorkspaceModel.fromJson({...data, 'id': doc.id});
    });
  }

  Future<String> createWorkspace(
    WorkspaceModel workspace,
    String creatorId,
    String creatorName,
    String creatorEmail, {
    String? creatorPfp,
  }) async {
    // A random Firestore id: unpredictable and collision-free across devices.
    final adminRoleId = _firestore.collection('workspaces').doc().id;
    final defaultRoles = {adminRoleId: 'Admin'};
    final defaultPermissions = {
      adminRoleId: defaultPermissionMap(allEnabled: true),
    };

    final workspaceRef = _firestore.collection('workspaces').doc();
    final workspaceWithId = workspace.copyWith(
      id: workspaceRef.id,
      roles: defaultRoles,
    );

    final normalizedPfp = (creatorPfp != null && creatorPfp.trim().isNotEmpty)
        ? creatorPfp.trim()
        : null;

    final member = WorkspaceMemberModel(
      uid: creatorId,
      email: creatorEmail,
      displayName: creatorName,
      pfp: normalizedPfp,
      joinedAt: DateTime.now(),
      roleId: adminRoleId,
    );

    final batch = _firestore.batch()
      ..set(workspaceRef, {
        ...workspaceWithId.toJson(),
        'rolePermissions': defaultPermissions,
      })
      ..set(workspaceRef.collection('members').doc(creatorId), member.toJson())
      ..set(_firestore.collection('users_workspaces').doc(creatorId), {
        'workspaces': FieldValue.arrayUnion([
          {'workspaceId': workspaceRef.id},
        ]),
      }, SetOptions(merge: true));
    await batch.commit();

    return workspaceRef.id;
  }

  /// Saves the details screen's fields only (name, description, color,
  /// logo), so roles or permissions changed meanwhile are not overwritten.
  Future<void> updateWorkspace(WorkspaceModel workspace) async {
    await _firestore.collection('workspaces').doc(workspace.id).update({
      'name': workspace.name,
      'description': workspace.description,
      'color': workspace.color,
      'logoUrl': workspace.logoUrl,
    });
  }

  /// Atomically updates roles, org-chart scheme, and rolePermissions together.
  /// Saves the roles screen's fields only (roles, hierarchy, permissions),
  /// so a name or description changed meanwhile is not overwritten.
  Future<void> updateWorkspaceSchemeAndPermissions(
    WorkspaceModel workspace,
    Map<String, dynamic> perms,
  ) async {
    await _firestore.collection('workspaces').doc(workspace.id).update({
      'roles': workspace.roles,
      'scheme': workspace.scheme,
      'rolePermissions': perms,
    });
  }

  Future<Map<String, dynamic>> getRolePermissions(String workspaceId) async {
    final doc = await _getDocCacheThenServer(
      _firestore.collection('workspaces').doc(workspaceId),
    );
    if (!doc.exists) return {};
    return rolePermissionsFromDoc(doc.data());
  }

  Stream<Map<String, dynamic>> watchRolePermissions(String workspaceId) {
    return _firestore
        .collection('workspaces')
        .doc(workspaceId)
        .snapshots()
        .map(
          (doc) => doc.exists ? rolePermissionsFromDoc(doc.data()) : const {},
        );
  }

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
      return UserModel.fromJson({...doc.data(), 'uid': doc.id});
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

  Future<int> getActiveMembersCountForRole(
    String workspaceId,
    String roleId,
  ) async {
    final snapshot = await _firestore
        .collection('workspaces')
        .doc(workspaceId)
        .collection('members')
        .where('roleId', isEqualTo: roleId)
        .count()
        .get()
        .withReadTimeout();
    return snapshot.count ?? 0;
  }

  /// Cascading batched delete of workspace, members, invites, tasks, and notifications.
  /// Deletes [workspaceId] with everything in it, client-side.
  ///
  /// Every delete is checked by the rules against the deleter's own
  /// membership, so [callerUid]'s member doc is deleted last, just before
  /// the workspace itself.
  Future<void> deleteWorkspace(String workspaceId, {String? callerUid}) async {
    final workspaceRef = _firestore.collection('workspaces').doc(workspaceId);
    final membersSnapshot = await workspaceRef
        .collection('members')
        .get()
        .withReadTimeout();
    final pendingSnapshot = await _firestore
        .collection('pending_assignments')
        .where('workspaceId', isEqualTo: workspaceId)
        .get()
        .withReadTimeout();
    final tasksSnapshot = await _firestore
        .collection('tasks')
        .where('workspaceId', isEqualTo: workspaceId)
        .get()
        .withReadTimeout();
    final notificationsSnapshot = await _firestore
        .collection('notifications')
        .where('workspaceId', isEqualTo: workspaceId)
        .get()
        .withReadTimeout();

    final members = [...membersSnapshot.docs]
      ..sort(
        (a, b) => (a.id == callerUid ? 1 : 0) - (b.id == callerUid ? 1 : 0),
      );
    final ops = <void Function(WriteBatch)>[
      for (final doc in pendingSnapshot.docs) (b) => b.delete(doc.reference),
      for (final doc in tasksSnapshot.docs) (b) => b.delete(doc.reference),
      for (final doc in notificationsSnapshot.docs)
        (b) => b.delete(doc.reference),
      for (final memberDoc in members) (b) => b.delete(memberDoc.reference),
      (b) => b.delete(workspaceRef),
    ];

    await FirestoreBatchHelper.runChunked(_firestore, ops, (b, op) => op(b));
  }

  Stream<List<PendingAssignmentModel>> watchPendingAssignments(String email) {
    final normalized = email.trim().toLowerCase();
    return _firestore
        .collection('pending_assignments')
        .where('email', isEqualTo: normalized)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => PendingAssignmentModel.fromJson({
                  ...doc.data(),
                  'id': doc.id,
                }),
              )
              .toList(),
        );
  }

  Future<PendingAssignmentModel?> getPendingAssignmentById(String id) async {
    final doc = await _getDocCacheThenServer(
      _firestore.collection('pending_assignments').doc(id),
    );
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return PendingAssignmentModel.fromJson({...data, 'id': doc.id});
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

  Stream<List<WorkspaceMemberModel>> watchWorkspaceMembers(String workspaceId) {
    return _firestore
        .collection('workspaces')
        .doc(workspaceId)
        .collection('members')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => WorkspaceMemberModel.fromJson({
                  ...doc.data(),
                  'uid': doc.id,
                }),
              )
              .toList(),
        );
  }

  Future<List<WorkspaceMemberModel>> getWorkspaceMembers(
    String workspaceId,
  ) async {
    final snapshot = await _firestore
        .collection('workspaces')
        .doc(workspaceId)
        .collection('members')
        .get()
        .withReadTimeout();
    return snapshot.docs
        .map(
          (doc) =>
              WorkspaceMemberModel.fromJson({...doc.data(), 'uid': doc.id}),
        )
        .toList();
  }

  Future<void> updateMemberRole(
    String workspaceId,
    String memberId,
    String? roleId,
  ) async {
    await _firestore
        .collection('workspaces')
        .doc(workspaceId)
        .collection('members')
        .doc(memberId)
        .update({'roleId': roleId});
  }

  Future<void> removeMemberFromWorkspace(
    String workspaceId,
    String memberId,
  ) async {
    // Membership lives only in the member doc; other users' legacy
    // users_workspaces docs are theirs to maintain (the rules forbid writing
    // them).
    await _firestore
        .collection('workspaces')
        .doc(workspaceId)
        .collection('members')
        .doc(memberId)
        .delete();
  }
}
