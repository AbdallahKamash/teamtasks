import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';
import 'package:teamtasks/data/converters/firestore_converters.dart';
import 'package:teamtasks/data/converters/firestore_mappers.dart';
import 'package:teamtasks/data/repositories/workspace_repository.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/data/services/firestore_timeouts.dart';
import 'package:teamtasks/data/services/firestore_write.dart';
import 'package:teamtasks/data/services/role_rules.dart';
import 'package:teamtasks/data/services/shared_queries.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';

/// What one snapshot says about the user's workspaces.
typedef WorkspaceIdsSnapshot = ({bool fromCache, List<String> ids});

/// The user's own membership records. [roleIds] has an entry for every
/// workspace whose record was read, null for a member without a role.
typedef _Memberships = ({
  bool fromCache,
  List<String> ids,
  Map<String, String?> roleIds,
});

/// Whether a snapshot may be believed. An empty cache looks the same as
/// belonging to no workspace, so only the server can say that.
bool shouldEmitWorkspaceIds({
  required bool fromCache,
  required List<String> ids,
}) => ids.isNotEmpty || !fromCache;

/// The ids worth showing from [snapshots], without repeats. When there is
/// nothing to show within [timeout], adds a [NeedsConnectionException] and
/// keeps listening, so the ids still arrive once the server is reached.
@visibleForTesting
Stream<List<String>> believableWorkspaceIds(
  Stream<WorkspaceIdsSnapshot> snapshots, {
  Duration timeout = kServerTimeout,
}) {
  late final StreamController<List<String>> controller;
  StreamSubscription<WorkspaceIdsSnapshot>? subscription;
  Timer? timer;
  List<String>? last;
  controller = StreamController<List<String>>(
    onListen: () {
      timer = Timer(
        timeout,
        () => controller.addError(
          const NeedsConnectionException('workspaces.list'),
        ),
      );
      subscription = snapshots.listen(
        (snapshot) {
          final (:fromCache, :ids) = snapshot;
          if (!shouldEmitWorkspaceIds(fromCache: fromCache, ids: ids)) return;
          timer?.cancel();
          if (listEquals(ids, last)) return;
          last = ids;
          controller.add(ids);
        },
        onError: (Object error, StackTrace stack) {
          timer?.cancel();
          controller.addError(error, stack);
        },
        onDone: () {
          timer?.cancel();
          unawaited(controller.close());
        },
      );
    },
    onCancel: () {
      timer?.cancel();
      return subscription?.cancel();
    },
  );
  return controller.stream;
}

/// Workspace members: who belongs to which workspace, their roles, and removing them.
class MembershipRepository {
  MembershipRepository(this._firestore);

  final FirebaseFirestore _firestore;
  final _shared = SharedQueries<_Memberships>();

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
  /// Falls back to the legacy `users_workspaces` doc while the query's index
  /// is still building. A refusal is an error, not a reason to fall back: it
  /// means the ID token is out of date, and hiding it would show the user an
  /// empty app instead of refreshing the token.
  ///
  /// Empty only when the server says so, see [believableWorkspaceIds].
  Stream<List<String>> watchWorkspaceIds(String userId) =>
      believableWorkspaceIds(
        _memberships(userId).map((m) => (fromCache: m.fromCache, ids: m.ids)),
      );

  /// The role of [userId] in each of their workspaces, by workspace id: null
  /// without a role, and no entry for a workspace whose membership record
  /// could not be read. Shares the listener of [watchWorkspaceIds].
  Stream<Map<String, String?>> watchMyRoleIds(String userId) =>
      _memberships(userId)
          .where(
            (m) => shouldEmitWorkspaceIds(fromCache: m.fromCache, ids: m.ids),
          )
          .map((m) => m.roleIds)
          .distinctByValue();

  Stream<_Memberships> _memberships(String userId) =>
      _shared.watch(userId, () => _openMemberships(userId));

