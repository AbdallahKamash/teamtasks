// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'edit_workspace_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(EditWorkspaceViewModel)
final editWorkspaceViewModelProvider = EditWorkspaceViewModelFamily._();

final class EditWorkspaceViewModelProvider
    extends $NotifierProvider<EditWorkspaceViewModel, EditWorkspaceUiState> {
  EditWorkspaceViewModelProvider._({
    required EditWorkspaceViewModelFamily super.from,
    required WorkspaceModel super.argument,
  }) : super(
         retry: null,
         name: r'editWorkspaceViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$editWorkspaceViewModelHash();

  @override
  String toString() {
    return r'editWorkspaceViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  EditWorkspaceViewModel create() => EditWorkspaceViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EditWorkspaceUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EditWorkspaceUiState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is EditWorkspaceViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$editWorkspaceViewModelHash() =>
    r'01fd42a04c4ee628503a96ac9d5b0f1ed414d54f';

final class EditWorkspaceViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          EditWorkspaceViewModel,
          EditWorkspaceUiState,
          EditWorkspaceUiState,
          EditWorkspaceUiState,
          WorkspaceModel
        > {
  EditWorkspaceViewModelFamily._()
    : super(
        retry: null,
        name: r'editWorkspaceViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  EditWorkspaceViewModelProvider call(WorkspaceModel workspace) =>
      EditWorkspaceViewModelProvider._(argument: workspace, from: this);

  @override
  String toString() => r'editWorkspaceViewModelProvider';
}

abstract class _$EditWorkspaceViewModel
    extends $Notifier<EditWorkspaceUiState> {
  late final _$args = ref.$arg as WorkspaceModel;
  WorkspaceModel get workspace => _$args;

  EditWorkspaceUiState build(WorkspaceModel workspace);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<EditWorkspaceUiState, EditWorkspaceUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<EditWorkspaceUiState, EditWorkspaceUiState>,
              EditWorkspaceUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
