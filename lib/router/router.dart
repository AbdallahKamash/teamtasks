import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/components/fade_through_indexed_stack.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/models/pending_assignment_model.dart';
import 'package:teamtasks/models/task_model.dart';
import 'package:teamtasks/models/workspace_model.dart';
import 'package:teamtasks/router/app_pages.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/auth_transition.dart';
import 'package:teamtasks/router/route_loaders.dart';
import 'package:teamtasks/screens/auth/auth_screen.dart';
import 'package:teamtasks/screens/auth/forgot_password_screen.dart';
import 'package:teamtasks/screens/auth/launch_screen.dart';
import 'package:teamtasks/screens/auth/verify_email_screen.dart';
import 'package:teamtasks/screens/home/assigned_tasks_screen.dart';
import 'package:teamtasks/screens/home/main_page.dart';
import 'package:teamtasks/screens/home/my_tasks_screen.dart';
import 'package:teamtasks/screens/home/notification_detail_screen.dart';
import 'package:teamtasks/screens/home/notifications_screen.dart';
import 'package:teamtasks/screens/home/task_history_screen.dart';
import 'package:teamtasks/screens/home/workspace_settings.dart';
import 'package:teamtasks/screens/settings/edit_profile_screen.dart';
import 'package:teamtasks/screens/settings/settings_screen.dart';
import 'package:teamtasks/screens/tasks/add_task_screen.dart';
import 'package:teamtasks/screens/tasks/task_detail_screen.dart';
import 'package:teamtasks/screens/workspace/add_workspace_screen.dart';
import 'package:teamtasks/screens/workspace/edit_workspace_scheme_screen.dart';
import 'package:teamtasks/screens/workspace/edit_workspace_screen.dart';
import 'package:teamtasks/screens/workspace/workspace_users_screen.dart';

/// Locations a signed-out user may visit.
const kPublicPaths = <String>{
  AppRoutes.launch,
  AppRoutes.auth,
  AppRoutes.forgotPassword,
};

/// The single source of truth for auth-based routing.
///
/// RULE: UI code never calls `go('/')` / `go('/home')` for auth. Only this
/// table and [AuthTransition] decide where an auth change lands.
String? authRedirect({
  required String location,
  required bool signedIn,
  required bool verified,
  required bool signingOut,
  required bool holdingLogin,
}) {
  final bool isPublic = kPublicPaths.contains(location);
  if (signingOut) return location == AppRoutes.launch ? null : AppRoutes.launch;
  if (!signedIn) return isPublic ? null : AppRoutes.launch;
  if (holdingLogin && isPublic) return null; // credential call in flight
  if (!verified) return location == AppRoutes.verify ? null : AppRoutes.verify;
  if (isPublic || location == AppRoutes.verify) return AppRoutes.home;
  return null;
}

