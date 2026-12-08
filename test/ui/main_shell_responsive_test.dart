import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/bottom_navbar.dart';
import 'package:teamtasks/components/workspace_swapper.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/screens/home/main_page.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/features/home/view_models/home_shell_view_model.dart';

Widget _buildShellApp({
  required Size size,
  required HomeShellState shellState,
  List<WorkspaceModel> workspaces = const [],
}) {
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainPage(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, _) => const Center(child: Text('Tab 0')),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/assigned',
                builder: (_, _) => const Center(child: Text('Tab 1')),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (_, _) => const Center(child: Text('Tab 2')),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/workspace-settings',
                builder: (_, _) => const Center(child: Text('Tab 3')),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/add-workspace',
        builder: (_, _) => const Scaffold(body: Text('Add Workspace')),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      homeShellProvider.overrideWithValue(shellState),
      workspacesProvider.overrideWith((_) => Stream.value(workspaces)),
      selectedWorkspaceProvider.overrideWithValue(
        workspaces.isNotEmpty ? workspaces.first : null,
      ),
    ],
    child: MediaQuery(
      data: MediaQueryData(size: size),
      child: MaterialApp.router(
        theme: AppTheme.light,
        routerConfig: router,
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        ),
      ),
    ),
  );
}

void main() {
  group('Adaptive MainPage navigation shell', () {
    testWidgets('shows BottomNavbar on 375px compact screen and switches tabs', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(375, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        _buildShellApp(
          size: const Size(375, 800),
          shellState: const HomeShellState(
            hasWorkspaces: true,
            canEditWorkspace: true,
            canAddTasks: true,
            unreadCount: 3,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(BottomNavbar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.text('3'), findsOneWidget); // unread badge count
      expect(find.text('Tab 0'), findsOneWidget);

      await tester.tap(find.text('المُسندة'));
      await tester.pumpAndSettle();
      expect(find.text('Tab 1'), findsOneWidget);
    });

    testWidgets('shows NavigationRail on 900px wide screen and hides 4th tab without permission', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(900, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        _buildShellApp(
          size: const Size(900, 800),
          shellState: const HomeShellState(
            hasWorkspaces: true,
            canEditWorkspace: false,
            canAddTasks: false,
            unreadCount: 0,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(BottomNavbar), findsNothing);
      expect(find.text('المساحة'), findsNothing);
      expect(find.byType(WorkspaceSwapper), findsOneWidget);
    });
  });
}
