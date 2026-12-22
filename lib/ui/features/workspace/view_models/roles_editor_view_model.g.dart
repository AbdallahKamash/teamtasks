// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'roles_editor_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Edits the roles of a workspace: their names, who reports to whom and what
/// each may do. Nothing is written before [save].
///
/// Follows the workspace live. It listens instead of watching, so that new
/// data and a refresh are merged into the edits and never replace them.

@ProviderFor(RolesEditorViewModel)
final rolesEditorViewModelProvider = RolesEditorViewModelFamily._();

/// Edits the roles of a workspace: their names, who reports to whom and what
/// each may do. Nothing is written before [save].
///
/// Follows the workspace live. It listens instead of watching, so that new
/// data and a refresh are merged into the edits and never replace them.
final class RolesEditorViewModelProvider
    extends $NotifierProvider<RolesEditorViewModel, RolesEditorState> {
  /// Edits the roles of a workspace: their names, who reports to whom and what
  /// each may do. Nothing is written before [save].
  ///
  /// Follows the workspace live. It listens instead of watching, so that new
  /// data and a refresh are merged into the edits and never replace them.
  RolesEditorViewModelProvider._({
    required RolesEditorViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'rolesEditorViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$rolesEditorViewModelHash();

  @override
  String toString() {
    return r'rolesEditorViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  RolesEditorViewModel create() => RolesEditorViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RolesEditorState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RolesEditorState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RolesEditorViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$rolesEditorViewModelHash() =>
    r'97abb022200c4d9f2a4a4100e34dfdce9047c2bc';

/// Edits the roles of a workspace: their names, who reports to whom and what
/// each may do. Nothing is written before [save].
///
/// Follows the workspace live. It listens instead of watching, so that new
/// data and a refresh are merged into the edits and never replace them.

final class RolesEditorViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          RolesEditorViewModel,
          RolesEditorState,
          RolesEditorState,
          RolesEditorState,
          String
        > {
  RolesEditorViewModelFamily._()
    : super(
        retry: null,
        name: r'rolesEditorViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Edits the roles of a workspace: their names, who reports to whom and what
  /// each may do. Nothing is written before [save].
  ///
  /// Follows the workspace live. It listens instead of watching, so that new
  /// data and a refresh are merged into the edits and never replace them.

  RolesEditorViewModelProvider call(String workspaceId) =>
      RolesEditorViewModelProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'rolesEditorViewModelProvider';
}

/// Edits the roles of a workspace: their names, who reports to whom and what
/// each may do. Nothing is written before [save].
///
/// Follows the workspace live. It listens instead of watching, so that new
/// data and a refresh are merged into the edits and never replace them.

abstract class _$RolesEditorViewModel extends $Notifier<RolesEditorState> {
  late final _$args = ref.$arg as String;
  String get workspaceId => _$args;

  RolesEditorState build(String workspaceId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RolesEditorState, RolesEditorState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RolesEditorState, RolesEditorState>,
              RolesEditorState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
