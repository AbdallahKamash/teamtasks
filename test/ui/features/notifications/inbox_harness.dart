import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/notification_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/invitation_repository.dart';
import 'package:teamtasks/data/repositories/notification_repository.dart';
import 'package:teamtasks/domain/models/notification_model.dart';
import 'package:teamtasks/domain/models/pending_assignment_model.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/theme/app_theme.dart';
import 'package:teamtasks/ui/features/notifications/views/inbox_screen.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/shell/view_models/shell_view_model.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

/// Tuesday noon.
final kNow = DateTime(2026, 12, 22, 12);

WorkspaceModel workspace(
  String id,
  String name, {
  String color = '#336699',
  Map<String, String> roles = const {'r1': 'Designer'},
}) => WorkspaceModel(
  id: id,
  name: name,
  color: color,
  roles: roles,
  createdAt: DateTime(2026),
);

PendingAssignmentModel invitation(
  String id, {
  String inviter = 'Omar Nabil',
  Duration ago = const Duration(hours: 3),
}) => PendingAssignmentModel(
  id: 'invite_$id',
  workspaceId: id,
  inviterName: inviter,
  inviterId: 'u2',
  roleId: 'r1',
  email: 'u1@test.com',
  createdAt: kNow.subtract(ago),
);

AppNotificationModel notification(
  String id, {
  DateTime? at,
  bool read = false,
  NotificationType type = NotificationType.taskAssigned,
  String task = 'Order the cables',
  String? relatedId = 'task1',
  String workspaceId = 'w1',
  String? title,
  String? reason,
}) => AppNotificationModel(
  id: id,
  userId: 'u1',
  workspaceId: workspaceId,
  title: title ?? '',
  body: '',
  type: type.value,
  relatedId: relatedId,
  createdAt: at ?? kNow.subtract(const Duration(hours: 2)),
  isRead: read,
  params: title != null ? null : {'taskTitle': task, 'reason': ?reason},
);

/// A list that can fail, and that the fakes below change like the local cache
/// does: at once, before the server has answered.
class LiveList<T> {
  LiveList(this.items);

  /// Null while loading.
  List<T>? items;
  Object? error;
  int loads = 0;
  final _changes = StreamController<List<T>>.broadcast();

  Stream<List<T>> watch() async* {
    loads++;
    if (error case final error?) throw error;
    if (items case final items?) yield items;
    yield* _changes.stream;
  }

  void set(List<T> next) {
    items = next;
    _changes.add(next);
  }
}

class FakeNotifications extends Fake implements NotificationRepository {
  FakeNotifications(this.list);

  final LiveList<AppNotificationModel> list;
  final marked = <String>[];
  int markedAll = 0;
  Object? error;

  void _read(bool Function(AppNotificationModel n) which) => list.set([
    for (final n in list.items!) which(n) ? n.copyWith(isRead: true) : n,
  ]);

  @override
  Future<void> markAsRead(String notificationId) async {
    marked.add(notificationId);
    if (error case final error?) throw error;
    _read((n) => n.id == notificationId);
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    markedAll++;
    if (error case final error?) throw error;
    _read((_) => true);
  }
}

class FakeInvitations extends Fake implements InvitationRepository {
  FakeInvitations(this.list);

  final LiveList<PendingAssignmentModel> list;
  final accepted = <String>[];
  final rejected = <String>[];
  Object? error;

  /// Holds back the server's answer when set.
  Completer<void>? answer;

  /// Whether the row goes before the server has answered.
  bool removesAtOnce = true;

  Future<void> _answer(String id) async {
    void remove() => list.set([
      for (final i in list.items!)
        if (i.id != id) i,
    ]);
    if (error case final error?) throw error;
    if (removesAtOnce) remove();
    await answer?.future;
    if (!removesAtOnce) remove();
  }

  @override
  Future<void> acceptAssignment(
    PendingAssignmentModel assignment,
    String userId,
    String? displayName,
    String? email, {
    String? pfp,
    String? fallbackDisplayName,
  }) {
    accepted.add(assignment.id);
    return _answer(assignment.id);
  }

  @override
  Future<void> rejectAssignment(String assignmentId) {
    rejected.add(assignmentId);
    return _answer(assignmentId);
  }
}

/// The inbox in a router of its own, over fake data.
class InboxHarness {
  InboxHarness({
    List<PendingAssignmentModel>? invitations = const [],
    List<AppNotificationModel>? notifications = const [],
    this.workspaces = const [],
    this.invited = const {},
    this.now,
  }) : invitationList = LiveList(invitations),
       notificationList = LiveList(notifications);

  final LiveList<PendingAssignmentModel> invitationList;
  final LiveList<AppNotificationModel> notificationList;
  late final invitationRepo = FakeInvitations(invitationList);
  late final notificationRepo = FakeNotifications(notificationList);

  /// The user's own.
  final List<WorkspaceModel> workspaces;