final routerProvider = Provider.autoDispose<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'rootNav');
  final refresh = GoRouterRefreshStream(
    ref.watch(fbAuthProvider).authStateChanges(),
  );
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.launch,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: refresh,
    errorPageBuilder: (context, state) => pushPage(
      context,
      state,
      RouteMissingScreen(message: context.l10n.routeMissingDefault),
    ),
    // Synchronous on purpose: refresh()/go() then update the location in the
    // same call, which AuthTransition relies on.
    redirect: (context, state) {
      final user = ref.read(fbAuthProvider).currentUser;
      final flow = ref.read(authTransitionProvider);
      return authRedirect(
        location: state.matchedLocation,
        signedIn: user != null,
        verified: user?.emailVerified ?? false,
        signingOut: flow.isSigningOut,
        holdingLogin: flow.holdsAuthRedirect,
      );
    },
    routes: [
      GoRoute(
        path: AppRoutes.launch,
        pageBuilder: (context, state) => rootPage(
          context,
          state,
          const LaunchScreen(),
          entrance: RootEntrance.backward,
        ),
      ),
      GoRoute(
        path: AppRoutes.auth,
        pageBuilder: (context, state) =>
            pushPage(context, state, const AuthScreen()),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        pageBuilder: (context, state) =>
            pushPage(context, state, const ForgotPasswordScreen()),
      ),
      GoRoute(
        path: AppRoutes.verify,
        pageBuilder: (context, state) => rootPage(
          context,
          state,
          const VerifyEmailScreen(),
          entrance: RootEntrance.forward,
        ),
      ),

      // Main authenticated shell with state-preserving animated branches.
      StatefulShellRoute(
        navigatorContainerBuilder: (context, navigationShell, children) {
          return FadeThroughIndexedStack(
            index: navigationShell.currentIndex,
            children: children,
          );
        },
        pageBuilder: (context, state, navigationShell) => rootPage(
          context,
          state,
          MainPage(navigationShell: navigationShell),
          entrance: RootEntrance.forward,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: MyTasksScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.assigned,
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: AssignedTasksScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.history,
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: TaskHistoryScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.workspaceSettings,
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: WorkspaceSettings()),
              ),
            ],
          ),
        ],
      ),

      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.settings,
        pageBuilder: (context, state) =>
            pushPage(context, state, const SettingsScreen()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.editProfile,
        pageBuilder: (context, state) =>
            pushPage(context, state, const EditProfileScreen()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.addWorkspace,
        pageBuilder: (context, state) =>
            pushPage(context, state, const AddWorkspaceScreen()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.notifications,
        pageBuilder: (context, state) =>
            pushPage(context, state, const NotificationsScreen()),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.addTask,
        pageBuilder: (context, state) {
          final task = state.extra is TaskModel
              ? state.extra as TaskModel
              : null;
          return pushPage(context, state, AddTaskScreen(task: task));
        },
      ),

      // Parameterized ID-based routes (deep-link & refresh safe).
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/tasks/:taskId',
        pageBuilder: (context, state) {
          final taskId = state.pathParameters['taskId'] ?? '';
          final extra = state.extra is TaskModel
              ? state.extra as TaskModel
              : null;
          return pushPage(
            context,
            state,
            TaskRouteLoader(
              taskId: taskId,
              initialTask: extra,
              builder: (task) => TaskDetailScreen(task: task),
            ),
          );
        },
        routes: [
          GoRoute(
            parentNavigatorKey: rootNavigatorKey,
            path: 'edit',
            pageBuilder: (context, state) {
              final taskId = state.pathParameters['taskId'] ?? '';
              final extra = state.extra is TaskModel
                  ? state.extra as TaskModel
                  : null;
              return pushPage(
                context,
                state,
                TaskRouteLoader(
                  taskId: taskId,
                  initialTask: extra,
                  builder: (task) => AddTaskScreen(task: task),
                ),
              );
            },
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/workspace/:workspaceId/edit',
        pageBuilder: (context, state) {
          final workspaceId = state.pathParameters['workspaceId'] ?? '';
          final extra = state.extra is WorkspaceModel
              ? state.extra as WorkspaceModel
              : null;
          return pushPage(
            context,
            state,
            WorkspaceRouteLoader(
              workspaceId: workspaceId,
              initialWorkspace: extra,
              builder: (w) => EditWorkspaceScreen(workspace: w),
            ),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/workspace/:workspaceId/scheme',
        pageBuilder: (context, state) {
          final workspaceId = state.pathParameters['workspaceId'] ?? '';
          final extra = state.extra is WorkspaceModel
              ? state.extra as WorkspaceModel
              : null;
          return pushPage(
            context,
            state,
            WorkspaceRouteLoader(
              workspaceId: workspaceId,
              initialWorkspace: extra,
              builder: (w) => EditWorkspaceSchemeScreen(workspace: w),
            ),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/workspace/:workspaceId/members',
        pageBuilder: (context, state) {
          final workspaceId = state.pathParameters['workspaceId'] ?? '';
          if (workspaceId.isEmpty) {
            return pushPage(
              context,
              state,
              RouteMissingScreen(message: context.l10n.routeMissingWorkspaceId),
            );
          }
          return pushPage(
            context,
            state,
            WorkspaceUsersScreen(workspaceId: workspaceId),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/invitations/:assignmentId',
        pageBuilder: (context, state) {
          final assignmentId = state.pathParameters['assignmentId'] ?? '';
          final extra = state.extra is PendingAssignmentModel
              ? state.extra as PendingAssignmentModel
              : null;
          return pushPage(
            context,
            state,
            InvitationRouteLoader(
              assignmentId: assignmentId,
              initialAssignment: extra,
              builder: (a) => NotificationDetailScreen(assignment: a),
            ),
          );
        },
      ),

      // Safe legacy compatibility routes (until all callers use AppRoutes helpers).
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/edit-workspace',
        pageBuilder: (context, state) {
          final workspace = state.extra is WorkspaceModel
              ? state.extra as WorkspaceModel
              : null;
          return pushPage(
            context,
            state,
            workspace != null
                ? EditWorkspaceScreen(workspace: workspace)
                : RouteMissingScreen(
                    message: context.l10n.routeErrorWorkspaceSettings,
                  ),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/edit-workspace-scheme',
        pageBuilder: (context, state) {
          final workspace = state.extra is WorkspaceModel
              ? state.extra as WorkspaceModel
              : null;
          return pushPage(
            context,
            state,
            workspace != null
                ? EditWorkspaceSchemeScreen(workspace: workspace)
                : RouteMissingScreen(
                    message: context.l10n.routeErrorWorkspaceScheme,
                  ),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/workspace-users',
        pageBuilder: (context, state) {
          final workspaceId = state.extra is String
              ? state.extra as String
              : null;
          return pushPage(
            context,
            state,
            workspaceId != null && workspaceId.isNotEmpty
                ? WorkspaceUsersScreen(workspaceId: workspaceId)
                : RouteMissingScreen(
                    message: context.l10n.routeErrorWorkspaceUsers,
                  ),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/notification-detail',
        pageBuilder: (context, state) {
          final assignment = state.extra is PendingAssignmentModel
              ? state.extra as PendingAssignmentModel
              : null;
          return pushPage(
            context,
            state,
            assignment != null
                ? NotificationDetailScreen(assignment: assignment)
                : RouteMissingScreen(
                    message: context.l10n.invitationInvalidError,
                  ),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/task-detail',
        pageBuilder: (context, state) {
          final task = state.extra is TaskModel
              ? state.extra as TaskModel
              : null;
          return pushPage(
            context,
            state,
            task != null
                ? TaskDetailScreen(task: task)
                : RouteMissingScreen(message: context.l10n.routeMissingTask),
          );
        },
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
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
