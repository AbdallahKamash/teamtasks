import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/rxdart.dart';
import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/data/converters/firestore_mappers.dart';
import 'package:teamtasks/data/services/firestore_batch_helper.dart';
import 'package:teamtasks/data/services/firestore_reads.dart';
import 'package:teamtasks/data/services/firestore_write.dart';
import 'package:teamtasks/data/services/shared_queries.dart';
import 'package:teamtasks/domain/models/permissions_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';

/// What is read from a workspace document.
typedef _WorkspaceDoc = ({
  WorkspaceModel workspace,
  Map<String, dynamic> rolePermissions,
});

/// The workspace document itself: loading, creating, editing (details, roles and permissions) and deleting a workspace with everything in it.
class WorkspaceRepository {
  WorkspaceRepository(this._firestore);

  final FirebaseFirestore _firestore;

  static const int _whereInLimit = 30;

  final _shared = SharedQueries<List<_WorkspaceDoc>>();

  /// The workspaces [workspaceIds], newest first. One that does not exist is
  /// left out.
  Stream<List<WorkspaceModel>> watchWorkspacesByIds(List<String> workspaceIds) {
    if (workspaceIds.isEmpty) return Stream.value(const []);
    return _watchDocs(workspaceIds)
        .map(
          (docs) =>
              [for (final doc in docs) doc.workspace]
                ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
        )
        .distinctByValue();
  }

  /// The documents of [ids]. Everything read from the same set of documents
  /// shares one listener.
  Stream<List<_WorkspaceDoc>> _watchDocs(List<String> ids) =>
      _shared.watch(ids.join('|'), () {
        final parts = [
          for (final part in FirestoreBatchHelper.chunk(ids, _whereInLimit))
            _firestore
                .collection('workspaces')
                .where(FieldPath.documentId, whereIn: part)
                .snapshots()
                .map(
                  (snapshot) => [
                    for (final doc in snapshot.docs)
                      (
                        workspace: doc.toWorkspace(),
                        rolePermissions: rolePermissionsFromDoc(doc.data()),
                      ),
                  ],
                ),
        ];
        if (parts.length == 1) return parts.single;
        return Rx.combineLatestList(
          parts,
        ).map((lists) => [for (final list in lists) ...list]);
      });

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

  /// What each role of [workspaceId] allows, by role id. Empty when there is
  /// no such workspace.
  ///
  /// Pass the ids given to [watchWorkspacesByIds] as [among] to read it from
  /// the listener of that list. A workspace the list does not have (yet) then
  /// gives no value.
  Stream<Map<String, dynamic>> watchRolePermissions(
    String workspaceId, {
    List<String>? among,
  }) => _watchDocs(among ?? [workspaceId])
      .map(
        (docs) =>
            docs
                .where((doc) => doc.workspace.id == workspaceId)
                .firstOrNull
                ?.rolePermissions ??
            (among == null ? const <String, dynamic>{} : null),
      )
      .whereNotNull()
      .distinctByValue();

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
