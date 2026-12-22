import 'package:teamtasks/router/app_routes.dart';

/// What is known about the workspaces of the signed-in user.
enum WorkspaceAccess {
  loading,
  failed,

  /// Loaded, and there are none.
  none,
  ready,
}

/// The query parameter that carries the original location through sign-in and
/// verification.
const kFromParameter = 'from';

/// Paths a signed-out user may visit.
const kPublicPaths = <String>{
  AppRoutes.launch,
  AppRoutes.welcome,
  AppRoutes.signIn,
  AppRoutes.signUp,
  AppRoutes.forgotPassword,
};

/// Whether [path] is somewhere a signed-in, verified user can be: neither
/// signed-out nor the verification screen. True on arrival after sign-in,
/// wherever that is.
bool isInsideApp(String path) =>
    !kPublicPaths.contains(path) && path != AppRoutes.verify;

/// Where [uri] lives now when it is a path of an earlier version, else null.
String? legacyRedirect(Uri uri) => switch (uri.pathSegments) {
  ['home'] => AppRoutes.today,
  ['assigned'] => AppRoutes.tasksTab(TasksTab.assigned),
  ['history'] => AppRoutes.tasksTab(TasksTab.done),
  ['notifications'] => AppRoutes.inbox,
  ['invitations', _] => AppRoutes.inbox,
  ['workspace-settings'] => AppRoutes.workspace,
  ['auth'] => AppRoutes.signIn,
  ['add-task'] => AppRoutes.taskNew,
  ['add-workspace'] => AppRoutes.workspaceNew,
  ['edit-profile'] => AppRoutes.settingsProfile,
  ['workspace', final id, 'edit'] => AppRoutes.workspaceEdit(id),
  ['workspace', final id, 'members'] => AppRoutes.workspaceMembers(id),
  ['workspace', final id, 'scheme'] => AppRoutes.workspaceRoles(id),
  _ => null,
};

/// The route patterns [legacyRedirect] handles. go_router redirects only
/// locations that match a route.
const kLegacyPaths = <String>[
  '/home',
  '/assigned',
  '/history',
  '/notifications',
  '/invitations/:id',
  '/workspace-settings',
  '/auth',
  '/add-task',
  '/add-workspace',
  '/edit-profile',
  '/workspace/:id/edit',
  '/workspace/:id/members',
  '/workspace/:id/scheme',
];

/// The single source of truth for where a session state may be. Returns the
/// location to go to instead of [uri], or null to stay.
///
/// Synchronous on purpose: `refresh()` and `go()` then update the location in
/// the same call, which `AuthTransition` relies on.
///
/// RULE: UI code never navigates because of an auth change. Only this table and
/// `AuthTransition` decide where one lands.
String? authRedirect({
  required Uri uri,
  required bool signedIn,
  required bool verified,
  required bool signingOut,
  required bool holdingLogin,
  required WorkspaceAccess workspaces,
}) {
  final path = uri.path;
  String? unlessThere(String target) => path == target ? null : target;

  // Pinned while the signed-in screens are being disposed.
  if (signingOut) return unlessThere(AppRoutes.launch);

  final moved = legacyRedirect(uri);
  if (moved != null) return _withFrom(moved, uri.queryParameters[_from]);

  final isPublic = kPublicPaths.contains(path);
  if (!signedIn) {
    if (path == AppRoutes.launch) {
      return _withFrom(AppRoutes.welcome, _safeFrom(uri));
    }
    if (isPublic) return null;
    return _withFrom(AppRoutes.welcome, _origin(uri));
  }
  if (holdingLogin && isPublic) return null; // credential call in flight
  if (!verified) {
    if (path == AppRoutes.verify) return null;
    return _withFrom(AppRoutes.verify, _origin(uri));
  }

  if (!isInsideApp(path)) return _safeFrom(uri) ?? AppRoutes.today;
  return switch (workspaces) {
    WorkspaceAccess.none when !_worksWithoutWorkspace(path) => unlessThere(
      AppRoutes.start,
    ),
    WorkspaceAccess.ready when path == AppRoutes.start => AppRoutes.today,
    _ => null,
  };
}

const _from = kFromParameter;

bool _worksWithoutWorkspace(String path) =>
    path == AppRoutes.workspaceNew ||
    path == AppRoutes.settings ||
    path.startsWith('${AppRoutes.settings}/');

/// What to come back to after the gate: the location itself, or what an
/// earlier gate was already keeping.
String? _origin(Uri uri) => isInsideApp(uri.path)
    ? safeFrom(
        Uri(path: uri.path, query: uri.hasQuery ? uri.query : null).toString(),
      )
    : _safeFrom(uri);

String? _safeFrom(Uri uri) => safeFrom(uri.queryParameters[_from]);

/// [from] if it is a location inside the app worth returning to, else null.
/// It comes from the address bar or a link, so it is not to be trusted.
String? safeFrom(String? from) {
  if (from == null || !from.startsWith('/') || from.startsWith('//')) {
    return null;
  }
  // Browsers read a backslash as a slash.
  if (from.contains(r'\')) return null;
  final uri = Uri.tryParse(from);
  if (uri == null || uri.hasScheme || uri.hasAuthority) return null;
  final target = legacyRedirect(uri);
  final path = target == null ? uri.path : Uri.parse(target).path;
  return isInsideApp(path) && path != AppRoutes.start ? from : null;
}

String _withFrom(String target, String? from) {
  final safe = safeFrom(from);
  if (safe == null) return target;
  final uri = Uri.parse(target);
  return uri
      .replace(queryParameters: {...uri.queryParameters, _from: safe})
      .toString();
}
