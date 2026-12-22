// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workspace_form_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Creates a workspace, or saves the one with [workspaceId]. The state is
/// whether that is going on.

@ProviderFor(WorkspaceFormViewModel)
final workspaceFormViewModelProvider = WorkspaceFormViewModelFamily._();

/// Creates a workspace, or saves the one with [workspaceId]. The state is
/// whether that is going on.
final class WorkspaceFormViewModelProvider
    extends $NotifierProvider<WorkspaceFormViewModel, bool> {
  /// Creates a workspace, or saves the one with [workspaceId]. The state is
  /// whether that is going on.
  WorkspaceFormViewModelProvider._({
    required WorkspaceFormViewModelFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'workspaceFormViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$workspaceFormViewModelHash();

  @override
  String toString() {
    return r'workspaceFormViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  WorkspaceFormViewModel create() => WorkspaceFormViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WorkspaceFormViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$workspaceFormViewModelHash() =>
    r'ec4aaec30224d635273113dd13f96c554c847c16';

/// Creates a workspace, or saves the one with [workspaceId]. The state is
/// whether that is going on.

final class WorkspaceFormViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          WorkspaceFormViewModel,
          bool,
          bool,
          bool,
          String?
        > {
  WorkspaceFormViewModelFamily._()
    : super(
        retry: null,
        name: r'workspaceFormViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Creates a workspace, or saves the one with [workspaceId]. The state is
  /// whether that is going on.

  WorkspaceFormViewModelProvider call(String? workspaceId) =>
      WorkspaceFormViewModelProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'workspaceFormViewModelProvider';
}

/// Creates a workspace, or saves the one with [workspaceId]. The state is
/// whether that is going on.

abstract class _$WorkspaceFormViewModel extends $Notifier<bool> {
  late final _$args = ref.$arg as String?;
  String? get workspaceId => _$args;

  bool build(String? workspaceId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
