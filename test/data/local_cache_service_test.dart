import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/services/local_cache_service.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/models/user_model.dart';
import 'package:teamtasks/models/workspace_model.dart';

void main() {
  group('LocalCacheService', () {
    late SharedPreferences prefs;
    late LocalCacheService cache;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      cache = LocalCacheService(prefs);
    });

    test(
      'round-trips user, workspaces, and bounded tasks with Timestamp meta safely',
      () async {
        final user = UserModel(
          uid: 'u1',
          email: 'u1@team.com',
          displayName: 'أحمد',
          dob: DateTime(1999, 3, 4),
          createdAt: DateTime(2026),
        );
        await cache.saveUser('u1', user);
        final readBackUser = cache.readUser('u1');
        expect(readBackUser?.displayName, 'أحمد');
        expect(readBackUser?.dob, DateTime(1999, 3, 4));

        final workspaces = [
          WorkspaceModel(
            id: 'w1',
            name: 'الهندسة',
            color: '#7C3AED',
            createdAt: DateTime(2026, 2),
          ),
        ];
        await cache.saveWorkspaces('u1', workspaces);
        final readBackWs = cache.readWorkspaces('u1');
        expect(readBackWs?.single.name, 'الهندسة');

        final manyTasks = List.generate(
          65,
          (i) => TaskModel(
            id: 't$i',
            workspaceId: 'w1',
            title: 'مهمة $i',
            description: '',
            type: 'normal',
            assigneeId: 'u1',
            workerId: 'u1',
            creatorId: 'u1',
            status: 'assigned',
            createdAt: DateTime(2026, 3),
            meta: {'ts': Timestamp.fromDate(DateTime(2026, 3, 2))},
          ),
        );
        await cache.saveTasks('u1', 'assigned_w1', manyTasks);
        final cachedTasks = cache.readTasks('u1', 'assigned_w1');
        expect(cachedTasks?.length, LocalCacheService.defaultMaxCachedTasks);
        expect(cachedTasks?.first.id, 't0');
      },
    );

    test(
      'handles corrupt JSON gracefully and isolates clearForUser by uid',
      () async {
        await prefs.setString(
          '${LocalCacheService.keyPrefix}u1_user',
          '{bad-json',
        );
        expect(cache.readUser('u1'), isNull);

        await cache.saveWorkspaces('u1', [
          WorkspaceModel(
            id: 'w1',
            name: 'مساحة 1',
            color: '#7C3AED',
            createdAt: DateTime(2026),
          ),
        ]);
        await cache.saveWorkspaces('u2', [
          WorkspaceModel(
            id: 'w2',
            name: 'مساحة 2',
            color: '#2563EB',
            createdAt: DateTime(2026),
          ),
        ]);

        await cache.clearForUser('u1');
        expect(cache.readWorkspaces('u1'), isNull);
        expect(cache.readWorkspaces('u2')?.single.id, 'w2');
      },
    );

    test(
      'staleWhileRevalidate emits warm cache before live stream and writes updates',
      () async {
        await cache.saveWorkspaces('u1', [
          WorkspaceModel(
            id: 'w_cached',
            name: 'قديمة',
            color: '#7C3AED',
            createdAt: DateTime(2026),
          ),
        ]);

        final liveCtrl = StreamController<List<WorkspaceModel>>();
        final emissions = <String>[];
        final sub =
            LocalCacheService.staleWhileRevalidate<List<WorkspaceModel>>(
              readCached: () => cache.readWorkspaces('u1'),
              writeCache: (data) => cache.saveWorkspaces('u1', data),
              live: liveCtrl.stream,
            ).listen((items) => emissions.add(items.first.name));

        await Future<void>.delayed(Duration.zero);
        expect(emissions, ['قديمة']);

        liveCtrl.add([
          WorkspaceModel(
            id: 'w_fresh',
            name: 'محدثة',
            color: '#7C3AED',
            createdAt: DateTime(2026, 2),
          ),
        ]);
        await Future<void>.delayed(Duration.zero);
        expect(emissions, ['قديمة', 'محدثة']);
        expect(cache.readWorkspaces('u1')?.single.name, 'محدثة');

        await sub.cancel();
        await liveCtrl.close();
      },
    );
  });
}