  Stream<_Memberships> _openMemberships(String userId) {
    final legacy = _firestore
        .collection('users_workspaces')
        .doc(userId)
        // Metadata too: a server that confirms an empty cache changes only
        // that.
        .snapshots(includeMetadataChanges: true)
        .map<_Memberships>(
          (doc) => (
            fromCache: doc.metadata.isFromCache,
            ids: workspaceIdsFrom(doc.data()),
            roleIds: const {},
          ),
        );
    return _firestore
        .collectionGroup('members')
        .where('uid', isEqualTo: userId)
        .snapshots(includeMetadataChanges: true)
        .map<_Memberships>(
          (snapshot) => (
            fromCache: snapshot.metadata.isFromCache,
            ids: workspaceIdsFromMemberships(snapshot),
            roleIds: _roleIdsFrom(snapshot),
          ),
        )
        .onErrorResume((error, stackTrace) {
          if (_isIndexBuilding(error)) return legacy;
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

  static Map<String, String?> _roleIdsFrom(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) => {
    for (final doc in snapshot.docs)
      if (doc.reference.parent.parent case final workspace?)
        workspace.id: doc.toMember().roleId,
  };

  static bool _isIndexBuilding(Object error) =>
      error is FirebaseException && error.code == 'failed-precondition';

  /// Counted on the server: throws [NeedsConnectionException] offline.
  Future<int> getActiveMembersCountForRole(
    String workspaceId,
    String roleId,
  ) async {
    final snapshot = await requireServer(
      () => _members(
        workspaceId,
      ).where('roleId', isEqualTo: roleId).count().get(),
      operation: 'roles.usage',
    );
    return snapshot.count ?? 0;
  }

  Stream<List<WorkspaceMemberModel>> watchWorkspaceMembers(String workspaceId) {
    return _firestore
        .collection('workspaces')
        .doc(workspaceId)
        .collection('members')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.toMember()).toList())
        .distinctByValue();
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
    return snapshot.docs.map((doc) => doc.toMember()).toList();
  }

  Future<void> updateMemberRole(
    String workspaceId,
    String memberId,
    String? roleId,
  ) async {
    await awaitLocalCommit(
      _members(workspaceId).doc(memberId).update({'roleId': roleId}),
      operation: 'member.role',
    );
  }

  /// Removes someone else. Use [leaveWorkspace] for the signed-in user.
  Future<void> removeMemberFromWorkspace(
    String workspaceId,
    String memberId,
  ) async {
    // Membership lives only in the member doc; other users' legacy
    // users_workspaces docs are theirs to maintain (the rules forbid writing
    // them).
    await awaitLocalCommit(
      _members(workspaceId).doc(memberId).delete(),
      operation: 'member.remove',
    );
  }

  /// Ends the membership of [uid], the signed-in user.
  ///
  /// Throws [LeaveBlockedException] for admins, who have to hand the
  /// workspace over or delete it, and [NeedsConnectionException] offline,
  /// where that cannot be checked.
  Future<void> leaveWorkspace(String workspaceId, {required String uid}) async {
    final block = await leaveBlock(workspaceId, uid: uid);
    if (block != null) {
      throw LeaveBlockedException(workspaceId, isLastAdmin: block.isLastAdmin);
    }
    await awaitLocalCommit(
      leaveBatch(workspaceId, uid: uid).commit(),
      operation: 'workspace.leave',
    );
  }

  /// What keeps [uid] from leaving, or null when they may. The rules refuse
  /// it to anyone whose role may delete the workspace.
  Future<BlockingWorkspace?> leaveBlock(
    String workspaceId, {
    required String uid,
  }) async {
    const operation = 'workspace.leave';
    final workspace = await requireServer(
      () =>
          _firestore.collection('workspaces').doc(workspaceId).get(kFromServer),
      operation: operation,
    );
    final data = workspace.data();
    if (data == null) return null; // Only the membership is left of it.
    final permissions = WorkspaceRepository.rolePermissionsFromDoc(data);
    final members = await requireServer(
      () => _members(workspaceId).get(kFromServer),
      operation: operation,
    );
    String? roleOf(DocumentSnapshot<Map<String, dynamic>> doc) =>
        switch (doc.data()?['roleId']) {
          final String role => role,
          _ => null,
        };
    final admins = {
      for (final doc in members.docs)
        if (isAdminRole(permissions, roleOf(doc))) doc.id,
    };
    if (!admins.contains(uid)) return null;
    return BlockingWorkspace(
      id: workspaceId,
      name: workspace.toWorkspace().name,
      isLastAdmin: admins.length == 1,
    );
  }

  /// Deletes the membership and the user's own legacy index entry together.
  WriteBatch leaveBatch(String workspaceId, {required String uid}) =>
      _firestore.batch()
        ..delete(_members(workspaceId).doc(uid))
        ..set(_firestore.collection('users_workspaces').doc(uid), {
          'workspaces': FieldValue.arrayRemove([
            {'workspaceId': workspaceId},
          ]),
        }, SetOptions(merge: true));

  CollectionReference<Map<String, dynamic>> _members(String workspaceId) =>
      _firestore
          .collection('workspaces')
          .doc(workspaceId)
          .collection('members');
}
