import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/rxdart.dart';
import 'package:teamtasks/data/converters/firestore_mappers.dart';
import 'package:teamtasks/data/services/firestore_timeouts.dart';
import 'package:teamtasks/models/workspace_member_model.dart';

/// Workspace members: who belongs to which workspace, their roles, and removing them.
class MembershipRepository {
  MembershipRepository(this._firestore);

  final FirebaseFirestore _firestore;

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

  Stream<List<WorkspaceMemberModel>> watchWorkspaceMembers(String workspaceId) {
    return _firestore
        .collection('workspaces')
        .doc(workspaceId)
        .collection('members')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.toMember()).toList());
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
