// Tests override providers in nested ProviderScopes on purpose.
// ignore_for_file: riverpod_lint/scoped_providers_should_specify_dependencies

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/components/workspace_swapper.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/workspace_member_model.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/core/widgets/app_skeleton.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/workspace_picker_sheet.dart';

Widget _hostApp({
  required List<WorkspaceModel> workspaces,
  required WorkspaceModel? selected,
  SharedPreferences? prefs,
  bool isLoading = false,
  bool hasError = false,
}) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(
          appBar: AppBar(title: const WorkspaceSwapper()),
          body: const SizedBox(),
        ),
      ),
      GoRoute(
        path: '/add-workspace',
        builder: (_, _) => const Scaffold(body: Text('Add Workspace')),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      if (prefs != null) sharedPreferencesProvider.overrideWithValue(prefs),
      authStateProvider.overrideWith((_) => Stream.value(null)),
      if (isLoading)
        workspacesProvider.overrideWith((_) => const Stream.empty())
      else if (hasError)
        workspacesProvider.overrideWith((_) => Stream.error(Exception('fail')))
      else
        workspacesProvider.overrideWith((_) => Stream.value(workspaces)),
      selectedWorkspaceProvider.overrideWithValue(selected),
      if (selected != null)
        workspaceMembersProvider(
          selected.id,
        ).overrideWith((_) => Stream.value(const <WorkspaceMemberModel>[])),
    ],
    child: MaterialApp.router(
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: kAppLocalizationDelegates,
      theme: AppTheme.light,
      routerConfig: router,
    ),
  );
}

void main() {
  group('WorkspaceSwapper & WorkspacePickerSheet', () {
    final workspaces = List.generate(
      4,
      (i) => WorkspaceModel(
        id: 'w$i',
        name: 'مساحة العمل $i',
        color: '#7C3AED',
        roles: const {'r1': 'مدير'},
        createdAt: DateTime(2026),
      ),
    );

    testWidgets('shows skeleton on initial loading', (tester) async {
      await tester.pumpWidget(
        _hostApp(workspaces: const [], selected: null, isLoading: true),
      );
      await tester.pump();
      expect(find.byType(WorkspaceTriggerSkeleton), findsOneWidget);
    });

    testWidgets('shows retry pill on error', (tester) async {
      await tester.pumpWidget(
        _hostApp(workspaces: const [], selected: null, hasError: true),
      );
      await tester.pumpAndSettle();
      expect(find.text('تعذّر التحميل · إعادة'), findsOneWidget);
    });

    testWidgets(
      'opens modal bottom sheet on 375px with search bar and checks active workspace',
      (tester) async {
        tester.view.physicalSize = const Size(375, 760);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(
          _hostApp(
            workspaces: workspaces,
            selected: workspaces.first,
            prefs: prefs,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.unfold_more_rounded), findsOneWidget);
        await tester.tap(find.byType(WorkspaceSwapper));
        await tester.pumpAndSettle();

        expect(find.byType(WorkspacePickerSheet), findsOneWidget);
        expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
        expect(find.byType(TextField), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'مساحة العمل 3');
        await tester.pump();
        expect(
          find.descendant(
            of: find.byType(ListView),
            matching: find.text('مساحة العمل 3'),
          ),
          findsOneWidget,
        );
        expect(find.text('مساحة العمل 1'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'opens floating popover dialog on 900px wide screen without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(900, 760);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _hostApp(
            workspaces: workspaces.take(2).toList(),
            selected: workspaces.first,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.unfold_more_rounded), findsOneWidget);
        await tester.tap(find.byType(WorkspaceSwapper));
        await tester.pumpAndSettle();

        expect(find.byType(WorkspacePickerSheet), findsOneWidget);
        expect(find.text('إضافة مساحة عمل جديدة'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
