// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workspace_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(workspaceIds)
final workspaceIdsProvider = WorkspaceIdsProvider._();

final class WorkspaceIdsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          Stream<List<String>>
        >
    with $FutureModifier<List<String>>, $StreamProvider<List<String>> {
  WorkspaceIdsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workspaceIdsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workspaceIdsHash();

  @$internal
  @override
  $StreamProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<String>> create(Ref ref) {
    return workspaceIds(ref);
  }
}

String _$workspaceIdsHash() => r'3960c35f8ebaf07292c53e8b3e0f6e1d125efddf';

/// The current user's role id in each of their workspaces, by workspace id.
/// Null is a member without a role; a missing entry means it is not known
/// here. Reads the listener of [workspaceIdsProvider], so it costs nothing.

@ProviderFor(myRoleIds)
final myRoleIdsProvider = MyRoleIdsProvider._();

/// The current user's role id in each of their workspaces, by workspace id.
/// Null is a member without a role; a missing entry means it is not known
/// here. Reads the listener of [workspaceIdsProvider], so it costs nothing.

final class MyRoleIdsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, String?>>,
          Map<String, String?>,
          Stream<Map<String, String?>>
        >
    with
        $FutureModifier<Map<String, String?>>,
        $StreamProvider<Map<String, String?>> {
  /// The current user's role id in each of their workspaces, by workspace id.
  /// Null is a member without a role; a missing entry means it is not known
  /// here. Reads the listener of [workspaceIdsProvider], so it costs nothing.
  MyRoleIdsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myRoleIdsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myRoleIdsHash();

  @$internal
  @override
  $StreamProviderElement<Map<String, String?>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<String, String?>> create(Ref ref) {
    return myRoleIds(ref);
  }
}

String _$myRoleIdsHash() => r'6bc5cecb8448168b60d47cb64183ab6fb716c66d';

@ProviderFor(workspaces)
final workspacesProvider = WorkspacesProvider._();

final class WorkspacesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<WorkspaceModel>>,
          List<WorkspaceModel>,
          Stream<List<WorkspaceModel>>
        >
    with
        $FutureModifier<List<WorkspaceModel>>,
        $StreamProvider<List<WorkspaceModel>> {
  WorkspacesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workspacesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workspacesHash();

  @$internal
  @override
  $StreamProviderElement<List<WorkspaceModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<WorkspaceModel>> create(Ref ref) {
    return workspaces(ref);
  }
}

String _$workspacesHash() => r'9b599e0659ccb6c1f1c292cb73c3625a1454c74e';

@ProviderFor(SelectedWorkspaceId)
final selectedWorkspaceIdProvider = SelectedWorkspaceIdProvider._();

