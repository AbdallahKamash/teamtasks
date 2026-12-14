// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workspace_scheme_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(WorkspaceSchemeViewModel)
final workspaceSchemeViewModelProvider = WorkspaceSchemeViewModelFamily._();

final class WorkspaceSchemeViewModelProvider
    extends
        $NotifierProvider<WorkspaceSchemeViewModel, WorkspaceSchemeUiState> {
  WorkspaceSchemeViewModelProvider._({
    required WorkspaceSchemeViewModelFamily super.from,
    required WorkspaceModel super.argument,
  }) : super(
         retry: null,
         name: r'workspaceSchemeViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$workspaceSchemeViewModelHash();

  @override
  String toString() {
    return r'workspaceSchemeViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  WorkspaceSchemeViewModel create() => WorkspaceSchemeViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkspaceSchemeUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkspaceSchemeUiState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WorkspaceSchemeViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$workspaceSchemeViewModelHash() =>
    r'cda81c87c26728989564b4523e2979b58acf76c1';

final class WorkspaceSchemeViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          WorkspaceSchemeViewModel,
          WorkspaceSchemeUiState,
          WorkspaceSchemeUiState,
          WorkspaceSchemeUiState,
          WorkspaceModel
        > {
  WorkspaceSchemeViewModelFamily._()
    : super(
        retry: null,
        name: r'workspaceSchemeViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  WorkspaceSchemeViewModelProvider call(WorkspaceModel workspace) =>
      WorkspaceSchemeViewModelProvider._(argument: workspace, from: this);

  @override
  String toString() => r'workspaceSchemeViewModelProvider';
}

abstract class _$WorkspaceSchemeViewModel
    extends $Notifier<WorkspaceSchemeUiState> {
  late final _$args = ref.$arg as WorkspaceModel;
  WorkspaceModel get workspace => _$args;

  WorkspaceSchemeUiState build(WorkspaceModel workspace);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<WorkspaceSchemeUiState, WorkspaceSchemeUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<WorkspaceSchemeUiState, WorkspaceSchemeUiState>,
              WorkspaceSchemeUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
