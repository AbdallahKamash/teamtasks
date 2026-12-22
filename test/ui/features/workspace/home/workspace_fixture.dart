import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/membership_repository.dart';
import 'package:teamtasks/data/repositories/workspace_repository.dart';
import 'package:teamtasks/domain/models/permissions_model.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/theme/app_theme.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/shell/view_models/shell_view_model.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/pump_app.dart';

const kLongDescription =
    'Everything for the new office: the floor plan, the suppliers, the permits '
    'and the move itself. Weekly review every Sunday morning. Ask Sara before '
    'you order anything, and keep the signed contracts in the shared folder so '
    'that accounting can find them at the end of the month.';

WorkspaceModel fakeWorkspace(
  String id,
  String name, {
  String color = '#2f6bdb',
  String? description,
  String? logoUrl,
}) => WorkspaceModel(
  id: id,
  name: name,
  color: color,
  createdAt: DateTime(2026),
  description: description,
  logoUrl: logoUrl,
  roles: const {'admin': 'Admin', 'worker': 'Site engineer'},
);

final kStudio = fakeWorkspace(
  'w1',
  'Studio North',
  description: kLongDescription,
);
final kOffice = fakeWorkspace('w2', 'Head office', color: '#96653a');

final kPeople = [
  for (final (i, name) in [
    'Sara Ali',
    'Omar Nabil',
    'Lina Haddad',
    'Yousef Karam',
    'Maya Saleh',
    'Adam Reed',
  ].indexed)
    WorkspaceMemberModel(
      uid: 'u${i + 1}',
      email: 'u${i + 1}@example.com',
      displayName: name,
      joinedAt: DateTime(2026),
      roleId: i == 0 ? 'admin' : 'worker',
    ),
];

final kAdmin = Permissions.fromMap(defaultPermissionMap(allEnabled: true));
final kPlain = Permissions.fromMap(const {'tasks_add': true});

TaskModel _task(int i) => TaskModel(
  id: 't$i',
  workspaceId: 'w1',
  title: 'Task $i',
  description: '',
  type: TaskPriority.normal.value,
  assigneeId: 'u1',
  workerId: 'u1',
  creatorId: 'u2',
  status: TaskStatus.assigned.value,
  createdAt: DateTime(2026),
);

class FakeWorkspaces extends Fake implements WorkspaceRepository {
  /// Asked for a workspace that is not in the user's list.
  @override
  Stream<List<WorkspaceModel>> watchWorkspacesByIds(List<String> ids) =>
      Stream.value(const []);

  final created = <WorkspaceModel>[];
  final updated = <WorkspaceModel>[];
  final deleted = <String>[];
  Object? error;

  /// Called with each new workspace, for the list to follow.
  void Function(WorkspaceModel workspace)? onCreated;

  @override
  Future<String> createWorkspace(
    WorkspaceModel workspace,
    String creatorId,
    String creatorName,
    String creatorEmail, {
    String? creatorPfp,
  }) async {
    if (error case final error?) throw error;
    created.add(workspace);
    onCreated?.call(workspace.copyWith(id: 'new'));
    return 'new';
  }

  @override
  Future<void> updateWorkspace(WorkspaceModel workspace) async {
    if (error case final error?) throw error;
    updated.add(workspace);
  }

  @override
  Future<void> deleteWorkspace(
    String workspaceId, {
    required String callerUid,
  }) async {
    if (error case final error?) throw error;
    deleted.add(workspaceId);
  }
}

class FakeMemberships extends Fake implements MembershipRepository {
  final left = <String>[];
  Object? error;

  @override
  Future<void> leaveWorkspace(String workspaceId, {required String uid}) async {
    if (error case final error?) throw error;
    left.add(workspaceId);
  }
}

