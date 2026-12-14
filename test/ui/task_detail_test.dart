import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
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

    test(
      'canCurrentUserSubmit & canCurrentUserReview enforce lifecycle guards',
      () {
        final assignedTask = TaskModel(
          id: 't1',
          workspaceId: 'w1',
          title: 'بناء واجهة',
          description: '',
          type: 'normal',
          assigneeId: 'u_dev',
          workerId: 'u_dev',
          creatorId: 'u_mgr',
          status: 'assigned',
          createdAt: DateTime(2026),
        );
        expect(
          TaskDetailViewModel.canCurrentUserSubmit(assignedTask, 'u_dev'),
          isTrue,
        );
        expect(
          TaskDetailViewModel.canCurrentUserSubmit(assignedTask, 'u_mgr'),
          isFalse,
        );
        expect(
          TaskDetailViewModel.canCurrentUserReview(assignedTask, 'u_mgr'),
          isFalse,
        );

        final reviewTask = assignedTask.copyWith(
          status: 'submitted_for_review',
          assigneeId: 'u_mgr',
        );
        expect(
          TaskDetailViewModel.canCurrentUserSubmit(reviewTask, 'u_dev'),
          isFalse,
        );
        expect(
          TaskDetailViewModel.canCurrentUserReview(reviewTask, 'u_mgr'),
          isTrue,
        );
        expect(
          TaskDetailViewModel.canCurrentUserReview(reviewTask, 'u_dev'),
          isFalse,
        );

        final underReviewTask = reviewTask.copyWith(status: 'under_review');
        expect(
          TaskDetailViewModel.canCurrentUserReview(underReviewTask, 'u_mgr'),
          isTrue,
        );
      },
    );

    test('computeEligibleReassignMembers terminates on cyclic scheme', () {
      final cyclicWorkspace = WorkspaceModel(
        id: 'w_cyc',
        name: 'حلقة',
        color: '#7C3AED',
        createdAt: DateTime(2026),
        roles: const {'r1': 'أول', 'r2': 'ثاني'},
        scheme: const {'r1': 'r2', 'r2': 'r1'},
      );
      final cyclicMembers = [
        WorkspaceMemberModel(
          uid: 'u1',
          email: 'u1@test.com',
          displayName: 'الأول',
          roleId: 'r1',
          joinedAt: DateTime(2026),
        ),
        WorkspaceMemberModel(
          uid: 'u2',
          email: 'u2@test.com',
          displayName: 'الثاني',
          roleId: 'r2',
          joinedAt: DateTime(2026),
        ),
      ];

      final eligible = TaskDetailViewModel.computeEligibleReassignMembers(
        workspace: cyclicWorkspace,
        members: cyclicMembers,
        currentUid: 'u1',
      );
      expect(eligible.map((m) => m.uid).toSet(), {'u1', 'u2'});
    });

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
              selectedWorkspaceProvider.overrideWithValue(workspace),
              workspaceMembersProvider(
                'w1',
              ).overrideWith((_) => Stream.value(members)),
              taskByIdProvider('t_rev').overrideWith((_) => Stream.value(task)),
              currentUserPermissionsProvider.overrideWithValue(
                AsyncData(
                  Permissions(
                    workspace: WorkspacePermissions(edit: false, delete: false),
                    tasks: TasksPermissions(
                      add: true,
                      edit: true,
                      delete: false,
                    ),
                    messages: MessagesPermissions(
                      add: false,
                      edit: false,
                      delete: false,
                    ),
                    roles: RolesPermissions(
                      add: false,
                      edit: false,
                      delete: false,
                    ),
                    people: PeoplePermissions(
                      add: false,
                      edit: false,
                      delete: false,
                    ),
                  ),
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

      test(
        'findReviewer returns the parent-role member, or null at the top',
        () {
          expect(
            TaskDetailViewModel.findReviewer(
              workspace: workspace,
              members: members,
              uid: 'u_dev',
            )?.uid,
            'u_mgr',
          );
          expect(
            TaskDetailViewModel.findReviewer(
              workspace: workspace,
              members: members,
              uid: 'u_mgr',
            ),
            isNull,
          );
        },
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

    group('rejectTask', () {
      final submitted = TaskModel(
        id: 't9',
        workspaceId: 'w1',
        title: 'مراجعة التصميم',
        description: '',
        type: 'normal',
        assigneeId: 'u_mgr',
        workerId: 'u_dev',
        creatorId: 'u_mgr',
        status: 'submitted_for_review',
        createdAt: DateTime(2026),
      );

      ProviderContainer containerWith(_RecordingTaskRepository repo) {
        final container = ProviderContainer(
          overrides: [
            taskRepositoryProvider.overrideWithValue(repo),
            appLocalizationsProvider.overrideWithValue(
              lookupAppLocalizations(const Locale('en')),
            ),
          ],
        );
        addTearDown(container.dispose);
        return container;
      }

      test('requires a reason and does not reject without one', () async {
        final repo = _RecordingTaskRepository();
        final container = containerWith(repo);
        final vm = container.read(taskDetailViewModelProvider('t9').notifier);

        final ok = await vm.rejectTask(submitted, '   ');

        expect(ok, isFalse);
        expect(repo.rejectedReasons, isEmpty);
        expect(
          container.read(taskDetailViewModelProvider('t9')).showReasonError,
          isTrue,
        );

        vm.clearReasonError();
        expect(
          container.read(taskDetailViewModelProvider('t9')).showReasonError,
          isFalse,
        );
      });

      test('rejects with a trimmed reason', () async {
        final repo = _RecordingTaskRepository();
        final vm = containerWith(
          repo,
        ).read(taskDetailViewModelProvider('t9').notifier);

        final ok = await vm.rejectTask(submitted, '  Fix the spacing  ');

        expect(ok, isTrue);
        expect(repo.rejectedReasons, ['Fix the spacing']);
      });
    });
  });
}

class _RecordingTaskRepository extends Fake implements TaskRepository {
  final rejectedReasons = <String>[];

  @override
  Future<void> rejectTask({
    required TaskModel task,
    required String reason,
    String? returnAssigneeId,
    AppLocalizations? l10n,
  }) async {
    rejectedReasons.add(reason);
  }
}
