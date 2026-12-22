// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workspace_home_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The actions of the workspace's home page. The state is the one that is
/// running, or null.

@ProviderFor(WorkspaceHomeViewModel)
final workspaceHomeViewModelProvider = WorkspaceHomeViewModelFamily._();

/// The actions of the workspace's home page. The state is the one that is
/// running, or null.
final class WorkspaceHomeViewModelProvider
    extends $NotifierProvider<WorkspaceHomeViewModel, WorkspaceExit?> {
  /// The actions of the workspace's home page. The state is the one that is
  /// running, or null.
  WorkspaceHomeViewModelProvider._({
    required WorkspaceHomeViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'workspaceHomeViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$workspaceHomeViewModelHash();

  @override
  String toString() {
    return r'workspaceHomeViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  WorkspaceHomeViewModel create() => WorkspaceHomeViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkspaceExit? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkspaceExit?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WorkspaceHomeViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$workspaceHomeViewModelHash() =>
    r'02951fa4b3c717594561e35c1b47a2ffb5c411f8';

/// The actions of the workspace's home page. The state is the one that is
/// running, or null.

final class WorkspaceHomeViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          WorkspaceHomeViewModel,
          WorkspaceExit?,
          WorkspaceExit?,
          WorkspaceExit?,
          String
        > {
  WorkspaceHomeViewModelFamily._()
    : super(
        retry: null,
        name: r'workspaceHomeViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The actions of the workspace's home page. The state is the one that is
  /// running, or null.

  WorkspaceHomeViewModelProvider call(String workspaceId) =>
      WorkspaceHomeViewModelProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'workspaceHomeViewModelProvider';
}

/// The actions of the workspace's home page. The state is the one that is
/// running, or null.

abstract class _$WorkspaceHomeViewModel extends $Notifier<WorkspaceExit?> {
  late final _$args = ref.$arg as String;
  String get workspaceId => _$args;

  WorkspaceExit? build(String workspaceId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<WorkspaceExit?, WorkspaceExit?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<WorkspaceExit?, WorkspaceExit?>,
              WorkspaceExit?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
