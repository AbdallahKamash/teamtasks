import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/domain/models/task_model.dart';
import 'package:teamtasks/domain/models/workspace_member_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_view_model.dart';

class _FakeUser extends Fake implements User {
  @override
  String get uid => 'lead';
}

final _task = TaskModel(
  id: 't1',
  workspaceId: 'w1',
  title: 'Review copy',
  description: '',
  type: 'normal',
  assigneeId: 'lead',
  workerId: 'dev',
  creatorId: 'lead',
  status: 'submitted_for_review',
  createdAt: DateTime(2026),
);

WorkspaceContext _context() => WorkspaceContext(
  uid: 'lead',
  workspace: WorkspaceModel(
    id: 'w1',
    name: 'Team',
    color: '#000000',
    createdAt: DateTime(2026),
  ),
  members: [
    for (final uid in ['lead', 'dev'])
      WorkspaceMemberModel(
        uid: uid,
        email: '$uid@test.com',
        displayName: uid,
        joinedAt: DateTime(2026),
      ),
  ],
  permissions: emptyPermissions(),
);

void main() {
  late FakeFirebaseFirestore db;
  late ProviderContainer container;

  setUp(() async {
    Toast.reset();
    db = FakeFirebaseFirestore();
    await db.collection('tasks').doc('t1').set(_task.toJson());
    container = ProviderContainer.test(
      overrides: [
        fbFirestoreProvider.overrideWithValue(db),
        authStateProvider.overrideWith((_) => Stream.value(_FakeUser())),
        workspaceContextProvider('w1').overrideWith((_) => _context()),
        appLocalizationsProvider.overrideWithValue(
          lookupAppLocalizations(const Locale('en')),
        ),
      ],
    );
  });

  Future<Object?> status() async =>
      (await db.doc('tasks/t1').get()).data()?['status'];

  test('approving writes at once', () async {
    final vm = container.read(taskDetailViewModelProvider('t1').notifier);
    expect(await vm.approveTask(_task), isTrue);
    expect(await status(), 'completed');
  });

  test('undoApprove puts the task back in review, once', () async {
    await container
        .read(taskDetailViewModelProvider('t1').notifier)
        .approveTask(_task);
    // The screen closes after approving; undo works from a new view model.
    container.invalidate(taskDetailViewModelProvider('t1'));
    await pumpEventQueue();

    final vm = container.read(taskDetailViewModelProvider('t1').notifier);
    expect(await vm.undoApprove('t1'), isTrue);
    expect(await status(), 'submitted_for_review');
    expect(await vm.undoApprove('t1'), isFalse);
  });

  test('undoApprove does not touch a task that has moved on', () async {
    final vm = container.read(taskDetailViewModelProvider('t1').notifier);
    await vm.approveTask(_task);
    await db.doc('tasks/t1').update({'status': 'assigned'});

    expect(await vm.undoApprove('t1'), isFalse);
    expect(await status(), 'assigned');
  });

  test('undoApprove without an approval does nothing', () async {
    final vm = container.read(taskDetailViewModelProvider('t1').notifier);
    expect(await vm.undoApprove('t1'), isFalse);
    expect(await status(), 'submitted_for_review');
  });

  testWidgets('a toast action button runs its callback', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: kAppLocalizationDelegates,
        theme: AppTheme.light,
        home: const AppToastHost(child: SizedBox.expand()),
      ),
    );

    Toast.success(
      'Task approved',
      actionLabel: 'Undo',
      onAction: () => tapped++,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(tapped, 1);
    expect(find.text('Task approved'), findsNothing);
  });

  testWidgets('toasts follow the app text direction', (tester) async {
    Future<TextDirection> directionFor(Locale locale) async {
      Toast.reset();
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: kAppLocalizationDelegates,
          theme: AppTheme.light,
          home: const AppToastHost(child: SizedBox.expand()),
        ),
      );
      Toast.info('Saved');
      await tester.pumpAndSettle();
      return Directionality.of(tester.element(find.text('Saved')));
    }

    expect(await directionFor(const Locale('en')), TextDirection.ltr);
    expect(await directionFor(const Locale('ar')), TextDirection.rtl);
  });
}
