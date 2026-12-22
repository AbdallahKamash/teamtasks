// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_detail_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The actions on one task.
///
/// Each returns whether it succeeded and tells the user about a failure. What
/// the interface has to explain itself is thrown instead: see [submit],
/// [setChecklist] and [addComment]. Success is left to the interface, which
/// knows whether the result is already in view.
///
/// Members, permissions and reviewers come from the task's own workspace,
/// which need not be the selected one.

@ProviderFor(TaskDetailViewModel)
final taskDetailViewModelProvider = TaskDetailViewModelFamily._();

/// The actions on one task.
///
/// Each returns whether it succeeded and tells the user about a failure. What
/// the interface has to explain itself is thrown instead: see [submit],
/// [setChecklist] and [addComment]. Success is left to the interface, which
/// knows whether the result is already in view.
///
/// Members, permissions and reviewers come from the task's own workspace,
/// which need not be the selected one.
final class TaskDetailViewModelProvider
    extends $NotifierProvider<TaskDetailViewModel, TaskDetailUiState> {
  /// The actions on one task.
  ///
  /// Each returns whether it succeeded and tells the user about a failure. What
  /// the interface has to explain itself is thrown instead: see [submit],
  /// [setChecklist] and [addComment]. Success is left to the interface, which
  /// knows whether the result is already in view.
  ///
  /// Members, permissions and reviewers come from the task's own workspace,
  /// which need not be the selected one.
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
    r'4b6b2b3ec136ce35f6c04a7c14ac72f71bc7c2a3';

/// The actions on one task.
///
/// Each returns whether it succeeded and tells the user about a failure. What
/// the interface has to explain itself is thrown instead: see [submit],
/// [setChecklist] and [addComment]. Success is left to the interface, which
/// knows whether the result is already in view.
///
/// Members, permissions and reviewers come from the task's own workspace,
/// which need not be the selected one.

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

  /// The actions on one task.
  ///
  /// Each returns whether it succeeded and tells the user about a failure. What
  /// the interface has to explain itself is thrown instead: see [submit],
  /// [setChecklist] and [addComment]. Success is left to the interface, which
  /// knows whether the result is already in view.
  ///
  /// Members, permissions and reviewers come from the task's own workspace,
  /// which need not be the selected one.

  TaskDetailViewModelProvider call(String taskId) =>
      TaskDetailViewModelProvider._(argument: taskId, from: this);

  @override
  String toString() => r'taskDetailViewModelProvider';
}

/// The actions on one task.
///
/// Each returns whether it succeeded and tells the user about a failure. What
/// the interface has to explain itself is thrown instead: see [submit],
/// [setChecklist] and [addComment]. Success is left to the interface, which
/// knows whether the result is already in view.
///
/// Members, permissions and reviewers come from the task's own workspace,
/// which need not be the selected one.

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
