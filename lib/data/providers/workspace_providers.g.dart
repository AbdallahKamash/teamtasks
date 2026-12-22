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

String _$workspacesHash() => r'52587ff6be681dfbf39aace0c39585e66de3ce1f';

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

String _$workspaceMembersHash() => r'04f91f7cc771eb42df30cdbcf394643447adfeda';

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

@ProviderFor(rolePermissions)
final rolePermissionsProvider = RolePermissionsFamily._();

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

String _$rolePermissionsHash() => r'889ce483fa15d61a8c6d7a839582dc4a0112f60d';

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
    r'2475e4fd996585675ee1f223b941eedcdc6a2669';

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

String _$workspaceByIdHash() => r'8a55a24f34451beabacdba0a7678ab53836594a1';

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

String _$workspaceContextHash() => r'0d5902d117949a0b50aef70e6e395942fdd10c61';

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

@ProviderFor(currentUserPermissions)
final currentUserPermissionsProvider = CurrentUserPermissionsProvider._();

final class CurrentUserPermissionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Permissions>,
          AsyncValue<Permissions>,
          AsyncValue<Permissions>
        >
    with $Provider<AsyncValue<Permissions>> {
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
    r'ae597cced6c4d833a2630c552b655c01fd64b704';
