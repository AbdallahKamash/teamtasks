// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_task_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The form for a new task, or with a [taskId] for editing that task.
///
/// Keyed by id, and loaded from the task once, so somebody else's change to
/// the task does not reset what the user is typing.

@ProviderFor(AddTaskViewModel)
final addTaskViewModelProvider = AddTaskViewModelFamily._();

/// The form for a new task, or with a [taskId] for editing that task.
///
/// Keyed by id, and loaded from the task once, so somebody else's change to
/// the task does not reset what the user is typing.
final class AddTaskViewModelProvider
    extends $NotifierProvider<AddTaskViewModel, AddTaskUiState> {
  /// The form for a new task, or with a [taskId] for editing that task.
  ///
  /// Keyed by id, and loaded from the task once, so somebody else's change to
  /// the task does not reset what the user is typing.
  AddTaskViewModelProvider._({
    required AddTaskViewModelFamily super.from,
    required String? super.argument,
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

String _$addTaskViewModelHash() => r'3139a1a7261a5ea378bc89bb5e7caad155cc8efc';

/// The form for a new task, or with a [taskId] for editing that task.
///
/// Keyed by id, and loaded from the task once, so somebody else's change to
/// the task does not reset what the user is typing.

final class AddTaskViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          AddTaskViewModel,
          AddTaskUiState,
          AddTaskUiState,
          AddTaskUiState,
          String?
        > {
  AddTaskViewModelFamily._()
    : super(
        retry: null,
        name: r'addTaskViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The form for a new task, or with a [taskId] for editing that task.
  ///
  /// Keyed by id, and loaded from the task once, so somebody else's change to
  /// the task does not reset what the user is typing.

  AddTaskViewModelProvider call(String? taskId) =>
      AddTaskViewModelProvider._(argument: taskId, from: this);

  @override
  String toString() => r'addTaskViewModelProvider';
}

/// The form for a new task, or with a [taskId] for editing that task.
///
/// Keyed by id, and loaded from the task once, so somebody else's change to
/// the task does not reset what the user is typing.

abstract class _$AddTaskViewModel extends $Notifier<AddTaskUiState> {
  late final _$args = ref.$arg as String?;
  String? get taskId => _$args;

  AddTaskUiState build(String? taskId);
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
