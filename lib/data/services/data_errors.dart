import 'package:flutter/foundation.dart';

/// The operation cannot run offline, and the server could not be reached.
class NeedsConnectionException implements Exception {
  const NeedsConnectionException(this.operation, [this.cause]);

  final String operation;
  final Object? cause;

  @override
  String toString() => 'NeedsConnectionException($operation, $cause)';
}

/// The operation needs a signed-in user and there is none.
class NotSignedInException implements Exception {
  const NotSignedInException();

  @override
  String toString() => 'NotSignedInException';
}

/// The user's role may delete the workspace, so they cannot simply leave:
/// another admin must remove them, or they delete the workspace.
class LeaveBlockedException implements Exception {
  const LeaveBlockedException(this.workspaceId, {required this.isLastAdmin});

  final String workspaceId;

  /// True when nobody else could manage the workspace after they left.
  final bool isLastAdmin;

  @override
  String toString() =>
      'LeaveBlockedException($workspaceId, isLastAdmin: $isLastAdmin)';
}

@immutable
class BlockingWorkspace {
  const BlockingWorkspace({
    required this.id,
    required this.name,
    required this.isLastAdmin,
  });

  final String id;
  final String name;
  final bool isLastAdmin;
}

/// The account still administers [workspaces]; each has to be handed over or
/// deleted before the account can go. Nothing was removed.
class AccountDeletionBlockedException implements Exception {
  const AccountDeletionBlockedException(this.workspaces);

  final List<BlockingWorkspace> workspaces;

  @override
  String toString() =>
      'AccountDeletionBlockedException(${workspaces.map((w) => w.id)})';
}

enum RoleAssignmentRefusal {
  /// Nobody changes their own role.
  ownRole,

  /// The role holds a permission the user lacks.
  roleExceedsYours,

  /// The member is an admin holding a permission the user lacks.
  memberIsProtected,
}

class RoleAssignmentException implements Exception {
  const RoleAssignmentException(this.reason);

  final RoleAssignmentRefusal reason;

  @override
  String toString() => 'RoleAssignmentException(${reason.name})';
}

enum RoleSaveRefusal {
  needsAdd,
  needsEdit,
  needsDelete,
  grantsUnheldPermission,
  ownRole,
  weakensAdmin,
  tooManyRoles,
  tooManyChanges,
}

/// Saving roles would be refused by the security rules, for [reason].
class RoleSaveException implements Exception {
  const RoleSaveException(this.reason);

  final RoleSaveRefusal reason;

  @override
  String toString() => 'RoleSaveException(${reason.name})';
}

/// Signing out offline discarded changes the server had not received yet.
class UnsyncedChangesDiscardedException implements Exception {
  const UnsyncedChangesDiscardedException();

  @override
  String toString() => 'UnsyncedChangesDiscardedException';
}
