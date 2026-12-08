// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(assignedTasks)
final assignedTasksProvider = AssignedTasksFamily._();

final class AssignedTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskModel>>,
          List<TaskModel>,
          Stream<List<TaskModel>>
        >
    with $FutureModifier<List<TaskModel>>, $StreamProvider<List<TaskModel>> {
  AssignedTasksProvider._({
    required AssignedTasksFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'assignedTasksProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$assignedTasksHash();

  @override
  String toString() {
    return r'assignedTasksProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<TaskModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TaskModel>> create(Ref ref) {
    final argument = this.argument as String;
    return assignedTasks(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AssignedTasksProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$assignedTasksHash() => r'95add446dea219e3f5e2cfc6f69b38e8b1222e7c';

final class AssignedTasksFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<TaskModel>>, String> {
  AssignedTasksFamily._()
    : super(
        retry: null,
        name: r'assignedTasksProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  AssignedTasksProvider call(String workspaceId) =>
      AssignedTasksProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'assignedTasksProvider';
}

@ProviderFor(createdTasks)
final createdTasksProvider = CreatedTasksFamily._();

final class CreatedTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskModel>>,
          List<TaskModel>,
          Stream<List<TaskModel>>
        >
    with $FutureModifier<List<TaskModel>>, $StreamProvider<List<TaskModel>> {
  CreatedTasksProvider._({
    required CreatedTasksFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'createdTasksProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$createdTasksHash();

  @override
  String toString() {
    return r'createdTasksProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<TaskModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TaskModel>> create(Ref ref) {
    final argument = this.argument as String;
    return createdTasks(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CreatedTasksProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$createdTasksHash() => r'a3eefc79008b0ed397caba64be1d5f9a6490024b';

final class CreatedTasksFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<TaskModel>>, String> {
  CreatedTasksFamily._()
    : super(
        retry: null,
        name: r'createdTasksProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CreatedTasksProvider call(String workspaceId) =>
      CreatedTasksProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'createdTasksProvider';
}

@ProviderFor(taskHistory)
final taskHistoryProvider = TaskHistoryFamily._();

final class TaskHistoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskModel>>,
          List<TaskModel>,
          Stream<List<TaskModel>>
        >
    with $FutureModifier<List<TaskModel>>, $StreamProvider<List<TaskModel>> {
  TaskHistoryProvider._({
    required TaskHistoryFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'taskHistoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$taskHistoryHash();

  @override
  String toString() {
    return r'taskHistoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<TaskModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TaskModel>> create(Ref ref) {
    final argument = this.argument as String;
    return taskHistory(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskHistoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$taskHistoryHash() => r'699f746ef5580489aaa1c7dccb5802b1c1724144';

final class TaskHistoryFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<TaskModel>>, String> {
  TaskHistoryFamily._()
    : super(
        retry: null,
        name: r'taskHistoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TaskHistoryProvider call(String workspaceId) =>
      TaskHistoryProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'taskHistoryProvider';
}

@ProviderFor(taskById)
final taskByIdProvider = TaskByIdFamily._();

final class TaskByIdProvider
    extends
        $FunctionalProvider<
          AsyncValue<TaskModel?>,
          TaskModel?,
          Stream<TaskModel?>
        >
    with $FutureModifier<TaskModel?>, $StreamProvider<TaskModel?> {
  TaskByIdProvider._({
    required TaskByIdFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'taskByIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$taskByIdHash();

  @override
  String toString() {
    return r'taskByIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<TaskModel?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<TaskModel?> create(Ref ref) {
    final argument = this.argument as String;
    return taskById(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskByIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$taskByIdHash() => r'08dc49594bc1463e64f7bed467f7d0aceaf68307';

final class TaskByIdFamily extends $Family
    with $FunctionalFamilyOverride<Stream<TaskModel?>, String> {
  TaskByIdFamily._()
    : super(
        retry: null,
        name: r'taskByIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TaskByIdProvider call(String taskId) =>
      TaskByIdProvider._(argument: taskId, from: this);

  @override
  String toString() => r'taskByIdProvider';
}
