import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/domain/models/permissions_model.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/theme/app_theme.dart';
import 'package:teamtasks/ui/features/shell/view_models/shell_view_model.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/shell_destination.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_view_model.dart';
import 'package:teamtasks/ui/features/tasks/views/tasks_screen.dart';

import '../../../../helpers/pump_app.dart';

final kNow = DateTime(2026, 5, 13, 12);

WorkspaceMemberModel _member(String uid, String name, String role) =>
    WorkspaceMemberModel(
      uid: uid,
      email: '$uid@example.com',
      displayName: name,
      roleId: role,
      joinedAt: DateTime(2026),
    );

WorkspaceContext testWorkspace({
  bool edit = false,
  bool delete = false,
  bool hasManager = true,
}) => WorkspaceContext(
  uid: 'me',
  workspace: WorkspaceModel(
    id: 'w1',
    name: 'Studio',
    color: '#336699',
    createdAt: DateTime(2026),
    roles: const {'boss': 'Boss', 'staff': 'Staff'},
    scheme: hasManager ? const {'staff': 'boss'} : const {},
  ),
  members: [
    _member('me', 'Sara Ali', 'staff'),
    _member('omar', 'عمر حسن', 'staff'),
    _member('lina', 'Lina Haddad', 'boss'),
  ],
  permissions: Permissions.fromMap({
    'tasks_edit': edit,
    'tasks_delete': delete,
  }),
);

TaskModel testTask(
  String id, {
  String? title,
  String description = '',
  TaskPriority priority = TaskPriority.normal,
  TaskStatus status = TaskStatus.assigned,
  String assigneeId = 'me',
  String? workerId,
  DateTime? dueAt,
  DateTime? createdAt,
}) => TaskModel(
  id: id,
  workspaceId: 'w1',
  title: title ?? 'Task $id',
  description: description,
  type: priority.value,
  assigneeId: assigneeId,
  workerId: workerId ?? assigneeId,
  creatorId: 'lina',
  status: status.value,
  createdAt: createdAt ?? DateTime(2026, 5),
  dueAt: dueAt,
);

class FakeDoneTasks extends DoneTasks {
  FakeDoneTasks(this.initial, {this.pages = const [], this.fails = false});

  final DoneTasksState initial;

  /// What each [loadMore] adds.
  final List<List<TaskModel>> pages;
  // ignore: riverpod_lint/avoid_public_notifier_properties
  bool fails;
  // ignore: riverpod_lint/avoid_public_notifier_properties
  int loads = 0;

  @override
  Stream<DoneTasksState> build(String workspaceId) => Stream.value(initial);

  @override
  Future<void> loadMore() async {
    final before = state.value!;
    loads++;
    state = AsyncData(
      DoneTasksState(items: before.items, hasMore: true, isLoadingMore: true),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (!ref.mounted) return;
    state = AsyncData(
      fails
          ? DoneTasksState(
              items: before.items,
              hasMore: true,
              loadMoreError: StateError('offline'),
            )
          : DoneTasksState(
              items: [...before.items, ...pages[loads - 1]],
              hasMore: loads < pages.length,
            ),
    );
  }
}

/// What the screen asked the task view model to do.
class TaskActionLog {
  final calls = <String>[];
  bool succeeds = true;
  bool noReviewer = false;
}

class _FakeDetail extends TaskDetailViewModel {
  _FakeDetail(this.log);

  final TaskActionLog log;

  @override
  TaskDetailUiState build(String taskId) => const TaskDetailUiState();

  @override
  Future<bool> submit(TaskModel task, {String? reviewerId}) async {
    log.calls.add('submit ${task.id}');
    if (log.noReviewer) throw const MissingReviewerException();
    return log.succeeds;
  }

  @override
  Future<bool> deleteTask(TaskModel task) async {
    log.calls.add('delete ${task.id}');
    return log.succeeds;
  }
}

/// The Tasks screen under a router of its own, over fake data.
class TasksHarness {
  final log = TaskActionLog();
  late GoRouter router;
  late ProviderContainer container;

  String get location => router.state.uri.toString();

