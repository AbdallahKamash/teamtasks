import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/membership_repository.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/shell/view_models/shell_view_model.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/live_rows.dart';
import 'package:teamtasks/ui/features/tasks/views/widgets/task_row.dart';
import 'package:teamtasks/ui/features/today/views/today_screen.dart';

import '../../../helpers/pump_app.dart';
import '../../../router/router_harness.dart';
import '../tasks/rebuilds.dart';
import 'today_fixture.dart';

class _Memberships extends Fake implements MembershipRepository {
  int watched = 0;

  @override
  Stream<List<WorkspaceMemberModel>> watchWorkspaceMembers(String workspaceId) {
    watched++;
    return Stream.value(kMembers);
  }
}

class _Tasks extends Notifier<List<TaskModel>> {
  @override
  List<TaskModel> build() => sampleTasks();

  void set(List<TaskModel> tasks) => state = tasks;
}

final _tasks = NotifierProvider<_Tasks, List<TaskModel>>(_Tasks.new);

void main() {
  var now = kNow;
  late _Memberships memberships;
  setUp(() {
    now = kNow;
    memberships = _Memberships();
  });

  List<Override> overrides() => [
    clockProvider.overrideWithValue(() => now),
    todayGroupsProvider(
      'w1',
    ).overrideWith((ref) => AsyncData(groupsOf(ref.watch(_tasks)))),
    authStateProvider.overrideWith((_) => Stream.value(TestUser())),
    selectedWorkspaceProvider.overrideWithValue(kWorkspace),
    workspacesProvider.overrideWith((_) => Stream.value([kWorkspace])),
    rolePermissionsProvider(
      'w1',
    ).overrideWith((_) => Stream.value(const <String, dynamic>{})),
    membershipRepositoryProvider.overrideWithValue(memberships),
    canAddTasksProvider.overrideWithValue(true),
    shellAccountProvider.overrideWithValue((name: 'Sara Ali', imageUrl: null)),
  ];

  Future<_Tasks> open(WidgetTester tester) async {
    await tester.pumpApp(
      const TodayScreen(),
      size: const Size(412, 1600),
      overrides: overrides(),
    );
    await tester.pump(LiveRows.loading);
    return ProviderScope.containerOf(
      tester.element(find.byType(TodayScreen)),
    ).read(_tasks.notifier);
  }

  testWidgets('reads the members only for work to review', (tester) async {
    await open(tester);
    expect(memberships.watched, 1);
    expect(
      find.semantics.byLabel(RegExp('Submitted by Omar', dotAll: true)),
      findsOne,
    );

    memberships.watched = 0;
    await tester.pumpWidget(const SizedBox());
    await tester.pumpApp(
      const TodayScreen(),
      size: const Size(412, 1600),
      overrides: [
        ...overrides(),
        _tasks.overrideWithBuild(
          (_, _) => [
            for (final task in sampleTasks())
              if (task.id != 'review') task,
          ],
        ),
      ],
    );
    expect(find.byType(TaskRow), findsNWidgets(5));
    expect(memberships.watched, 0);
  });

  testWidgets('a task that arrives grows in', (tester) async {
    final tasks = await open(tester);
    final row = find.byKey(const ValueKey('new'));
    tasks.set([...sampleTasks(), todayTask('new', 'New one')]);
    await tester.pump();
    final small = tester.getSize(row).height;
    await tester.pump(AppMotion.base);
    await tester.pump();
    expect(small, lessThan(tester.getSize(row).height / 2));
  });

  testWidgets('a minute that changes no wording builds no row', (tester) async {
    await open(tester);
    now = now.add(const Duration(minutes: 1));
    final count = await countRebuilds(tester, () async {
      await tester.pump(const Duration(minutes: 1));
      await tester.pump();
    });
    expect(count.of(TaskRow), 0);
    expect(count.of(TodayScreen), 0);
  });

  testWidgets('regrouping without a change builds nothing', (tester) async {
    final tasks = await open(tester);
    final count = await countRebuilds(tester, () async {
      tasks.set(sampleTasks());
      await tester.pump();
    });
    expect(count.of(TodayScreen), 0);
    expect(count.of(TaskRow), 0);
  });
}
