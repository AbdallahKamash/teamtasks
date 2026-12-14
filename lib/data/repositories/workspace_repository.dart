import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/rxdart.dart';
import 'package:teamtasks/data/converters/firestore_mappers.dart';
import 'package:teamtasks/data/services/firestore_batch_helper.dart';
import 'package:teamtasks/data/services/firestore_reads.dart';
import 'package:teamtasks/data/services/firestore_timeouts.dart';
import 'package:teamtasks/models/permissions_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/models/workspace_model.dart';

/// The workspace document itself: loading, creating, editing (details, roles and permissions) and deleting a workspace with everything in it.
class WorkspaceRepository {
  WorkspaceRepository(this._firestore);

  final FirebaseFirestore _firestore;

  static const int _whereInLimit = 30;

  Stream<List<WorkspaceModel>> watchWorkspacesByIds(List<String> workspaceIds) {
    if (workspaceIds.isEmpty) return Stream.value(const []);

    Stream<List<WorkspaceModel>> query(List<String> ids) => _firestore
        .collection('workspaces')
        .where(FieldPath.documentId, whereIn: ids)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) => doc.toWorkspace()).toList(),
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

  Future<WorkspaceModel?> getWorkspaceById(String id) async {
    final doc = await getDocCacheThenServer(
      _firestore.collection('workspaces').doc(id),
    );
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return doc.toWorkspace();
  }

  Stream<WorkspaceModel?> watchWorkspaceById(String id) {
    return _firestore.collection('workspaces').doc(id).snapshots().map((doc) {
      final data = doc.data();
      if (!doc.exists || data == null) return null;
      return doc.toWorkspace();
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
    final doc = await getDocCacheThenServer(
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
}
