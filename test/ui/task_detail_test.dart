import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/permissions_model.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/screens/tasks/task_detail_screen.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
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
  });
}
