import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/router/app_pages.dart';
import 'package:teamtasks/router/app_redirect.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/auth_transition.dart';
import 'package:teamtasks/ui/features/auth/views/first_run_screen.dart';
import 'package:teamtasks/ui/features/auth/views/forgot_password_screen.dart';
import 'package:teamtasks/ui/features/auth/views/sign_in_screen.dart';
import 'package:teamtasks/ui/features/auth/views/sign_up_screen.dart';
import 'package:teamtasks/ui/features/auth/views/verify_email_screen.dart';
import 'package:teamtasks/ui/features/auth/views/welcome_screen.dart';
import 'package:teamtasks/ui/features/design_gallery/views/design_gallery_screen.dart';
import 'package:teamtasks/ui/features/notifications/views/inbox_screen.dart';
import 'package:teamtasks/ui/features/settings/views/change_password_screen.dart';
import 'package:teamtasks/ui/features/settings/views/delete_account_screen.dart';
import 'package:teamtasks/ui/features/settings/views/profile_screen.dart';
import 'package:teamtasks/ui/features/settings/views/settings_screen.dart';
import 'package:teamtasks/ui/features/shell/view_models/shell_view_model.dart';
import 'package:teamtasks/ui/features/shell/views/app_shell.dart';
import 'package:teamtasks/ui/features/shell/views/launch_screen.dart';
import 'package:teamtasks/ui/features/shell/views/not_found_screen.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/fade_through_stack.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/shell_destination.dart';
import 'package:teamtasks/ui/features/tasks/views/task_detail_screen.dart';
import 'package:teamtasks/ui/features/tasks/views/task_form_screen.dart';
import 'package:teamtasks/ui/features/tasks/views/tasks_screen.dart';
import 'package:teamtasks/ui/features/today/views/today_screen.dart';
import 'package:teamtasks/ui/features/workspace/views/members_screen.dart';
import 'package:teamtasks/ui/features/workspace/views/roles_screen.dart';
import 'package:teamtasks/ui/features/workspace/views/workspace_form_screen.dart';
import 'package:teamtasks/ui/features/workspace/views/workspace_home_screen.dart';

export 'package:teamtasks/router/app_redirect.dart';

