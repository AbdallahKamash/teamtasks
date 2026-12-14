// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_task_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(AddTaskViewModel)
final addTaskViewModelProvider = AddTaskViewModelFamily._();

final class AddTaskViewModelProvider
    extends $NotifierProvider<AddTaskViewModel, AddTaskUiState> {
  AddTaskViewModelProvider._({
    required AddTaskViewModelFamily super.from,
    required TaskModel? super.argument,
  }) : super(
         retry: null,
         name: r'addTaskViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$addTaskViewModelHash();

  @override
  String toString() {
    return r'addTaskViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  AddTaskViewModel create() => AddTaskViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AddTaskUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AddTaskUiState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AddTaskViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$addTaskViewModelHash() => r'a5cbf4e9c768e99d6cd49e82a168da3a7cc86f99';

final class AddTaskViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          AddTaskViewModel,
          AddTaskUiState,
          AddTaskUiState,
          AddTaskUiState,
          TaskModel?
        > {
  AddTaskViewModelFamily._()
    : super(
        retry: null,
        name: r'addTaskViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  AddTaskViewModelProvider call(TaskModel? initialTask) =>
      AddTaskViewModelProvider._(argument: initialTask, from: this);

  @override
  String toString() => r'addTaskViewModelProvider';
}

abstract class _$AddTaskViewModel extends $Notifier<AddTaskUiState> {
  late final _$args = ref.$arg as TaskModel?;
  TaskModel? get initialTask => _$args;

  AddTaskUiState build(TaskModel? initialTask);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AddTaskUiState, AddTaskUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AddTaskUiState, AddTaskUiState>,
              AddTaskUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
