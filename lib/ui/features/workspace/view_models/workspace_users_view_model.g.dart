// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workspace_users_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(WorkspaceUsersViewModel)
final workspaceUsersViewModelProvider = WorkspaceUsersViewModelFamily._();

final class WorkspaceUsersViewModelProvider
    extends $NotifierProvider<WorkspaceUsersViewModel, WorkspaceUsersUiState> {
  WorkspaceUsersViewModelProvider._({
    required WorkspaceUsersViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'workspaceUsersViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$workspaceUsersViewModelHash();

  @override
  String toString() {
    return r'workspaceUsersViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  WorkspaceUsersViewModel create() => WorkspaceUsersViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkspaceUsersUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkspaceUsersUiState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WorkspaceUsersViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$workspaceUsersViewModelHash() =>
    r'1666f60c6969ca6352ea64773f9d24c65535b6d9';

final class WorkspaceUsersViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          WorkspaceUsersViewModel,
          WorkspaceUsersUiState,
          WorkspaceUsersUiState,
          WorkspaceUsersUiState,
          String
        > {
  WorkspaceUsersViewModelFamily._()
    : super(
        retry: null,
        name: r'workspaceUsersViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  WorkspaceUsersViewModelProvider call(String workspaceId) =>
      WorkspaceUsersViewModelProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'workspaceUsersViewModelProvider';
}

abstract class _$WorkspaceUsersViewModel
    extends $Notifier<WorkspaceUsersUiState> {
  late final _$args = ref.$arg as String;
  String get workspaceId => _$args;

  WorkspaceUsersUiState build(String workspaceId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<WorkspaceUsersUiState, WorkspaceUsersUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<WorkspaceUsersUiState, WorkspaceUsersUiState>,
              WorkspaceUsersUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
