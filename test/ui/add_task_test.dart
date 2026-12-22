import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/domain/models/checklist_item.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/screens/tasks/add_task_screen.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/core/widgets/app_buttons.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/tasks/view_models/add_task_view_model.dart';

class _FakeUser extends Fake implements User {
  @override
  String get uid => 'u_admin';
}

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

    WorkspaceContext contextFor(String uid) => WorkspaceContext(
      uid: uid,
      workspace: workspace,
      members: members,
      permissions: emptyPermissions(),
    );

    TaskModel task({
      String status = 'assigned',
      String assigneeId = 'u_dev',
      String title = 'Old title',
    }) => TaskModel(
      id: 't1',
      workspaceId: 'w1',
      title: title,
      description: '',
      type: 'normal',
      assigneeId: assigneeId,
      workerId: 'u_dev',
      creatorId: 'u_admin',
      status: status,
      createdAt: DateTime(2026),
    );

    test('assigneesFor leaves the worker out while a task is in review', () {
      List<String> uids(TaskModel? task) => [
        for (final m in AddTaskViewModel.assigneesFor(
          contextFor('u_admin'),
          task,
        ))
          m.uid,
      ];
      expect(uids(null), ['u_admin', 'u_dev']);
      expect(uids(task()), ['u_admin', 'u_dev']);
      expect(uids(task(status: 'under_review')), ['u_admin']);
    });

    group('saving', () {
      late FakeFirebaseFirestore db;
      late ProviderContainer container;

      setUp(() {
        db = FakeFirebaseFirestore();
        container = ProviderContainer.test(
          overrides: [
            fbFirestoreProvider.overrideWithValue(db),
            authStateProvider.overrideWith((_) => Stream.value(_FakeUser())),
            selectedWorkspaceProvider.overrideWithValue(
              workspace.copyWith(id: 'w_selected'),
            ),
            workspaceContextProvider(
              'w1',
            ).overrideWith((_) => contextFor('u_admin')),
            workspaceContextProvider('w_selected').overrideWith(
              (_) => WorkspaceContext(
                uid: 'u_admin',
                workspace: workspace.copyWith(id: 'w_selected'),
                members: members,
                permissions: emptyPermissions(),
              ),
            ),
            appLocalizationsProvider.overrideWithValue(
              lookupAppLocalizations(const Locale('en')),
            ),
          ],
        );
      });

      Future<Map<String, dynamic>> stored() async =>
          (await db.collection('tasks').get()).docs.single.data();

      test('a new task needs an assignee and goes to the selection', () async {
        final provider = addTaskViewModelProvider(null);
        container.listen(provider, (_, _) {});
        final vm = container.read(provider.notifier);
        expect(await vm.submit(title: 'New', description: ''), isFalse);

        vm
          ..setAssignee('u_dev')
          ..setDueAt(DateTime(2026, 5))
          ..setChecklist(const [ChecklistItem(id: 'a', title: 'One')]);
        expect(await vm.submit(title: 'New', description: ''), isTrue);

        final data = await stored();
        expect(data['workspaceId'], 'w_selected');
        expect(data['assigneeId'], 'u_dev');
        expect(data['workerId'], 'u_dev');
        expect(data['creatorId'], 'u_admin');
        expect(data['dueAt'], isNotNull);
        expect(data['checklist'], hasLength(1));
      });

      test('a live update neither resets the form nor is undone', () async {
        await db.doc('tasks/t1').set(task().toJson());
        final provider = addTaskViewModelProvider('t1');
        container.listen(provider, (_, _) {});
        expect(container.read(provider).isLoading, isTrue);
        await pumpEventQueue();
        final vm = container.read(provider.notifier)
          ..setType(TaskPriority.urgent);

        // Meanwhile the worker hands it in and somebody renames it.
        await db.doc('tasks/t1').update({
          'status': 'submitted_for_review',
          'assigneeId': 'u_admin',
          'title': 'Renamed',
        });
        await pumpEventQueue();
        expect(container.read(provider).type, TaskPriority.urgent);
        expect(container.read(provider).original?.title, 'Old title');

        expect(
          await vm.submit(title: 'Old title', description: 'More'),
          isTrue,
        );
        final data = await stored();
        expect(data['type'], 'urgent');
        expect(data['description'], 'More');
        expect(data['title'], 'Renamed');
        expect(data['status'], 'submitted_for_review');
        expect(data['assigneeId'], 'u_admin');
        expect(data['workerId'], 'u_dev');
      });

      test('an assignee who has left does not block an edit', () async {
        await db.doc('tasks/t1').set(task(assigneeId: 'u_left').toJson());
        final provider = addTaskViewModelProvider('t1');
        container.listen(provider, (_, _) {});
        await pumpEventQueue();
        final vm = container.read(provider.notifier);
        expect(await vm.submit(title: 'New', description: ''), isTrue);
        expect((await stored())['assigneeId'], 'u_left');
      });

      test('picking the original assignee again is not a change', () async {
        await db.doc('tasks/t1').set(task().toJson());
        final provider = addTaskViewModelProvider('t1');
        container.listen(provider, (_, _) {});
        await pumpEventQueue();
        final vm = container.read(provider.notifier)..setAssignee('u_admin');
        expect(container.read(provider).assigneeChanged, isTrue);
        vm.setAssignee('u_dev');
        expect(container.read(provider).assigneeChanged, isFalse);

        expect(await vm.submit(title: 'Old title', description: ''), isTrue);
        final activity = await db.collection('tasks/t1/activity').get();
        expect(activity.docs, isEmpty);
      });

      test('an invalid checklist is refused with a typed error', () async {
        final provider = addTaskViewModelProvider(null);
        container.listen(provider, (_, _) {});
        final vm = container.read(provider.notifier)
          ..setChecklist(const [ChecklistItem(id: 'a', title: ' ')]);
        await expectLater(
          vm.submit(title: 'New', description: ''),
          throwsA(isA<InvalidChecklistException>()),
        );
      });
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
              taskProvider('t1').overrideWith((_) => Stream.value(staleTask)),
              workspaceContextProvider(
                'w1',
              ).overrideWith((_) => contextFor('u_admin')),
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
            workspaceContextProvider(
              'w1',
            ).overrideWith((_) => Future.error(Exception('offline'))),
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
