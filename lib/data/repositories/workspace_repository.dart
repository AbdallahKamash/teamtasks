import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/rxdart.dart';
import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/data/converters/firestore_mappers.dart';
import 'package:teamtasks/data/services/firestore_batch_helper.dart';
import 'package:teamtasks/data/services/firestore_reads.dart';
import 'package:teamtasks/data/services/firestore_write.dart';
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
      return query(workspaceIds).map(newestFirst).distinctByValue();
    }

    final chunks = FirestoreBatchHelper.chunk(workspaceIds, _whereInLimit);
    return Rx.combineLatestList(
      chunks.map(query),
    ).map((lists) => newestFirst(lists.expand((l) => l))).distinctByValue();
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
    // Works offline: Firestore sends the batch, then whatever the user adds
    // to the new workspace, in that order.
    await awaitLocalCommit(batch.commit(), operation: 'workspace.create');

    return workspaceRef.id;
  }

  /// Saves the details screen's fields only (name, description, color,
  /// logo), so roles or permissions changed meanwhile are not overwritten.
  Future<void> updateWorkspace(WorkspaceModel workspace) async {
    await awaitLocalCommit(
      _firestore.collection('workspaces').doc(workspace.id).update({
        'name': workspace.name,
        'description': workspace.description,
        'color': workspace.color,
        'logoUrl': workspace.logoUrl,
      }),
      operation: 'workspace.edit',
    );
  }

  /// Atomically updates roles, org-chart scheme, and rolePermissions together.
  /// Saves the roles screen's fields only (roles, hierarchy, permissions),
  /// so a name or description changed meanwhile is not overwritten.
  Future<void> updateWorkspaceSchemeAndPermissions(
    WorkspaceModel workspace,
    Map<String, dynamic> perms,
  ) async {
    await awaitLocalCommit(
      _firestore.collection('workspaces').doc(workspace.id).update({
        'roles': workspace.roles,
        'scheme': workspace.scheme,
        'rolePermissions': perms,
      }),
      operation: 'workspace.roles',
    );
  }

  Stream<Map<String, dynamic>> watchRolePermissions(String workspaceId) {
    return _firestore
        .collection('workspaces')
        .doc(workspaceId)
        .snapshots()
        .map(
          (doc) => doc.exists
              ? rolePermissionsFromDoc(doc.data())
              : const <String, dynamic>{},
        )
        .distinctByValue();
  }

  /// Deletes [workspaceId] with everything in it that [callerUid], the
  /// signed-in user, may delete. Other people's notifications stay behind:
  /// only their recipient can read or delete them.
  ///
  /// Every delete is checked against the caller's own membership, so it goes
  /// in the last batch together with the workspace. As many other members as
  /// fit go with it, because removing an admin is only certain to be allowed
  /// when the workspace goes at the same time.
  ///
  /// Throws [NeedsConnectionException] offline, where the cache cannot say
  /// what there is to delete.
  Future<void> deleteWorkspace(
    String workspaceId, {
    required String callerUid,
  }) async {
    final workspaceRef = _firestore.collection('workspaces').doc(workspaceId);
    Future<List<DocumentReference<Map<String, dynamic>>>> refs(
      Query<Map<String, dynamic>> query,
    ) async {
      final snapshot = await requireServer(
        () => query.get(kFromServer),
        operation: 'workspace.delete',
      );
      return [for (final doc in snapshot.docs) doc.reference];
    }

    final [invites, tasks, notifications, members] = await Future.wait([
      refs(
        _firestore
            .collection('pending_assignments')
            .where('workspaceId', isEqualTo: workspaceId),
      ),
      refs(
        _firestore
            .collection('tasks')
            .where('workspaceId', isEqualTo: workspaceId),
      ),
      refs(
        _firestore
            .collection('notifications')
            .where('userId', isEqualTo: callerUid)
            .where('workspaceId', isEqualTo: workspaceId),
      ),
      refs(workspaceRef.collection('members')),
    ]);

    final others = members.where((ref) => ref.id != callerUid).toList();
    final fitting = FirestoreBatchHelper.maxBatchSize - 2;
    final early = others.skip(fitting);
    await commitInChunks(_firestore, [
      for (final ref in [...invites, ...tasks, ...notifications, ...early])
        (batch) => batch.delete(ref),
    ], operation: 'workspace.delete');

    final last = _firestore.batch();
    for (final ref in others.take(fitting)) {
      last.delete(ref);
    }
    last
      ..delete(workspaceRef.collection('members').doc(callerUid))
      ..delete(workspaceRef);
    await awaitLocalCommit(last.commit(), operation: 'workspace.delete');
  }
}
