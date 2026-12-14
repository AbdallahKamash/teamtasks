// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_detail_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TaskDetailViewModel)
final taskDetailViewModelProvider = TaskDetailViewModelFamily._();

final class TaskDetailViewModelProvider
    extends $NotifierProvider<TaskDetailViewModel, TaskDetailUiState> {
  TaskDetailViewModelProvider._({
    required TaskDetailViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'taskDetailViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$taskDetailViewModelHash();

  @override
  String toString() {
    return r'taskDetailViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  TaskDetailViewModel create() => TaskDetailViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TaskDetailUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TaskDetailUiState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TaskDetailViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$taskDetailViewModelHash() =>
    r'f92364dad0daa29cbf83ffa50ab4977166800a41';

final class TaskDetailViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          TaskDetailViewModel,
          TaskDetailUiState,
          TaskDetailUiState,
          TaskDetailUiState,
          String
        > {
  TaskDetailViewModelFamily._()
    : super(
        retry: null,
        name: r'taskDetailViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TaskDetailViewModelProvider call(String taskId) =>
      TaskDetailViewModelProvider._(argument: taskId, from: this);

  @override
  String toString() => r'taskDetailViewModelProvider';
}

abstract class _$TaskDetailViewModel extends $Notifier<TaskDetailUiState> {
  late final _$args = ref.$arg as String;
  String get taskId => _$args;

  TaskDetailUiState build(String taskId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TaskDetailUiState, TaskDetailUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TaskDetailUiState, TaskDetailUiState>,
              TaskDetailUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
