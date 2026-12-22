// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Open tasks the user has to act on or works on, by due date. Includes their
/// own work while somebody else reviews it.

@ProviderFor(myOpenTasks)
final myOpenTasksProvider = MyOpenTasksFamily._();

/// Open tasks the user has to act on or works on, by due date. Includes their
/// own work while somebody else reviews it.

final class MyOpenTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskModel>>,
          List<TaskModel>,
          Stream<List<TaskModel>>
        >
    with $FutureModifier<List<TaskModel>>, $StreamProvider<List<TaskModel>> {
  /// Open tasks the user has to act on or works on, by due date. Includes their
  /// own work while somebody else reviews it.
  MyOpenTasksProvider._({
    required MyOpenTasksFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'myOpenTasksProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$myOpenTasksHash();

  @override
  String toString() {
    return r'myOpenTasksProvider'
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
    return myOpenTasks(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MyOpenTasksProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$myOpenTasksHash() => r'18f21b80b4d533dfa59d49668e36bbc8ce0f85ed';

/// Open tasks the user has to act on or works on, by due date. Includes their
/// own work while somebody else reviews it.

final class MyOpenTasksFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<TaskModel>>, String> {
  MyOpenTasksFamily._()
    : super(
        retry: null,
        name: r'myOpenTasksProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Open tasks the user has to act on or works on, by due date. Includes their
  /// own work while somebody else reviews it.

  MyOpenTasksProvider call(String workspaceId) =>
      MyOpenTasksProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'myOpenTasksProvider';
}

/// Open tasks the user created, by due date. Includes those they gave to
/// themself.

@ProviderFor(assignedByMeOpenTasks)
final assignedByMeOpenTasksProvider = AssignedByMeOpenTasksFamily._();

/// Open tasks the user created, by due date. Includes those they gave to
/// themself.

final class AssignedByMeOpenTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskModel>>,
          List<TaskModel>,
          Stream<List<TaskModel>>
        >
    with $FutureModifier<List<TaskModel>>, $StreamProvider<List<TaskModel>> {
  /// Open tasks the user created, by due date. Includes those they gave to
  /// themself.
  AssignedByMeOpenTasksProvider._({
    required AssignedByMeOpenTasksFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'assignedByMeOpenTasksProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$assignedByMeOpenTasksHash();

  @override
  String toString() {
    return r'assignedByMeOpenTasksProvider'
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
    return assignedByMeOpenTasks(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AssignedByMeOpenTasksProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$assignedByMeOpenTasksHash() =>
    r'4657f9551160bc94b324270e1caf9bc38b63d989';

/// Open tasks the user created, by due date. Includes those they gave to
/// themself.

final class AssignedByMeOpenTasksFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<TaskModel>>, String> {
  AssignedByMeOpenTasksFamily._()
    : super(
        retry: null,
        name: r'assignedByMeOpenTasksProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Open tasks the user created, by due date. Includes those they gave to
  /// themself.

  AssignedByMeOpenTasksProvider call(String workspaceId) =>
      AssignedByMeOpenTasksProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'assignedByMeOpenTasksProvider';
}

/// Completed tasks the user worked on, reviewed or created, newest first. The
/// first page is live; older pages load on request.

@ProviderFor(DoneTasks)
final doneTasksProvider = DoneTasksFamily._();

/// Completed tasks the user worked on, reviewed or created, newest first. The
/// first page is live; older pages load on request.
final class DoneTasksProvider
    extends $StreamNotifierProvider<DoneTasks, DoneTasksState> {
  /// Completed tasks the user worked on, reviewed or created, newest first. The
  /// first page is live; older pages load on request.
  DoneTasksProvider._({
    required DoneTasksFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'doneTasksProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$doneTasksHash();

  @override
  String toString() {
    return r'doneTasksProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DoneTasks create() => DoneTasks();

  @override
  bool operator ==(Object other) {
    return other is DoneTasksProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$doneTasksHash() => r'59ecc92639497ed8e410b60132edc67d528eb77d';

/// Completed tasks the user worked on, reviewed or created, newest first. The
/// first page is live; older pages load on request.

final class DoneTasksFamily extends $Family
    with
        $ClassFamilyOverride<
          DoneTasks,
          AsyncValue<DoneTasksState>,
          DoneTasksState,
          Stream<DoneTasksState>,
          String
        > {
  DoneTasksFamily._()
    : super(
        retry: null,
        name: r'doneTasksProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Completed tasks the user worked on, reviewed or created, newest first. The
  /// first page is live; older pages load on request.

  DoneTasksProvider call(String workspaceId) =>
      DoneTasksProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'doneTasksProvider';
}

/// Completed tasks the user worked on, reviewed or created, newest first. The
/// first page is live; older pages load on request.

abstract class _$DoneTasks extends $StreamNotifier<DoneTasksState> {
  late final _$args = ref.$arg as String;
  String get workspaceId => _$args;

  Stream<DoneTasksState> build(String workspaceId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<DoneTasksState>, DoneTasksState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<DoneTasksState>, DoneTasksState>,
              AsyncValue<DoneTasksState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// The sections of the Today screen. Follows [myOpenTasksProvider], and
/// regroups by itself when a task becomes overdue and at midnight. Has data as
/// long as there are tasks to show, also when loading them again fails.

@ProviderFor(todayGroups)
final todayGroupsProvider = TodayGroupsFamily._();

/// The sections of the Today screen. Follows [myOpenTasksProvider], and
/// regroups by itself when a task becomes overdue and at midnight. Has data as
/// long as there are tasks to show, also when loading them again fails.

final class TodayGroupsProvider
    extends
        $FunctionalProvider<
          AsyncValue<TodayGroups>,
          AsyncValue<TodayGroups>,
          AsyncValue<TodayGroups>
        >
    with $Provider<AsyncValue<TodayGroups>> {
  /// The sections of the Today screen. Follows [myOpenTasksProvider], and
  /// regroups by itself when a task becomes overdue and at midnight. Has data as
  /// long as there are tasks to show, also when loading them again fails.
  TodayGroupsProvider._({
    required TodayGroupsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'todayGroupsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$todayGroupsHash();

  @override
  String toString() {
    return r'todayGroupsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<TodayGroups>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<TodayGroups> create(Ref ref) {
    final argument = this.argument as String;
    return todayGroups(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<TodayGroups> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<TodayGroups>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TodayGroupsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$todayGroupsHash() => r'e1126a1c6936fac1c2ed0264f5b7ef946a5fc5e2';

/// The sections of the Today screen. Follows [myOpenTasksProvider], and
/// regroups by itself when a task becomes overdue and at midnight. Has data as
/// long as there are tasks to show, also when loading them again fails.

final class TodayGroupsFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<TodayGroups>, String> {
  TodayGroupsFamily._()
    : super(
        retry: null,
        name: r'todayGroupsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The sections of the Today screen. Follows [myOpenTasksProvider], and
  /// regroups by itself when a task becomes overdue and at midnight. Has data as
  /// long as there are tasks to show, also when loading them again fails.

  TodayGroupsProvider call(String workspaceId) =>
      TodayGroupsProvider._(argument: workspaceId, from: this);

  @override
  String toString() => r'todayGroupsProvider';
}

/// One task, live. Null once it is deleted, or when the user may not see it.

@ProviderFor(task)
final taskProvider = TaskFamily._();

/// One task, live. Null once it is deleted, or when the user may not see it.

final class TaskProvider
    extends
        $FunctionalProvider<
          AsyncValue<TaskModel?>,
          TaskModel?,
          Stream<TaskModel?>
        >
    with $FutureModifier<TaskModel?>, $StreamProvider<TaskModel?> {
  /// One task, live. Null once it is deleted, or when the user may not see it.
  TaskProvider._({
    required TaskFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'taskProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$taskHash();

  @override
  String toString() {
    return r'taskProvider'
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
    return task(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$taskHash() => r'fcb4fb8e3db487e5a0e02988d6877653f8fb5215';

/// One task, live. Null once it is deleted, or when the user may not see it.

final class TaskFamily extends $Family
    with $FunctionalFamilyOverride<Stream<TaskModel?>, String> {
  TaskFamily._()
    : super(
        retry: null,
        name: r'taskProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// One task, live. Null once it is deleted, or when the user may not see it.

  TaskProvider call(String taskId) =>
      TaskProvider._(argument: taskId, from: this);

  @override
  String toString() => r'taskProvider';
}
