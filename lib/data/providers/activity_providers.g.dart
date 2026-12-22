// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(activityRepository)
final activityRepositoryProvider = ActivityRepositoryProvider._();

final class ActivityRepositoryProvider
    extends
        $FunctionalProvider<
          ActivityRepository,
          ActivityRepository,
          ActivityRepository
        >
    with $Provider<ActivityRepository> {
  ActivityRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activityRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activityRepositoryHash();

  @$internal
  @override
  $ProviderElement<ActivityRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ActivityRepository create(Ref ref) {
    return activityRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ActivityRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ActivityRepository>(value),
    );
  }
}

String _$activityRepositoryHash() =>
    r'08eb0ceab22b8a7cb47904ac8a5c5b1839ce2a26';

/// Comments and history of a task, oldest first.

@ProviderFor(taskActivity)
final taskActivityProvider = TaskActivityFamily._();

/// Comments and history of a task, oldest first.

final class TaskActivityProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskActivity>>,
          List<TaskActivity>,
          Stream<List<TaskActivity>>
        >
    with
        $FutureModifier<List<TaskActivity>>,
        $StreamProvider<List<TaskActivity>> {
  /// Comments and history of a task, oldest first.
  TaskActivityProvider._({
    required TaskActivityFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'taskActivityProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$taskActivityHash();

  @override
  String toString() {
    return r'taskActivityProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<TaskActivity>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TaskActivity>> create(Ref ref) {
    final argument = this.argument as String;
    return taskActivity(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskActivityProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$taskActivityHash() => r'b396ce8f9066f0d0c3ec535e2204dba342dc6bf2';

/// Comments and history of a task, oldest first.

final class TaskActivityFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<TaskActivity>>, String> {
  TaskActivityFamily._()
    : super(
        retry: null,
        name: r'taskActivityProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Comments and history of a task, oldest first.

  TaskActivityProvider call(String taskId) =>
      TaskActivityProvider._(argument: taskId, from: this);

  @override
  String toString() => r'taskActivityProvider';
}
