// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The current user's role in [workspaceId]; null without one, or while it
/// loads.

@ProviderFor(myRoleId)
final myRoleIdProvider = MyRoleIdFamily._();

/// The current user's role in [workspaceId]; null without one, or while it
/// loads.

final class MyRoleIdProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// The current user's role in [workspaceId]; null without one, or while it
  /// loads.
  MyRoleIdProvider._({
    required MyRoleIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'myRoleIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$myRoleIdHash();

  @override
  String toString() {
    return r'myRoleIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    final argument = this.argument as String;
    return myRoleId(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is MyRoleIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$myRoleIdHash() => r'7d752dd286168d410e0bbd8de2314075d89b7b48';

/// The current user's role in [workspaceId]; null without one, or while it
/// loads.

final class MyRoleIdFamily extends $Family
    with $FunctionalFamilyOverride<String?, String> {
  MyRoleIdFamily._()
    : super(
        retry: null,
        name: r'myRoleIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The current user's role in [workspaceId]; null without one, or while it
  /// loads.

  MyRoleIdProvider call(String workspaceId) =>
      MyRoleIdProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'myRoleIdProvider';
}

/// Role id -> name of the roles the current user may assign to a member or
/// invite someone into: those granting nothing the user lacks. Empty while
/// loading. Whether they may invite or assign at all is a separate
/// permission (`people_add`, `people_edit`).

@ProviderFor(assignableRoles)
final assignableRolesProvider = AssignableRolesFamily._();

/// Role id -> name of the roles the current user may assign to a member or
/// invite someone into: those granting nothing the user lacks. Empty while
/// loading. Whether they may invite or assign at all is a separate
/// permission (`people_add`, `people_edit`).

final class AssignableRolesProvider
    extends
        $FunctionalProvider<
          Map<String, String>,
          Map<String, String>,
          Map<String, String>
        >
    with $Provider<Map<String, String>> {
  /// Role id -> name of the roles the current user may assign to a member or
  /// invite someone into: those granting nothing the user lacks. Empty while
  /// loading. Whether they may invite or assign at all is a separate
  /// permission (`people_add`, `people_edit`).
  AssignableRolesProvider._({
    required AssignableRolesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'assignableRolesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$assignableRolesHash();

  @override
  String toString() {
    return r'assignableRolesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<Map<String, String>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Map<String, String> create(Ref ref) {
    final argument = this.argument as String;
    return assignableRoles(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, String>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AssignableRolesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$assignableRolesHash() => r'8f625d7bb008c1ae448183752ec97ad8bc3342f0';

/// Role id -> name of the roles the current user may assign to a member or
/// invite someone into: those granting nothing the user lacks. Empty while
/// loading. Whether they may invite or assign at all is a separate
/// permission (`people_add`, `people_edit`).

final class AssignableRolesFamily extends $Family
    with $FunctionalFamilyOverride<Map<String, String>, String> {
  AssignableRolesFamily._()
    : super(
        retry: null,
        name: r'assignableRolesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Role id -> name of the roles the current user may assign to a member or
  /// invite someone into: those granting nothing the user lacks. Empty while
  /// loading. Whether they may invite or assign at all is a separate
  /// permission (`people_add`, `people_edit`).

  AssignableRolesProvider call(String workspaceId) =>
      AssignableRolesProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'assignableRolesProvider';
}

/// Open invitations into [workspaceId], newest first. Empty for members the
/// rules do not let see them.

@ProviderFor(sentInvitations)
final sentInvitationsProvider = SentInvitationsFamily._();

/// Open invitations into [workspaceId], newest first. Empty for members the
/// rules do not let see them.

final class SentInvitationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PendingAssignmentModel>>,
          List<PendingAssignmentModel>,
          Stream<List<PendingAssignmentModel>>
        >
    with
        $FutureModifier<List<PendingAssignmentModel>>,
        $StreamProvider<List<PendingAssignmentModel>> {
  /// Open invitations into [workspaceId], newest first. Empty for members the
  /// rules do not let see them.
  SentInvitationsProvider._({
    required SentInvitationsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'sentInvitationsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$sentInvitationsHash();

  @override
  String toString() {
    return r'sentInvitationsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<PendingAssignmentModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<PendingAssignmentModel>> create(Ref ref) {
    final argument = this.argument as String;
    return sentInvitations(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SentInvitationsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sentInvitationsHash() => r'79ab0080c2e3e33cffe57dd3c3be0ab5c5c50b6f';

/// Open invitations into [workspaceId], newest first. Empty for members the
/// rules do not let see them.

final class SentInvitationsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<PendingAssignmentModel>>,
          String
        > {
  SentInvitationsFamily._()
    : super(
        retry: null,
        name: r'sentInvitationsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Open invitations into [workspaceId], newest first. Empty for members the
  /// rules do not let see them.

  SentInvitationsProvider call(String workspaceId) =>
      SentInvitationsProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'sentInvitationsProvider';
}
