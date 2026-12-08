// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workspace_switcher_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(WorkspaceSwitcherViewModel)
final workspaceSwitcherViewModelProvider =
    WorkspaceSwitcherViewModelProvider._();

final class WorkspaceSwitcherViewModelProvider
    extends
        $NotifierProvider<WorkspaceSwitcherViewModel, WorkspaceSwitcherState> {
  WorkspaceSwitcherViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workspaceSwitcherViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workspaceSwitcherViewModelHash();

  @$internal
  @override
  WorkspaceSwitcherViewModel create() => WorkspaceSwitcherViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkspaceSwitcherState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkspaceSwitcherState>(value),
    );
  }
}

String _$workspaceSwitcherViewModelHash() =>
    r'c3483d63d2ac5ee8251703fbe81c408abe347d32';

abstract class _$WorkspaceSwitcherViewModel
    extends $Notifier<WorkspaceSwitcherState> {
  WorkspaceSwitcherState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<WorkspaceSwitcherState, WorkspaceSwitcherState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<WorkspaceSwitcherState, WorkspaceSwitcherState>,
              WorkspaceSwitcherState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
