import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/repositories/task_repository.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/tasks/view_models/deferred_approvals.dart';
import 'package:teamtasks/ui/features/tasks/view_models/task_detail_view_model.dart';

class _RecordingTaskRepository extends Fake implements TaskRepository {
  final approved = <String>[];

  @override
  Future<void> approveTask({
    required TaskModel task,
    AppLocalizations? l10n,
  }) async {
    approved.add(task.id);
  }
}

final _task = TaskModel(
  id: 't1',
  workspaceId: 'w1',
  title: 'Review copy',
  description: '',
  type: 'normal',
  assigneeId: 'u_mgr',
  workerId: 'u_dev',
  creatorId: 'u_mgr',
  status: 'submitted_for_review',
  createdAt: DateTime(2026),
);

void main() {
  late _RecordingTaskRepository repo;
  late ProviderContainer container;

  setUp(() {
    Toast.reset();
    repo = _RecordingTaskRepository();
    container = ProviderContainer(
      overrides: [
        taskRepositoryProvider.overrideWithValue(repo),
        appLocalizationsProvider.overrideWithValue(
          lookupAppLocalizations(const Locale('en')),
        ),
      ],
    );
  });
  tearDown(() => container.dispose());

  // testWidgets drives fake time, so the undo window elapses instantly.
  testWidgets('approval is written only after the undo window', (tester) async {
    final ok = await container
        .read(taskDetailViewModelProvider('t1').notifier)
        .approveTask(_task);

    expect(ok, isTrue);
    expect(repo.approved, isEmpty, reason: 'still inside the undo window');
    expect(container.read(deferredApprovalsProvider), {'t1'});

    await tester.pump(kApprovalUndoWindow + const Duration(milliseconds: 10));

    expect(repo.approved, ['t1']);
    expect(container.read(deferredApprovalsProvider), isEmpty);
  });

  testWidgets('undo within the window cancels the approval', (tester) async {
    await container
        .read(taskDetailViewModelProvider('t1').notifier)
        .approveTask(_task);

    final undone = container
        .read(deferredApprovalsProvider.notifier)
        .cancel('t1');
    await tester.pump(kApprovalUndoWindow * 2);

    expect(undone, isTrue);
    expect(repo.approved, isEmpty);
    expect(container.read(deferredApprovalsProvider), isEmpty);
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
