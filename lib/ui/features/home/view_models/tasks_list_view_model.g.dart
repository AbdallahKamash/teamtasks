// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tasks_list_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TasksListViewModel)
final tasksListViewModelProvider = TasksListViewModelFamily._();

final class TasksListViewModelProvider
    extends $NotifierProvider<TasksListViewModel, TasksListUiState> {
  TasksListViewModelProvider._({
    required TasksListViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'tasksListViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$tasksListViewModelHash();

  @override
  String toString() {
    return r'tasksListViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  TasksListViewModel create() => TasksListViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TasksListUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TasksListUiState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TasksListViewModelProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$tasksListViewModelHash() =>
    r'cd3734adb5b74469e546ddbd29098ef66fc1ced0';

final class TasksListViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          TasksListViewModel,
          TasksListUiState,
          TasksListUiState,
          TasksListUiState,
          String
        > {
  TasksListViewModelFamily._()
    : super(
        retry: null,
        name: r'tasksListViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TasksListViewModelProvider call(String listKey) =>
      TasksListViewModelProvider._(argument: listKey, from: this);

  @override
  String toString() => r'tasksListViewModelProvider';
}

abstract class _$TasksListViewModel extends $Notifier<TasksListUiState> {
  late final _$args = ref.$arg as String;
  String get listKey => _$args;

  TasksListUiState build(String listKey);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TasksListUiState, TasksListUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TasksListUiState, TasksListUiState>,
              TasksListUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