final routerProvider = Provider.autoDispose<GoRouter>((ref) {
  final root = GlobalKey<NavigatorState>(debugLabel: 'rootNav');
  final auth = GoRouterRefreshStream(
    ref.watch(fbAuthProvider).authStateChanges(),
  );
  // Listened to, not watched: a new router would lose the whole stack.
  final workspaces = ValueNotifier(WorkspaceAccess.loading);
  ref.listen(
    workspaceAccessProvider,
    (_, next) => workspaces.value = next,
    fireImmediately: true,
  );

  /// The state of [uid]'s workspaces. Right after a sign-in the providers may
  /// still describe the previous session.
  WorkspaceAccess accessFor(String? uid) =>
      ref.read(authStateProvider).value?.uid == uid
      ? ref.read(workspaceAccessProvider)
      : WorkspaceAccess.loading;

  /// A page over the shell.
  GoRoute pushed(
    String path,
    Widget Function(GoRouterState state) screen, {
    List<RouteBase> routes = const [],
  }) => GoRoute(
    parentNavigatorKey: root,
    path: path,
    pageBuilder: (context, state) => pushPage(context, state, screen(state)),
    routes: routes,
  );

  /// The first page of a session state: signed out, unverified, inside.
  GoRoute boundary(String path, Widget screen, RootEntrance entrance) =>
      GoRoute(
        path: path,
        pageBuilder: (context, state) =>
            rootPage(context, state, screen, entrance: entrance),
      );

  StatefulShellBranch destination(
    ShellTab tab,
    Widget Function(GoRouterState state) screen, {
    List<RouteBase> routes = const [],
  }) => StatefulShellBranch(
    routes: [
      GoRoute(
        path: tab.path,
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          child: ShellDestination(tab: tab, child: screen(state)),
        ),
        routes: routes,
      ),
    ],
  );

  final router = GoRouter(
    navigatorKey: root,
    initialLocation: AppRoutes.launch,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: Listenable.merge([auth, workspaces]),
    errorPageBuilder: (context, state) =>
        pushPage(context, state, const NotFoundScreen()),
    redirect: (context, state) {
      final user = ref.read(fbAuthProvider).currentUser;
      final flow = ref.read(authTransitionProvider);
      return authRedirect(
        uri: state.uri,
        signedIn: user != null,
        verified: user?.emailVerified ?? false,
        signingOut: flow.isSigningOut,
        holdingLogin: flow.holdsAuthRedirect,
        workspaces: accessFor(user?.uid),
      );
    },
    routes: [
      boundary(AppRoutes.launch, const LaunchScreen(), RootEntrance.backward),
      boundary(AppRoutes.welcome, const WelcomeScreen(), RootEntrance.backward),
      pushed(AppRoutes.signIn, (_) => const SignInScreen()),
      pushed(AppRoutes.signUp, (_) => const SignUpScreen()),
      pushed(AppRoutes.forgotPassword, (_) => const ForgotPasswordScreen()),
      boundary(
        AppRoutes.verify,
        const VerifyEmailScreen(),
        RootEntrance.forward,
      ),
      boundary(AppRoutes.start, const FirstRunScreen(), RootEntrance.forward),

      StatefulShellRoute(
        navigatorContainerBuilder: (context, shell, children) =>
            FadeThroughStack(index: shell.currentIndex, children: children),
        pageBuilder: (context, state, shell) => rootPage(
          context,
          state,
          AppShell(navigationShell: shell),
          entrance: RootEntrance.forward,
        ),
        // In the order of [ShellTab].
        branches: [
          destination(ShellTab.today, (_) => const TodayScreen()),
          destination(
            ShellTab.tasks,
            (state) => TasksScreen(
              tab: TasksTab.parse(state.uri.queryParameters['tab']),
            ),
            // Below /tasks, so that a deep link has the list to go back to.
            routes: [
              pushed('new', (_) => const TaskFormScreen()),
              pushed(
                ':taskId',
                (state) =>
                    TaskDetailScreen(taskId: state.pathParameters['taskId']!),
                routes: [
                  pushed(
                    'edit',
                    (state) =>
                        TaskFormScreen(taskId: state.pathParameters['taskId']),
                  ),
                ],
              ),
            ],
          ),
          destination(ShellTab.inbox, (_) => const InboxScreen()),
          destination(ShellTab.workspace, (_) => const WorkspaceHomeScreen()),
        ],
      ),

      pushed(AppRoutes.workspaceNew, (_) => const WorkspaceFormScreen()),
      pushed(
        '/workspaces/:workspaceId/edit',
        (state) => WorkspaceFormScreen(
          workspaceId: state.pathParameters['workspaceId'],
        ),
      ),
      pushed(
        '/workspaces/:workspaceId/members',
        (state) =>
            MembersScreen(workspaceId: state.pathParameters['workspaceId']!),
      ),
      pushed(
        '/workspaces/:workspaceId/roles',
        (state) =>
            RolesScreen(workspaceId: state.pathParameters['workspaceId']!),
      ),
      pushed(
        AppRoutes.settings,
        (_) => const SettingsScreen(),
        routes: [
          pushed('profile', (_) => const ProfileScreen()),
          pushed('password', (_) => const ChangePasswordScreen()),
          pushed('delete-account', (_) => const DeleteAccountScreen()),
        ],
      ),
      if (kDebugMode)
        pushed(AppRoutes.designGallery, (_) => const DesignGalleryScreen()),

      for (final path in kLegacyPaths)
        GoRoute(path: path, redirect: (_, state) => legacyRedirect(state.uri)),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    auth.dispose();
    workspaces.dispose();
  });
  return router;
});

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
