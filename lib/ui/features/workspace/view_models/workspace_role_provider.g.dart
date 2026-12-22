// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workspace_role_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The user's role in [workspace], null while it is not known.
///
/// Comes from the user's own membership records, so it costs no listener per
/// workspace. Only one those do not tell about has its members read.

@ProviderFor(workspaceRole)
final workspaceRoleProvider = WorkspaceRoleFamily._();

/// The user's role in [workspace], null while it is not known.
///
/// Comes from the user's own membership records, so it costs no listener per
/// workspace. Only one those do not tell about has its members read.

final class WorkspaceRoleProvider
    extends $FunctionalProvider<WorkspaceRole?, WorkspaceRole?, WorkspaceRole?>
    with $Provider<WorkspaceRole?> {
  /// The user's role in [workspace], null while it is not known.
  ///
  /// Comes from the user's own membership records, so it costs no listener per
  /// workspace. Only one those do not tell about has its members read.
  WorkspaceRoleProvider._({
    required WorkspaceRoleFamily super.from,
    required WorkspaceModel super.argument,
  }) : super(
         retry: null,
         name: r'workspaceRoleProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$workspaceRoleHash();

  @override
  String toString() {
    return r'workspaceRoleProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<WorkspaceRole?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WorkspaceRole? create(Ref ref) {
    final argument = this.argument as WorkspaceModel;
    return workspaceRole(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkspaceRole? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkspaceRole?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WorkspaceRoleProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$workspaceRoleHash() => r'2b9cc437cb8a14053ca42a1cec027e8acb146fb0';

/// The user's role in [workspace], null while it is not known.
///
/// Comes from the user's own membership records, so it costs no listener per
/// workspace. Only one those do not tell about has its members read.

final class WorkspaceRoleFamily extends $Family
    with $FunctionalFamilyOverride<WorkspaceRole?, WorkspaceModel> {
  WorkspaceRoleFamily._()
    : super(
        retry: null,
        name: r'workspaceRoleProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The user's role in [workspace], null while it is not known.
  ///
  /// Comes from the user's own membership records, so it costs no listener per
  /// workspace. Only one those do not tell about has its members read.

  WorkspaceRoleProvider call(WorkspaceModel workspace) =>
      WorkspaceRoleProvider._(argument: workspace, from: this);

  @override
  String toString() => r'workspaceRoleProvider';
}
