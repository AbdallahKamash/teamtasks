import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/activity_repository.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/permissions_model.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/screens/tasks/task_detail_screen.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_view_model.dart';

class _FakeUser extends Fake implements User {
  _FakeUser(this._uid);
  final String _uid;

  @override
  String get uid => _uid;
}

void main() {
  group('TaskDetailViewModel & TaskDetailScreen', () {
    final workspace = WorkspaceModel(
      id: 'w1',
      name: 'فريق الهندسة',
      color: '#7C3AED',
      createdAt: DateTime(2026),
      roles: const {'r_mgr': 'مدير', 'r_dev': 'مطور', 'r_qa': 'مختبر'},
      scheme: const {'r_dev': 'r_mgr', 'r_qa': 'r_mgr'},
    );

    final members = [
      WorkspaceMemberModel(
        uid: 'u_mgr',
        email: 'mgr@test.com',
        displayName: 'أحمد المدير',
        roleId: 'r_mgr',
        joinedAt: DateTime(2026),
      ),
      WorkspaceMemberModel(
        uid: 'u_dev',
        email: 'dev@test.com',
        displayName: 'سارة المطورة',
        roleId: 'r_dev',
        joinedAt: DateTime(2026),
      ),
    ];

    testWidgets(
      'shows rejection banner, under_review status, and reviewer card without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(375, 760);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final task = TaskModel(
          id: 't_rev',
          workspaceId: 'w1',
          title: 'مراجعة التصميم النهائي للمنصة',
          description: 'تفاصيل كاملة للمهمة مع تحقق من الجاهزية.',
          type: 'urgent',
          assigneeId: 'u_mgr',
          workerId: 'u_dev',
          creatorId: 'u_mgr',
          status: 'under_review',
          meta: const {'rejectionReason': 'يرجى تحسين التباين في الوضع الداكن'},
          createdAt: DateTime(2026, 3, 1, 10, 30),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authStateProvider.overrideWith(
                (_) => Stream.value(_FakeUser('u_mgr')),
              ),
              taskProvider('t_rev').overrideWith((_) => Stream.value(task)),
              workspaceContextProvider('w1').overrideWith(
                (_) => WorkspaceContext(
                  uid: 'u_mgr',
                  workspace: workspace,
                  members: members,
                  permissions: Permissions.fromMap(const {
                    'tasks_add': true,
                    'tasks_edit': true,
                  }),
                ),
              ),
            ],
            child: MaterialApp(
              locale: const Locale('ar'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: kAppLocalizationDelegates,
              theme: AppTheme.light,
              home: TaskDetailScreen(task: task),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('قيد التدقيق'), findsOneWidget);
        expect(find.text('سبب الرفض'), findsOneWidget);
        expect(find.text('يرجى تحسين التباين في الوضع الداكن'), findsOneWidget);
        expect(find.text('قرار المراجع'), findsOneWidget);
        expect(find.text('موافقة'), findsOneWidget);
        expect(find.text('رفض'), findsOneWidget);
        // Worker submit CTA must NOT show up to the reviewer on under_review task.
        expect(find.text('وضع علامة كمنتهية (أرسل للمراجعة)'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
    group('submit target and label', () {
      final en = lookupAppLocalizations(const Locale('en'));
      TaskModel taskWithStatus(String status) => TaskModel(
        id: 't5',
        workspaceId: 'w1',
        title: 'Build screen',
        description: '',
        type: 'normal',
        assigneeId: 'u_dev',
        workerId: 'u_dev',
        creatorId: 'u_mgr',
        status: status,
        createdAt: DateTime(2026),
      );

      test('label names the reviewer, or says "complete" without one', () {
        expect(
          TaskDetailViewModel.submitLabel(
            en,
            task: taskWithStatus('assigned'),
            reviewer: members.first,
            membersLoaded: true,
          ),
          'Send to أحمد المدير for review',
        );
        expect(
          TaskDetailViewModel.submitLabel(
            en,
            task: taskWithStatus('rejected'),
            reviewer: members.first,
            membersLoaded: true,
          ),
          'Resubmit to أحمد المدير for review',
        );
        expect(
          TaskDetailViewModel.submitLabel(
            en,
            task: taskWithStatus('assigned'),
            reviewer: null,
            membersLoaded: true,
          ),
          'Complete task',
        );
        // Until members load the outcome is unknown: keep the generic label.
        expect(
          TaskDetailViewModel.submitLabel(
            en,
            task: taskWithStatus('assigned'),
            reviewer: null,
            membersLoaded: false,
          ),
          en.taskDetailMarkCompleteReview,
        );
      });
    });

    group('actions', () {
      late FakeFirebaseFirestore db;
      late ProviderContainer container;

      // The task lives in w2, where u_dev reports to a role held by u_ann. In
      // w1, the selected workspace, it is u_mgr.
      Future<void> addWorkspace(String id, Map<String, String> roles) async {
        await db.collection('workspaces').doc(id).set({
          'id': id,
          'name': id,
          'color': '#000000',
          'createdAt': '2026-01-01T00:00:00.000',
          'roles': {'r_mgr': 'Manager', 'r_dev': 'Developer'},
          'scheme': {'r_dev': 'r_mgr'},
          'rolePermissions': <String, dynamic>{},
        });
        for (final MapEntry(key: uid, value: role) in roles.entries) {
          await db.collection('workspaces/$id/members').doc(uid).set({
            'uid': uid,
            'displayName': uid,
            'roleId': role,
            'joinedAt': '2026-01-01T00:00:00.000',
          });
        }
      }

      final assigned = TaskModel(
        id: 't9',
        workspaceId: 'w2',
        title: 'Design review',
        description: '',
        type: 'normal',
        assigneeId: 'u_dev',
        workerId: 'u_dev',
        creatorId: 'u_ann',
        status: 'assigned',
        createdAt: DateTime(2026),
      );

      Future<TaskDetailViewModel> start(
        String uid,
        TaskModel task, {
        Map<String, String> w2 = const {'u_dev': 'r_dev', 'u_ann': 'r_mgr'},
      }) async {
        db = FakeFirebaseFirestore();
        await addWorkspace('w1', {'u_dev': 'r_dev', 'u_mgr': 'r_mgr'});
        await addWorkspace('w2', w2);
        await db.collection('tasks').doc(task.id).set(task.toJson());
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        container = ProviderContainer.test(
          overrides: [
            fbFirestoreProvider.overrideWithValue(db),
            sharedPreferencesProvider.overrideWithValue(prefs),
            authStateProvider.overrideWith((_) => Stream.value(_FakeUser(uid))),
            selectedWorkspaceProvider.overrideWithValue(workspace),
            appLocalizationsProvider.overrideWithValue(
              lookupAppLocalizations(const Locale('en')),
            ),
          ],
        );
        // Deliberately not listened to: an action has to work without a screen
        // watching the view model.
        return container.read(taskDetailViewModelProvider('t9').notifier);
      }

      Future<Map<String, dynamic>> stored() async =>
          (await db.doc('tasks/t9').get()).data()!;

      test("submit uses the reviewer of the task's own workspace", () async {
        final vm = await start('u_dev', assigned);
        expect(await vm.submit(assigned), isTrue);
        expect((await stored())['assigneeId'], 'u_ann');
        expect((await stored())['workerId'], 'u_dev');
      });

      test('submit completes the work of someone nobody reviews', () async {
        final task = assigned.copyWith(assigneeId: 'u_ann', workerId: 'u_ann');
        final vm = await start('u_ann', task);
        expect(await vm.submit(task), isTrue);
        expect((await stored())['status'], 'completed');
      });

      test('submit throws when nobody holds the manager role', () async {
        final vm = await start(
          'u_dev',
          assigned,
          w2: const {'u_dev': 'r_dev', 'u_qa': 'r_dev'},
        );
        await expectLater(
          vm.submit(assigned),
          throwsA(isA<NoReviewerAvailable>()),
        );
        expect((await stored())['status'], 'assigned');
        expect(
          container.read(taskDetailViewModelProvider('t9')).isBusy,
          isFalse,
        );
      });

      final submitted = assigned.copyWith(
        status: 'submitted_for_review',
        assigneeId: 'u_ann',
      );

      test('rejecting requires a reason', () async {
        final vm = await start('u_ann', submitted);
        bool reasonError() =>
            container.read(taskDetailViewModelProvider('t9')).showReasonError;

        expect(await vm.rejectTask(submitted, '   '), isFalse);
        expect((await stored())['status'], 'submitted_for_review');
        expect(reasonError(), isTrue);
        vm.clearReasonError();
        expect(reasonError(), isFalse);

        expect(await vm.rejectTask(submitted, '  Fix it  '), isTrue);
        expect((await stored())['status'], 'rejected');
        expect(((await stored())['meta'] as Map)['rejectionReason'], 'Fix it');
      });

      test('comments, checklist and due date', () async {
        final vm = await start('u_dev', assigned);
        // Several actions in a row, as on an open screen.
        container.listen(taskDetailViewModelProvider('t9'), (_, _) {});
        expect(await vm.addComment(assigned, 'Started'), isTrue);
        final comment = (await db.collection('tasks/t9/activity').get()).docs;
        expect(comment.single.data()['authorName'], 'u_dev');
        await expectLater(
          vm.addComment(assigned, ' '),
          throwsA(isA<InvalidCommentException>()),
        );
        expect(await vm.deleteComment(comment.single.id), isTrue);

        const items = [ChecklistItem(id: 'a', title: 'One')];
        expect(await vm.setChecklist(assigned, items), isTrue);
        expect(await vm.toggleChecklistItem(assigned, 'a', true), isTrue);
        expect((await stored())['checklist'], [
          {'id': 'a', 'title': 'One', 'done': true},
        ]);
        expect(await vm.setDueDate(assigned, DateTime(2026, 5)), isTrue);
        expect((await stored())['dueAt'], isNotNull);
      });

      test('an outsider is refused before anything is written', () async {
        await start('u_mgr', submitted.copyWith(assigneeId: 'u_mgr'));
        // It is the missing membership that refuses it, not a timeout.
        container.listen(workspaceContextProvider('w2'), (_, _) {});
        final context = await container.read(
          workspaceContextProvider('w2').future,
        );
        expect(context.actor, isNull);
        final vm = container.read(taskDetailViewModelProvider('t9').notifier);
        expect(await vm.approveTask(submitted), isFalse);
        expect((await stored())['status'], 'submitted_for_review');
      });
    });
  });
}
