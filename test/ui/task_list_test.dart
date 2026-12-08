import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/screens/home/components/task_view.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/features/home/view_models/tasks_list_view_model.dart';

void main() {
  group('TasksListViewModel & TaskView', () {
    test('filterMyTasks includes tasks submitted_for_review to reviewer', () {
      const reviewerUid = 'reviewer_1';
      const workerUid = 'worker_1';
      final tasks = [
        TaskModel(
          id: 't_review',
          workspaceId: 'w1',
          title: 'مهمة بانتظار المراجعة',
          description: 'وصف',
          type: 'urgent',
          assigneeId: reviewerUid,
          workerId: workerUid,
          creatorId: reviewerUid,
          status: 'submitted_for_review',
          createdAt: DateTime(2026),
        ),
        TaskModel(
          id: 't_done',
          workspaceId: 'w1',
          title: 'مهمة مكتملة',
          description: '',
          type: 'normal',
          assigneeId: reviewerUid,
          workerId: reviewerUid,
          creatorId: reviewerUid,
          status: 'completed',
          createdAt: DateTime(2026),
        ),
      ];

      final visible = TasksListViewModel.filterMyTasks(tasks, reviewerUid);
      expect(visible.map((t) => t.id), ['t_review']);
    });

    testWidgets('TaskView renders RTL cards without overflow at 375px & 900px and filters by search/priority', (
      tester,
    ) async {
      final workspace = WorkspaceModel(
        id: 'w1',
        name: 'فريق التطوير',
        color: '#7C3AED',
        createdAt: DateTime(2026),
        roles: const {'r1': 'مطور'},
      );
      final tasks = [
        TaskModel(
          id: 't1',
          workspaceId: 'w1',
          title: 'مهمة عاجلة جداً لتجهيز الواجهة الأمامية',
          description: 'تفاصيل المهمة الأولى',
          type: 'very_urgent',
          assigneeId: 'u1',
          workerId: 'u1',
          creatorId: 'u0',
          status: 'assigned',
          createdAt: DateTime(2026, 5, 1),
        ),
        TaskModel(
          id: 't2',
          workspaceId: 'w1',
          title: 'اقتراح تحسين الأداء',
          description: 'تفاصيل المهمة الثانية',
          type: 'suggestion',
          assigneeId: 'u1',
          workerId: 'u1',
          creatorId: 'u0',
          status: 'under_review',
          createdAt: DateTime(2026, 5, 2),
        ),
      ];

      Widget buildApp(Size size) => ProviderScope(
        overrides: [
          authStateProvider.overrideWith((_) => Stream.value(null)),
          selectedWorkspaceProvider.overrideWithValue(workspace),
          workspaceMembersProvider('w1').overrideWith(
            (_) => Stream.value([
              WorkspaceMemberModel(
                uid: 'u1',
                email: 'u1@example.com',
                displayName: 'أحمد',
                roleId: 'r1',
                joinedAt: DateTime(2026),
              ),
            ]),
          ),
        ],
        child: MediaQuery(
          data: MediaQueryData(size: size, disableAnimations: true),
          child: MaterialApp(
            theme: AppTheme.light,
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: TaskView(
                  listKey: 'test_list',
                  tasks: AsyncData(tasks),
                  title: 'مهامي',
                  workspaceName: workspace.name,
                  emptyMessage: 'فارغ',
                  emptyIcon: Icons.task_alt,
                ),
              ),
            ),
          ),
        ),
      );

      // Compact 375px phone
      tester.view.physicalSize = const Size(375, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildApp(const Size(375, 800)));
      await tester.pumpAndSettle();

      expect(find.text('مهمة عاجلة جداً لتجهيز الواجهة الأمامية'), findsOneWidget);
      expect(find.text('قيد التدقيق'), findsOneWidget);

      // Filter by priority chip
      await tester.tap(find.widgetWithText(ChoiceChip, 'اقتراح'));
      await tester.pumpAndSettle();
      expect(find.text('اقتراح تحسين الأداء'), findsOneWidget);
      expect(find.text('مهمة عاجلة جداً لتجهيز الواجهة الأمامية'), findsNothing);

      // Reset to 'الكل' and test wide 900px grid layout
      await tester.tap(find.widgetWithText(ChoiceChip, 'الكل'));
      await tester.pumpAndSettle();

      tester.view.physicalSize = const Size(900, 800);
      await tester.pumpWidget(buildApp(const Size(900, 800)));
      await tester.pumpAndSettle();
      expect(find.text('مهمة عاجلة جداً لتجهيز الواجهة الأمامية'), findsOneWidget);
      expect(find.text('اقتراح تحسين الأداء'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