  /// Workspace id -> a workspace, null when it is gone, or an error.
  final Map<String, Object?> invited;
  final DateTime? now;

  late ProviderContainer container;
  late GoRouter router;

  String get location => router.state.uri.toString();
  String? get selectedWorkspace => container.read(selectedWorkspaceIdProvider);

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = kEnglish,
    Brightness brightness = Brightness.light,
    double textScale = 1,
    Size size = TestSizes.phone,
    bool reducedMotion = false,
  }) async {
    tester.useScreen(size);
    SharedPreferences.setMockInitialValues({'selected_workspace_id_u1': 'w1'});
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authStateProvider.overrideWith((_) => Stream.value(FakeUser('u1'))),
        currentUserDataProvider.overrideWith((_) => Stream.value(null)),
        clockProvider.overrideWithValue(() => now ?? kNow),
        appLocalizationsProvider.overrideWithValue(
          lookupAppLocalizations(locale),
        ),
        pendingAssignmentsProvider.overrideWith((_) => invitationList.watch()),
        appNotificationsProvider.overrideWith((_) => notificationList.watch()),
        invitationRepositoryProvider.overrideWithValue(invitationRepo),
        notificationRepositoryProvider.overrideWithValue(notificationRepo),
        workspacesProvider.overrideWith((_) => Stream.value(workspaces)),
        shellAccountProvider.overrideWithValue((
          name: 'Sara Ali',
          imageUrl: null,
        )),
        canAddTasksProvider.overrideWithValue(false),
        for (final id in invited.keys)
          workspaceByIdProvider(id).overrideWith(
            (_) async => switch (invited[id]) {
              null => null,
              final WorkspaceModel workspace => workspace,
              final error => throw error,
            },
          ),
      ],
    );
    addTearDown(container.dispose);
    // As the router does in the app.
    container.listen(authStateProvider, (_, _) {});
    router = GoRouter(
      initialLocation: '/inbox',
      routes: [
        GoRoute(
          path: '/inbox',
          builder: (_, _) => const Scaffold(body: InboxScreen()),
        ),
        GoRoute(
          path: '/today',
          builder: (_, _) => const Scaffold(body: Text('today')),
        ),
        GoRoute(
          path: '/tasks/:id',
          builder: (_, state) =>
              Scaffold(body: Text('task ${state.pathParameters['id']}')),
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

  /// Not pumpAndSettle: skeletons and busy buttons never come to rest.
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

/// Two invitations and eight notifications in two workspaces.
InboxHarness sampleInbox({bool arabic = false}) {
  String t(String en, String ar) => arabic ? ar : en;
  DateTime daysAgo(int days) => DateTime(2026, 12, 22 - days, 9, 30);
  return InboxHarness(
    workspaces: [
      workspace('w1', t('Studio', 'الاستوديو')),
      workspace('w2', t('Field team', 'فريق الميدان')),
    ],
    invited: {
      'w3': workspace(
        'w3',
        t('North Gallery', 'معرض الشمال'),
        color: '#B4532A',
        roles: {'r1': t('Designer', 'مصمّم')},
      ),
      'w4': null,
    },
    invitations: [
      invitation('w4', inviter: t('Lina Haddad', 'لينا حداد')),
      invitation(
        'w3',
        inviter: t('Omar Nabil', 'عمر نبيل'),
        ago: const Duration(minutes: 12),
      ),
    ],
    notifications: [
      notification(
        'n1',
        at: kNow.subtract(const Duration(minutes: 5)),
        type: NotificationType.taskRejected,
        task: t('Update the supplier list', 'تحديث قائمة الموردين'),
        reason: t(
          'two phone numbers are missing and the prices are from last year',
          'ينقص رقما هاتف والأسعار من العام الماضي',
        ),
      ),
      notification('n2', task: t('Order the cables', 'طلب الكابلات')),
      notification(
        'n3',
        at: kNow.subtract(const Duration(hours: 4)),
        read: true,
        type: NotificationType.taskApproved,
        task: t('Book the venue', 'حجز القاعة'),
        workspaceId: 'w2',
      ),
      notification(
        'n4',
        at: daysAgo(1),
        type: NotificationType.taskSubmitted,
        task: t('Floor plan, second draft', 'مخطط الطابق، المسودة الثانية'),
        workspaceId: 'w2',
      ),
      notification('n5', at: daysAgo(2), read: true),
      notification(
        'n6',
        at: daysAgo(3),
        read: true,
        title: t('The office is closed on Thursday', 'المكتب مغلق يوم الخميس'),
        relatedId: null,
      ),
      notification(
        'n7',
        at: daysAgo(11),
        read: true,
        type: NotificationType.taskApproved,
        task: t('Renew the permit', 'تجديد التصريح'),
      ),
      notification('n8', at: DateTime(2025, 11, 3), read: true),
    ],
  );
}
