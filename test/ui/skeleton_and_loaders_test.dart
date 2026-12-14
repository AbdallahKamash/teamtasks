import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/task_providers.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/route_loaders.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/core/widgets/app_skeleton.dart';

void main() {
  group('AppSkeleton & RouteLoaders', () {
    testWidgets('skeletons render cleanly with animation and reduced motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: kAppLocalizationDelegates,
          theme: AppTheme.light,
          home: const Scaffold(
            body: Column(
              children: [
                WorkspaceTriggerSkeleton(),
                Expanded(child: TaskListSkeleton()),
              ],
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(TaskCardSkeleton), findsNWidgets(4));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: kAppLocalizationDelegates,
          theme: AppTheme.dark,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const Scaffold(body: NotificationListSkeleton()),
        ),
      );
      await tester.pump();
      expect(find.byType(NotificationListSkeleton), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'TaskRouteLoader shows skeleton when loading and retry button on error',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              taskByIdProvider('t1').overrideWith((_) => const Stream.empty()),
            ],
            child: MaterialApp(
              locale: const Locale('ar'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: kAppLocalizationDelegates,
              theme: AppTheme.light,
              home: TaskRouteLoader(
                taskId: 't1',
                builder: (_) => const SizedBox(),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(FormDetailSkeleton), findsOneWidget);

        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              taskByIdProvider(
                't1',
              ).overrideWith((_) => Stream.error(Exception('offline'))),
            ],
            child: MaterialApp(
              locale: const Locale('ar'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: kAppLocalizationDelegates,
              theme: AppTheme.light,
              home: TaskRouteLoader(
                taskId: 't1',
                builder: (_) => const SizedBox(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('تعذّر تحميل بيانات المهمة.'), findsOneWidget);
        expect(find.text('إعادة المحاولة'), findsOneWidget);
      },
    );
  });
}