final class SelectedWorkspaceIdProvider
    extends $NotifierProvider<SelectedWorkspaceId, String?> {
  SelectedWorkspaceIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedWorkspaceIdProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedWorkspaceIdHash();

  @$internal
  @override
  SelectedWorkspaceId create() => SelectedWorkspaceId();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$selectedWorkspaceIdHash() =>
    r'480b5eb65a9c77f0d9bdeacf6a37238722d73dc9';

abstract class _$SelectedWorkspaceId extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(selectedWorkspace)
final selectedWorkspaceProvider = SelectedWorkspaceProvider._();

final class SelectedWorkspaceProvider
    extends
        $FunctionalProvider<WorkspaceModel?, WorkspaceModel?, WorkspaceModel?>
    with $Provider<WorkspaceModel?> {
  SelectedWorkspaceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedWorkspaceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedWorkspaceHash();

  @$internal
  @override
  $ProviderElement<WorkspaceModel?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WorkspaceModel? create(Ref ref) {
    return selectedWorkspace(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkspaceModel? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkspaceModel?>(value),
    );
  }
}

String _$selectedWorkspaceHash() => r'47b7fdc84d7fa201315f32d0375c440a190567ee';

/// Tells apart the three cases in which [selectedWorkspaceProvider] is null.

@ProviderFor(workspaceSelection)
final workspaceSelectionProvider = WorkspaceSelectionProvider._();

/// Tells apart the three cases in which [selectedWorkspaceProvider] is null.

final class WorkspaceSelectionProvider
    extends
        $FunctionalProvider<
          WorkspaceSelection,
          WorkspaceSelection,
          WorkspaceSelection
        >
    with $Provider<WorkspaceSelection> {
  /// Tells apart the three cases in which [selectedWorkspaceProvider] is null.
  WorkspaceSelectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workspaceSelectionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workspaceSelectionHash();

  @$internal
  @override
  $ProviderElement<WorkspaceSelection> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WorkspaceSelection create(Ref ref) {
    return workspaceSelection(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkspaceSelection value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkspaceSelection>(value),
    );
  }
}

String _$workspaceSelectionHash() =>
    r'841ecd6d9151b6bb4688512d0badbeecb65ba79f';

@ProviderFor(workspaceMembers)
final workspaceMembersProvider = WorkspaceMembersFamily._();

final class WorkspaceMembersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<WorkspaceMemberModel>>,
          List<WorkspaceMemberModel>,
          Stream<List<WorkspaceMemberModel>>
        >
    with
        $FutureModifier<List<WorkspaceMemberModel>>,
        $StreamProvider<List<WorkspaceMemberModel>> {
  WorkspaceMembersProvider._({
    required WorkspaceMembersFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'workspaceMembersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$workspaceMembersHash();

  @override
  String toString() {
    return r'workspaceMembersProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<WorkspaceMemberModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<WorkspaceMemberModel>> create(Ref ref) {
    final argument = this.argument as String;
    return workspaceMembers(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is WorkspaceMembersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$workspaceMembersHash() => r'70658dcdbed8edcf01e28b8fcda62e5a50a71503';

final class WorkspaceMembersFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<WorkspaceMemberModel>>, String> {
  WorkspaceMembersFamily._()
    : super(
        retry: null,
        name: r'workspaceMembersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  WorkspaceMembersProvider call(String workspaceId) =>
      WorkspaceMembersProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'workspaceMembersProvider';
}

/// What each role of [workspaceId] allows, by role id. Read from the listener
/// of [workspacesProvider] when the workspace is in that list.

@ProviderFor(rolePermissions)
final rolePermissionsProvider = RolePermissionsFamily._();

/// What each role of [workspaceId] allows, by role id. Read from the listener
/// of [workspacesProvider] when the workspace is in that list.

final class RolePermissionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, dynamic>>,
          Map<String, dynamic>,
          Stream<Map<String, dynamic>>
        >
    with
        $FutureModifier<Map<String, dynamic>>,
        $StreamProvider<Map<String, dynamic>> {
  /// What each role of [workspaceId] allows, by role id. Read from the listener
  /// of [workspacesProvider] when the workspace is in that list.
  RolePermissionsProvider._({
    required RolePermissionsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'rolePermissionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$rolePermissionsHash();

  @override
  String toString() {
    return r'rolePermissionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Map<String, dynamic>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<String, dynamic>> create(Ref ref) {
    final argument = this.argument as String;
    return rolePermissions(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RolePermissionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$rolePermissionsHash() => r'62a8809412f8b9de810d65522b5084296cdd452c';

/// What each role of [workspaceId] allows, by role id. Read from the listener
/// of [workspacesProvider] when the workspace is in that list.

final class RolePermissionsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Map<String, dynamic>>, String> {
  RolePermissionsFamily._()
    : super(
        retry: null,
        name: r'rolePermissionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What each role of [workspaceId] allows, by role id. Read from the listener
  /// of [workspacesProvider] when the workspace is in that list.

  RolePermissionsProvider call(String workspaceId) =>
      RolePermissionsProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'rolePermissionsProvider';
}

@ProviderFor(pendingAssignments)
final pendingAssignmentsProvider = PendingAssignmentsProvider._();

final class PendingAssignmentsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PendingAssignmentModel>>,
          List<PendingAssignmentModel>,
          Stream<List<PendingAssignmentModel>>
        >
    with
        $FutureModifier<List<PendingAssignmentModel>>,
        $StreamProvider<List<PendingAssignmentModel>> {
  PendingAssignmentsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingAssignmentsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingAssignmentsHash();

  @$internal
  @override
  $StreamProviderElement<List<PendingAssignmentModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<PendingAssignmentModel>> create(Ref ref) {
    return pendingAssignments(ref);
  }
}

String _$pendingAssignmentsHash() =>
    r'7cb60f2ec4f3c834abcb7bf6071f47db10006389';

@ProviderFor(workspaceById)
final workspaceByIdProvider = WorkspaceByIdFamily._();

final class WorkspaceByIdProvider
    extends
        $FunctionalProvider<
          AsyncValue<WorkspaceModel?>,
          WorkspaceModel?,
          FutureOr<WorkspaceModel?>
        >
    with $FutureModifier<WorkspaceModel?>, $FutureProvider<WorkspaceModel?> {
  WorkspaceByIdProvider._({
    required WorkspaceByIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'workspaceByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$workspaceByIdHash();

  @override
  String toString() {
    return r'workspaceByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<WorkspaceModel?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<WorkspaceModel?> create(Ref ref) {
    final argument = this.argument as String;
    return workspaceById(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is WorkspaceByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$workspaceByIdHash() => r'8597d5b38034e8ff1008896444802940facbf7b0';

final class WorkspaceByIdFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<WorkspaceModel?>, String> {
  WorkspaceByIdFamily._()
    : super(
        retry: null,
        name: r'workspaceByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  WorkspaceByIdProvider call(String workspaceId) =>
      WorkspaceByIdProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'workspaceByIdProvider';
}

/// Everything needed to act in [workspaceId], live, for any workspace the user
/// belongs to. Task screens use the task's own workspace here, because a task
/// opened from a notification need not be in the selected one.

@ProviderFor(workspaceContext)
final workspaceContextProvider = WorkspaceContextFamily._();

/// Everything needed to act in [workspaceId], live, for any workspace the user
/// belongs to. Task screens use the task's own workspace here, because a task
/// opened from a notification need not be in the selected one.

final class WorkspaceContextProvider
    extends
        $FunctionalProvider<
          AsyncValue<WorkspaceContext>,
          WorkspaceContext,
          FutureOr<WorkspaceContext>
        >
    with $FutureModifier<WorkspaceContext>, $FutureProvider<WorkspaceContext> {
  /// Everything needed to act in [workspaceId], live, for any workspace the user
  /// belongs to. Task screens use the task's own workspace here, because a task
  /// opened from a notification need not be in the selected one.
  WorkspaceContextProvider._({
    required WorkspaceContextFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'workspaceContextProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$workspaceContextHash();

  @override
  String toString() {
    return r'workspaceContextProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<WorkspaceContext> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<WorkspaceContext> create(Ref ref) {
    final argument = this.argument as String;
    return workspaceContext(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is WorkspaceContextProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$workspaceContextHash() => r'73919c3a27d523fd246fab96d33d949c33c7ea06';

/// Everything needed to act in [workspaceId], live, for any workspace the user
/// belongs to. Task screens use the task's own workspace here, because a task
/// opened from a notification need not be in the selected one.

final class WorkspaceContextFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<WorkspaceContext>, String> {
  WorkspaceContextFamily._()
    : super(
        retry: _noRetry,
        name: r'workspaceContextProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Everything needed to act in [workspaceId], live, for any workspace the user
  /// belongs to. Task screens use the task's own workspace here, because a task
  /// opened from a notification need not be in the selected one.

  WorkspaceContextProvider call(String workspaceId) =>
      WorkspaceContextProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'workspaceContextProvider';
}

@ProviderFor(_liveWorkspace)
final _liveWorkspaceProvider = _LiveWorkspaceFamily._();

final class _LiveWorkspaceProvider
    extends
        $FunctionalProvider<
          AsyncValue<WorkspaceModel?>,
          WorkspaceModel?,
          Stream<WorkspaceModel?>
        >
    with $FutureModifier<WorkspaceModel?>, $StreamProvider<WorkspaceModel?> {
  _LiveWorkspaceProvider._({
    required _LiveWorkspaceFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'_liveWorkspaceProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$_liveWorkspaceHash();

  @override
  String toString() {
    return r'_liveWorkspaceProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<WorkspaceModel?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<WorkspaceModel?> create(Ref ref) {
    final argument = this.argument as String;
    return _liveWorkspace(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is _LiveWorkspaceProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$_liveWorkspaceHash() => r'f7f88c57b6b49cd0afac8f58faeec24a38c6ab31';

final class _LiveWorkspaceFamily extends $Family
    with $FunctionalFamilyOverride<Stream<WorkspaceModel?>, String> {
  _LiveWorkspaceFamily._()
    : super(
        retry: null,
        name: r'_liveWorkspaceProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  _LiveWorkspaceProvider call(String workspaceId) =>
      _LiveWorkspaceProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'_liveWorkspaceProvider';
}

/// What the current user may do in the selected workspace.

@ProviderFor(currentUserPermissions)
final currentUserPermissionsProvider = CurrentUserPermissionsProvider._();

/// What the current user may do in the selected workspace.

final class CurrentUserPermissionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Permissions>,
          AsyncValue<Permissions>,
          AsyncValue<Permissions>
        >
    with $Provider<AsyncValue<Permissions>> {
  /// What the current user may do in the selected workspace.
  CurrentUserPermissionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserPermissionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserPermissionsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<Permissions>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<Permissions> create(Ref ref) {
    return currentUserPermissions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<Permissions> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<Permissions>>(value),
    );
  }
}

String _$currentUserPermissionsHash() =>
    r'b1778a182b4eaa127ac5b43e2257360d2ab1f99c';
