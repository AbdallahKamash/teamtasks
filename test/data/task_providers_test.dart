import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/providers/activity_providers.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/domain/models/task_model.dart';

class _FakeUser extends Fake implements User {
  _FakeUser([this.uid = 'dev']);

  @override
  final String uid;
}

void main() {
  late FakeFirebaseFirestore db;
  late SharedPreferences prefs;

  ProviderContainer container() => ProviderContainer.test(
    retry: (_, _) => null,
    overrides: [
      fbFirestoreProvider.overrideWithValue(db),
      sharedPreferencesProvider.overrideWithValue(prefs),
      authStateProvider.overrideWith((_) => Stream.value(_FakeUser())),
    ],
  );

  Future<void> addTask(
    String id, {
    String status = 'completed',
    int day = 1,
    DateTime? dueAt,
  }) => db.collection('tasks').doc(id).set({
    'id': id,
    'workspaceId': 'w1',
    'title': id,
    'type': 'normal',
    'assigneeId': 'dev',
    'workerId': 'dev',
    'creatorId': 'lead',
    'status': status,
    'createdAt': DateTime.utc(2026, 1, day).toIso8601String(),
    'dueAt': ?dueAt,
  });

  setUp(() async {
    db = FakeFirebaseFirestore();
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  group('doneTasksProvider', () {
    Future<ProviderContainer> loaded(int count) async {
      for (var day = 1; day <= count; day++) {
        await addTask('d$day', day: day);
      }
      final c = container();
      c.listen(doneTasksProvider('w1'), (_, _) {});
      await pumpEventQueue();
      return c;
    }

    List<String> ids(int from, int to) => [
      for (var day = from; day >= to; day--) 'd$day',
    ];

    test('loads pages until there are no more', () async {
      final c = await loaded(65);
      DoneTasksState read() => c.read(doneTasksProvider('w1')).requireValue;
      final notifier = c.read(doneTasksProvider('w1').notifier);

      expect(read().items.map((t) => t.id), ids(65, 36));
      expect(read().hasMore, isTrue);

      final loading = notifier.loadMore();
      expect(read().isLoadingMore, isTrue);
      await notifier.loadMore(); // Ignored: one page at a time.
      await loading;
      expect(read().items.map((t) => t.id), ids(65, 6));

      await notifier.loadMore();
      expect(read().items.map((t) => t.id), ids(65, 1));
      expect(read().hasMore, isFalse);
      expect(read().isLoadingMore, isFalse);
    });

    test('a newly completed task appears without losing older ones', () async {
      final c = await loaded(40);
      final notifier = c.read(doneTasksProvider('w1').notifier);

      await addTask('d41', day: 41);
      await pumpEventQueue();
      expect(
        c.read(doneTasksProvider('w1')).requireValue.items.map((t) => t.id),
        ids(41, 11),
      );

      await notifier.loadMore();
      expect(
        c.read(doneTasksProvider('w1')).requireValue.items.map((t) => t.id),
        ids(41, 1),
      );
    });

    test('a task that is no longer completed disappears', () async {
      final c = await loaded(3);
      await db.doc('tasks/d2').update({'status': 'assigned'});
      await pumpEventQueue();
      expect(
        c.read(doneTasksProvider('w1')).requireValue.items.map((t) => t.id),
        ['d3', 'd1'],
      );
    });
  });

  test('open tasks are sorted by due date and grouped for today', () async {
    final now = DateTime.now();
    await addTask('undated', status: 'assigned');
    await addTask(
      'soon',
      status: 'assigned',
      dueAt: now.add(const Duration(days: 3)),
    );
    await addTask(
      'late',
      status: 'assigned',
      dueAt: now.subtract(const Duration(days: 3)),
    );
    await addTask('done');
    final c = container();
    c.listen(todayGroupsProvider('w1'), (_, _) {});
    await pumpEventQueue();

    expect(c.read(myOpenTasksProvider('w1')).requireValue.map((t) => t.id), [
      'late',
      'soon',
      'undated',
    ]);
    final groups = c.read(todayGroupsProvider('w1')).requireValue;
    expect(groups.overdue.map((t) => t.id), ['late']);
    expect(groups.upcoming.map((t) => t.id), ['soon']);
  });

  group('todayGroupsProvider after a failed reload', () {
    late StreamController<User?> auth;
    late Stream<List<TaskModel>> Function() load;
    late ProviderContainer c;
    final tasks = [
      TaskModel(
        id: 'late',
        workspaceId: 'w1',
        title: 'late',
        description: '',
        type: 'normal',
        assigneeId: 'dev',
        workerId: 'dev',
        creatorId: 'lead',
        status: 'assigned',
        createdAt: DateTime(2026),
        dueAt: DateTime(2026, 1, 2),
      ),
    ];

    setUp(() async {
      auth = StreamController();
      addTearDown(auth.close);
      load = () => Stream.value(tasks);
      c = ProviderContainer.test(
        retry: (_, _) => null,
        overrides: [
          authStateProvider.overrideWith((_) => auth.stream),
          myOpenTasksProvider.overrideWith((ref, _) {
            final uid = ref.watch(
              authStateProvider.select((a) => a.value?.uid),
            );
            return uid == null ? Stream.value(const []) : load();
          }),
        ],
      );
      auth.add(_FakeUser());
      c.listen(todayGroupsProvider('w1'), (_, _) {});
      await pumpEventQueue();
      expect(c.read(todayGroupsProvider('w1')).value?.total, 1);
      load = () => Stream.error(Exception('offline'));
    });

    test('keeps the groups; the source has the error', () async {
      c.invalidate(myOpenTasksProvider('w1'));
      await pumpEventQueue();
      expect(c.read(myOpenTasksProvider('w1')).hasError, isTrue);
      expect(c.read(todayGroupsProvider('w1')).requireValue.total, 1);
    });

    test('shows the next user an error, not what was there before', () async {
      auth.add(_FakeUser('other'));
      await pumpEventQueue();
      expect(c.read(todayGroupsProvider('w1')).hasValue, isFalse);
      expect(c.read(todayGroupsProvider('w1')).hasError, isTrue);

      // Nor "all clear" from while nobody was signed in.
      auth.add(null);
      await pumpEventQueue();
      auth.add(_FakeUser('third'));
      await pumpEventQueue();
      expect(c.read(todayGroupsProvider('w1')).hasValue, isFalse);
      expect(c.read(todayGroupsProvider('w1')).hasError, isTrue);
    });
  });

  test('taskProvider becomes null once the task is deleted', () async {
    await addTask('t1');
    final c = container();
    c.listen(taskProvider('t1'), (_, _) {});
    c.listen(taskActivityProvider('t1'), (_, _) {});
    await pumpEventQueue();
    expect(c.read(taskProvider('t1')).requireValue?.id, 't1');
    expect(c.read(taskActivityProvider('t1')).requireValue, isEmpty);

    await db.doc('tasks/t1').delete();
    await pumpEventQueue();
    expect(c.read(taskProvider('t1')).hasValue, isTrue);
    expect(c.read(taskProvider('t1')).value, isNull);
  });
}
