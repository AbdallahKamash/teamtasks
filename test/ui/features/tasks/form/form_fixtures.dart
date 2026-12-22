import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/activity_repository.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/data/services/network_status_service.dart';
import 'package:teamtasks/domain/models/permissions_model.dart';
import 'package:teamtasks/domain/models/task_draft.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/theme/app_theme.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/tasks/views/quick_add_sheet.dart';
import 'package:teamtasks/ui/features/tasks/views/task_form_screen.dart';

import '../../../../helpers/pump_app.dart';

final l10nEn = lookupAppLocalizations(kEnglish);
final l10nAr = lookupAppLocalizations(kArabic);

/// A Wednesday morning.
final testNow = DateTime(2026, 5, 6, 9, 30);

final testWorkspace = WorkspaceModel(
  id: 'w1',
  name: 'Harbour Studio',
  color: '#1E7A46',
  createdAt: DateTime(2026),
  roles: const {'r_lead': 'Studio lead', 'r_design': 'Designer'},
  scheme: const {'r_design': 'r_lead'},
);

WorkspaceMemberModel _member(String uid, String name, String role) =>
    WorkspaceMemberModel(
      uid: uid,
      email: '$uid@test.com',
      displayName: name,
      roleId: role,
      joinedAt: DateTime(2026),
    );

final testMembers = [
  _member('u_me', 'Layla Haddad', 'r_lead'),
  _member('u_omar', 'Omar Nasser', 'r_design'),
  _member('u_sara', 'سارة المصري', 'r_design'),
];

WorkspaceContext testContext({
  bool canAdd = true,
  bool canEdit = true,
  List<WorkspaceMemberModel>? members,
  String workspaceId = 'w1',
}) => WorkspaceContext(
  uid: 'u_me',
  workspace: testWorkspace.copyWith(id: workspaceId),
  members: members ?? testMembers,
  permissions: Permissions.fromMap({
    'tasks_add': canAdd,
    'tasks_edit': canEdit,
  }),
);

TaskModel testTask({
  String title = 'Order the fabric samples',
  String description = 'Three swatches of each colour.',
  String status = 'assigned',
  String? assigneeId = 'u_omar',
}) => TaskModel(
  id: 't1',
  workspaceId: 'w1',
  title: title,
  description: description,
  type: 'urgent',
  assigneeId: assigneeId,
  workerId: 'u_omar',
  creatorId: 'u_me',
  status: status,
  createdAt: DateTime(2026, 5),
  dueAt: DateTime(2026, 5, 8, 15),
);

/// Records what is saved instead of writing it.
class FakeTaskRepository extends Fake implements TaskRepository {
  final created = <TaskDraft>[];
  final edited = <TaskDraft>[];

  /// Thrown by the next writes when set.
  Object? error;

  /// Holds writes back until it completes.
  Completer<void>? gate;

  Future<void> _write() async {
    await gate?.future;
    if (error case final error?) throw error;
  }

  @override
  Future<String> createTask(
    TaskDraft draft, {
    required TaskActor actor,
    AppLocalizations? l10n,
  }) async {
    await _write();
    created.add(draft);
    return 'new-task';
  }

  @override
  Future<void> editTask(
    String taskId,
    TaskDraft draft, {
    required TaskActor actor,
  }) async {
    await _write();
    edited.add(draft);
  }
}

class FakeNetworkStatus extends NetworkStatus {
  FakeNetworkStatus(this._status);

  final AppConnectionStatus _status;

  @override
  AppConnectionStatus build() => _status;
}

/// A home page from which the sheet and the form open, in a real router.
class FormHarness {
  FormHarness(this.tester);

  final WidgetTester tester;
  final repository = FakeTaskRepository();

  /// Emits the task that is being edited.
  final task = StreamController<TaskModel?>.broadcast();
  late GoRouter router;

  Future<void> pump({
    String location = '/',
    Size size = TestSizes.phone,
    Locale locale = kEnglish,
    Brightness brightness = Brightness.light,
    double textScale = 1,
    AppConnectionStatus network = AppConnectionStatus.online,
    FutureOr<WorkspaceContext> Function()? context,
    TaskModel? initialTask,
    WorkspaceSelection? selection,
    List<Override> overrides = const [],
    bool settle = true,
  }) async {
    tester.useScreen(size);
    addTearDown(task.close);
    router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => unawaited(showQuickAddSheet(context)),
                child: const Text('home'),
              ),
            ),
          ),
        ),
        GoRoute(path: '/tasks/new', builder: (_, _) => const TaskFormScreen()),
        GoRoute(
          path: '/tasks/:id',
          builder: (_, state) =>
              Scaffold(body: Text('detail ${state.pathParameters['id']}')),
        ),
        GoRoute(
          path: '/tasks/:id/edit',
          builder: (_, state) =>
              TaskFormScreen(taskId: state.pathParameters['id']),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          clockProvider.overrideWithValue(() => testNow),
          nowProvider.overrideWithValue(testNow),
          taskRepositoryProvider.overrideWithValue(repository),
          appLocalizationsProvider.overrideWithValue(
            lookupAppLocalizations(locale),
          ),
          networkStatusProvider.overrideWith(() => FakeNetworkStatus(network)),
          selectedWorkspaceProvider.overrideWithValue(testWorkspace),
          workspaceSelectionProvider.overrideWithValue(
            selection ?? WorkspaceSelected(testWorkspace),
          ),
          workspaceContextProvider.overrideWith(
            (_, id) =>
                context == null ? testContext(workspaceId: id) : context(),
          ),
          taskProvider('t1').overrideWith((_) async* {
            if (initialTask != null) yield initialTask;
            yield* task.stream;
          }),
          ...overrides,
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: TTSnackbar.messengerKey,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: kAppLocalizationDelegates,
          theme: brightness == Brightness.light
              ? AppTheme.light(locale)
              : AppTheme.dark(locale),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (location != '/') {
      unawaited(router.push<void>(location));
      if (settle) {
        await tester.pumpAndSettle();
      } else {
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }
    }
  }

  Future<void> openSheet() async {
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
  }

  /// Another version of the task arrives.
  Future<void> emit(TaskModel? next) async {
    task.add(next);
    await tester.pumpAndSettle();
  }

  /// Covers the bottom [height] of the screen, as the keyboard does.
  void showKeyboard([double height = 300]) =>
      tester.view.viewInsets = FakeViewPadding(bottom: height);
}