  Future<void> pump(
    WidgetTester tester, {
    List<TaskModel> mine = const [],
    List<TaskModel> assigned = const [],
    FakeDoneTasks Function()? done,
    Stream<List<TaskModel>> Function()? mineStream,
    WorkspaceContext? workspace,
    bool canAdd = false,
    TaskRepository? repository,
    bool reducedMotion = false,
    DateTime Function()? clock,
    String at = '/tasks',
    Size size = TestSizes.phone,
    Locale locale = kEnglish,
    Brightness brightness = Brightness.light,
    double textScale = 1,
    Duration? retryAfter,
  }) async {
    tester.useScreen(size);
    final context = workspace ?? testWorkspace();
    container = ProviderContainer(
      retry: (_, _) => retryAfter,
      overrides: [
        clockProvider.overrideWithValue(clock ?? () => kNow),
        workspaceSelectionProvider.overrideWithValue(
          WorkspaceSelected(context.workspace),
        ),
        selectedWorkspaceProvider.overrideWithValue(context.workspace),
        workspacesProvider.overrideWith(
          (_) => Stream.value([context.workspace]),
        ),
        workspaceContextProvider('w1').overrideWith((_) => context),
        canAddTasksProvider.overrideWithValue(canAdd),
        shellAccountProvider.overrideWithValue((
          name: 'Sara Ali',
          imageUrl: null,
        )),
        myOpenTasksProvider(
          'w1',
        ).overrideWith((_) => mineStream?.call() ?? Stream.value(mine)),
        assignedByMeOpenTasksProvider(
          'w1',
        ).overrideWith((_) => Stream.value(assigned)),
        doneTasksProvider(
          'w1',
        ).overrideWith(done ?? () => FakeDoneTasks(const DoneTasksState())),
        // With a repository the actions are real.
        if (repository == null)
          taskDetailViewModelProvider.overrideWith2((_) => _FakeDetail(log))
        else
          taskRepositoryProvider.overrideWithValue(repository),
        // The detail pane belongs to another screen; it never loads here.
        taskProvider.overrideWith((_, _) => const Stream.empty()),
      ],
    );
    addTearDown(container.dispose);
    router = GoRouter(
      initialLocation: at,
      routes: [
        GoRoute(
          path: '/tasks',
          builder: (_, state) => Scaffold(
            body: ShellTabScope(
              tab: ShellTab.tasks,
              child: TasksScreen(
                tab: TasksTab.parse(state.uri.queryParameters['tab']),
              ),
            ),
          ),
          routes: [
            GoRoute(
              path: 'new',
              builder: (_, _) => const Scaffold(body: Text('new page')),
            ),
            GoRoute(
              path: ':id',
              builder: (_, state) =>
                  Scaffold(body: Text('page ${state.pathParameters['id']}')),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (_, state) => Scaffold(
                    body: Text('edit ${state.pathParameters['id']}'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerConfig: router,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: kAppLocalizationDelegates,
          theme: brightness == Brightness.light
              ? AppTheme.light(locale)
              : AppTheme.dark(locale),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: reducedMotion,
            ),
            child: child!,
          ),
        ),
      ),
    );
    await settle(tester);
  }

  /// Not pumpAndSettle: a skeleton never comes to rest.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }
}

/// A dozen open tasks as a team would have them.
List<TaskModel> sampleTasks({bool arabic = false}) {
  final titles = arabic
      ? [
          'مراجعة عقد التوريد مع أحمد قبل اجتماع الخميس',
          'إرسال الفاتورة المعدّلة للعميل',
          'تحديث صور المعرض',
          'حجز قاعة الاجتماع',
          'الاتصال بالمورّد بشأن تأخر الشحنة',
          'تجهيز العرض التقديمي للربع الثاني',
          'ترتيب ملفات الموظفين الجدد',
          'اختبار نموذج التسجيل على الهاتف',
          'كتابة ملخص اجتماع الإدارة',
          'تجديد اشتراك الخادم',
          'اقتراح ألوان جديدة للشعار',
          'أرشفة مشاريع العام الماضي',
        ]
      : [
          'Review the supply contract with Ahmad before the Thursday meeting',
          'Send the corrected invoice to the client',
          'Update the gallery photos',
          'Book the meeting room',
          'Call the supplier about the late shipment',
          'Prepare the second-quarter presentation',
          'File the new starters’ documents',
          'Test the sign-up form on a phone',
          'Write up the management meeting',
          'Renew the server subscription',
          'Suggest new colours for the logo',
          'Archive last year’s projects',
        ];
  DateTime day(int days, [int hour = 17]) => DateTime(2026, 5, 13 + days, hour);
  const p = TaskPriority.values;
  const s = TaskStatus.values;
  final rows = <(DateTime?, TaskPriority, TaskStatus, String)>[
    (day(-3), p[3], s[0], 'me'),
    (day(0, 9), p[0], s[4], 'omar'),
    (day(0), p[2], s[0], 'me'),
    (day(0, 18), p[0], s[1], 'lina'),
    (day(1), p[3], s[0], 'omar'),
    (day(2), p[0], s[2], 'lina'),
    (day(4), p[2], s[0], 'me'),
    (day(5), p[0], s[0], 'omar'),
    (day(12), p[0], s[0], 'me'),
    (day(30), p[2], s[0], 'me'),
    (null, p[1], s[0], 'omar'),
    (null, p[0], s[0], 'me'),
  ];
  return [
    for (final (i, (due, priority, status, who)) in rows.indexed)
      testTask(
        't$i',
        title: titles[i],
        dueAt: due,
        priority: priority,
        status: status,
        assigneeId: who,
        workerId: who == 'lina' ? 'me' : who,
      ),
  ];
}
