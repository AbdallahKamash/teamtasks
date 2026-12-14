import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/screens/tasks/add_task_screen.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/features/tasks/view_models/add_task_view_model.dart';

void main() {
  group('AddTaskViewModel & AddTaskScreen', () {
    final workspace = WorkspaceModel(
      id: 'w1',
      name: 'فريق العمل',
      color: '#7C3AED',
      createdAt: DateTime(2026),
      roles: const {'r_admin': 'مدير', 'r_dev': 'مطور'},
      scheme: const {'r_dev': 'r_admin'},
    );

    final members = [
      WorkspaceMemberModel(
        uid: 'u_admin',
        email: 'admin@test.com',
        displayName: 'المدير',
        roleId: 'r_admin',
        joinedAt: DateTime(2026),
      ),
      WorkspaceMemberModel(
        uid: 'u_dev',
        email: 'dev@test.com',
        displayName: 'المطور',
        roleId: 'r_dev',
        joinedAt: DateTime(2026),
      ),
    ];

    test('computeEligibleAssignees includes subordinates and self', () {
      final forAdmin = AddTaskViewModel.computeEligibleAssignees(
        workspace: workspace,
        members: members,
        currentUid: 'u_admin',
      );
      expect(forAdmin.map((m) => m.uid), ['u_admin', 'u_dev']);

      // Dev has no subordinates, still gets self-assignment fallback.
      final forDev = AddTaskViewModel.computeEligibleAssignees(
        workspace: workspace,
        members: members,
        currentUid: 'u_dev',
      );
      expect(forDev.map((m) => m.uid), ['u_dev']);
    });

    testWidgets(
      'editing task with non-eligible assignee does not crash dropdown',
      (tester) async {
        final staleTask = TaskModel(
          id: 't1',
          workspaceId: 'w1',
          title: 'مهمة قديمة',
          description: 'تفاصيل',
          type: 'urgent',
          assigneeId: 'u_removed_user',
          workerId: 'u_removed_user',
          creatorId: 'u_admin',
          status: 'assigned',
          createdAt: DateTime(2026),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              selectedWorkspaceProvider.overrideWithValue(workspace),
              authStateProvider.overrideWith((_) => Stream.value(null)),
              workspaceMembersProvider(
                'w1',
              ).overrideWith((_) => Stream.value(members)),
            ],
            child: MaterialApp(
              locale: const Locale('ar'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: kAppLocalizationDelegates,
              theme: AppTheme.light,
              home: AddTaskScreen(task: staleTask),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('تعديل المهمة'), findsOneWidget);
        expect(find.text('مهمة قديمة'), findsOneWidget);
        final scroll = tester.widget<SingleChildScrollView>(
          find.byType(SingleChildScrollView),
        );
        expect(
          scroll.keyboardDismissBehavior,
          ScrollViewKeyboardDismissBehavior.onDrag,
        );
        final titleField = tester.widget<TextField>(
          find.descendant(
            of: find.byType(TextFormField).first,
            matching: find.byType(TextField),
          ),
        );
        expect(titleField.textInputAction, TextInputAction.next);
        expect(tester.takeException(), isNull);
      },
    );
    testWidgets('blocks saving and offers retry when members fail to load', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            selectedWorkspaceProvider.overrideWithValue(workspace),
            authStateProvider.overrideWith((_) => Stream.value(null)),
            workspaceMembersProvider(
              'w1',
            ).overrideWith((_) => Stream.error(Exception('offline'))),
          ],
          child: MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: kAppLocalizationDelegates,
            theme: AppTheme.light,
            home: const AddTaskScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('تعذّر تحميل الأعضاء'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);
      final save = tester.widget<AppPrimaryButton>(
        find.widgetWithText(AppPrimaryButton, 'حفظ المهمة'),
      );
      expect(save.onPressed, isNull);
    });
  });
}