/// A workspace surface with fake data under a router that shows where the
/// surface navigated to.
class WorkspaceHarness {
  WorkspaceHarness({
    List<WorkspaceModel>? workspaces,
    this.source,
    this.permissions,
    this.role = 'admin',
    this.membersSource,
    this.done = const DoneTasksState(),
    this.openTasks = 7,
  }) : list = BehaviorSubject.seeded(workspaces ?? [kStudio, kOffice]) {
    workspaceRepository.onCreated = (created) =>
        list.add([created, ...list.value]);
  }

  /// The user's workspaces, to change while a test runs.
  final BehaviorSubject<List<WorkspaceModel>> list;

  /// Replaces [list] for loading and failures.
  final Stream<List<WorkspaceModel>> Function()? source;

  /// The user's; every one when null.
  final Permissions? permissions;
  final String? role;

  /// Replaces the members for loading and failures.
  final Stream<List<WorkspaceMemberModel>> Function()? membersSource;

  /// The workspaces whose members were listened to.
  final membersOpened = <String>[];
  final DoneTasksState done;
  final int openTasks;

  final workspaceRepository = FakeWorkspaces();
  final membershipRepository = FakeMemberships();
  late ProviderContainer container;
  late GoRouter router;

  String get location => router.state.uri.toString();
  String? get selectedId => container.read(selectedWorkspaceProvider)?.id;

  /// Opens [screen] at `/`, or with [pushed] on top of another page.
  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    Locale locale = kEnglish,
    Brightness brightness = Brightness.light,
    double textScale = 1,
    Size size = TestSizes.phone,
    bool pushed = false,
    bool reducedMotion = false,
    bool shot = false,
  }) async {
    tester.useScreen(size);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        appLocalizationsProvider.overrideWithValue(
          lookupAppLocalizations(locale),
        ),
        authStateProvider.overrideWith((_) => Stream.value(FakeUser('u1'))),
        currentUserDataProvider.overrideWith((_) => Stream.value(null)),
        shellAccountProvider.overrideWithValue((
          name: 'Sara Ali',
          imageUrl: null,
        )),
        canAddTasksProvider.overrideWithValue(false),
        workspaceRepositoryProvider.overrideWithValue(workspaceRepository),
        membershipRepositoryProvider.overrideWithValue(membershipRepository),
        workspaceIdsProvider.overrideWith((_) => Stream.value(const [])),
        workspacesProvider.overrideWith((_) => source?.call() ?? list.stream),
        workspaceMembersProvider.overrideWith((_, id) {
          membersOpened.add(id);
          return membersSource?.call() ??
              Stream.value([
                kPeople.first.copyWith(roleId: role),
                ...kPeople.skip(1),
              ]);
        }),
        myRoleIdsProvider.overrideWith(
          (_) => list.stream.map((all) => {for (final w in all) w.id: role}),
        ),
        rolePermissionsProvider.overrideWith(
          (_, _) => Stream.value({'admin': (permissions ?? kAdmin).toMap()}),
        ),
        myOpenTasksProvider.overrideWith(
          (_, _) =>
              Stream.value([for (var i = 0; i < openTasks; i++) _task(i)]),
        ),
        doneTasksProvider.overrideWithBuild((_, _) => Stream.value(done)),
      ],
    );
    addTearDown(container.dispose);
    // The router keeps this one alive in the app.
    container.listen(authStateProvider, (_, _) {});

    GoRoute page(String path, Widget child) =>
        GoRoute(path: path, builder: (_, _) => child);
    router = GoRouter(
      initialLocation: pushed ? '/below' : '/',
      routes: [
        page('/', screen),
        page('/below', const Scaffold(body: Text('below'))),
        // Wherever the surface goes.
        page('/:rest(.*)', const Scaffold()),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          scaffoldMessengerKey: TTSnackbar.messengerKey,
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
            child: shot
                ? RepaintBoundary(key: const Key('shot'), child: child)
                : child!,
          ),
        ),
      ),
    );
    await settle(tester);
    if (pushed) {
      router.push<void>('/').ignore();
      await settle(tester);
    }
  }

  /// Not pumpAndSettle: a skeleton never comes to rest.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
}
