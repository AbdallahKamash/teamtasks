import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/ui/features/today/view_models/today_view_model.dart';

import '../../../router/router_harness.dart';
import 'today_fixture.dart';

final _selected = NotifierProvider<_Selected, WorkspaceModel?>(_Selected.new);

class _Selected extends Notifier<WorkspaceModel?> {
  @override
  WorkspaceModel? build() => kWorkspace;
  void select(WorkspaceModel? workspace) => state = workspace;
}

void main() {
  // A rejected task is in its group whatever the time is.
  final tasks = [todayTask('a', 'A', status: TaskStatus.rejected)];
  late Stream<List<TaskModel>> Function(String workspaceId) load;
  late ProviderContainer container;

  TodayUiState state() => container.read(todayViewModelProvider);
  Future<bool> refresh() =>
      container.read(todayViewModelProvider.notifier).refresh();

  Future<void> start() async {
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        authStateProvider.overrideWith((_) => Stream.value(TestUser())),
        selectedWorkspaceProvider.overrideWith((ref) => ref.watch(_selected)),
        workspacesProvider.overrideWith((_) => Stream.value([kWorkspace])),
        myOpenTasksProvider.overrideWith((_, id) => load(id)),
      ],
    );
    addTearDown(container.dispose);
    container.listen(todayViewModelProvider, (_, _) {});
    await pumpEventQueue();
  }

  test('loads the groups of the selected workspace', () async {
    load = (_) => Stream.value(tasks);
    await start();
    expect(state().workspaceId, 'w1');
    expect(state().isLoading, isFalse);
    expect(state().groups!.returnedToMe.single.id, 'a');
  });

  test('is loading until the tasks arrive', () async {
    load = (_) => const Stream.empty();
    await start();
    expect(state().isLoading, isTrue);
    expect(state().error, isNull);
  });

  test('a failure can be retried', () async {
    load = (_) => Stream.error(Exception('denied'));
    await start();
    expect(state().error, isException);
    expect(await refresh(), isFalse);

    final next = StreamController<List<TaskModel>>();
    addTearDown(next.close);
    load = (_) => next.stream;
    final done = refresh();
    await pumpEventQueue();
    expect(state().isLoading, isTrue);

    next.add(tasks);
    expect(await done, isTrue);
    await pumpEventQueue();
    expect(state().groups!.total, 1);
  });

  test('a failed refresh keeps the groups', () async {
    load = (_) => Stream.value(tasks);
    await start();
    load = (_) => Stream.error(Exception('offline'));
    expect(await refresh(), isFalse);
    await pumpEventQueue();
    expect(state().groups!.total, 1);
    expect(state().error, isNull);
  });

  test('another workspace does not show the groups of the last one', () async {
    load = (id) => id == 'w1' ? Stream.value(tasks) : const Stream.empty();
    await start();
    container
        .read(_selected.notifier)
        .select(kWorkspace.copyWith(id: 'w2', name: 'Other'));
    await pumpEventQueue();
    expect(state().workspaceId, 'w2');
    expect(state().isLoading, isTrue);
  });
}
