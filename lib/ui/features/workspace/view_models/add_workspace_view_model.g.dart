// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_workspace_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AddWorkspaceViewModel)
final addWorkspaceViewModelProvider = AddWorkspaceViewModelProvider._();

final class AddWorkspaceViewModelProvider
    extends $NotifierProvider<AddWorkspaceViewModel, AddWorkspaceUiState> {
  AddWorkspaceViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'addWorkspaceViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$addWorkspaceViewModelHash();

  @$internal
  @override
  AddWorkspaceViewModel create() => AddWorkspaceViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AddWorkspaceUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AddWorkspaceUiState>(value),
    );
  }
}

String _$addWorkspaceViewModelHash() =>
    r'4a324aade6677507185f5ae91ab2846724e302d0';

abstract class _$AddWorkspaceViewModel extends $Notifier<AddWorkspaceUiState> {
  AddWorkspaceUiState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AddWorkspaceUiState, AddWorkspaceUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AddWorkspaceUiState, AddWorkspaceUiState>,
              AddWorkspaceUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
