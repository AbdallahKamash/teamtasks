import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/router/app_redirect.dart';
import 'package:teamtasks/router/app_routes.dart';

String? _redirect(
  String location, {
  bool signedIn = true,
  bool verified = true,
  bool signingOut = false,
  bool holdingLogin = false,
  WorkspaceAccess workspaces = WorkspaceAccess.ready,
}) => authRedirect(
  uri: Uri.parse(location),
  signedIn: signedIn,
  verified: verified,
  signingOut: signingOut,
  holdingLogin: holdingLogin,
  workspaces: workspaces,
);

const _public = ['/welcome', '/sign-in', '/sign-up', '/forgot-password'];
const _inside = [
  '/today',
  '/tasks',
  '/tasks?tab=done',
  '/inbox',
  '/workspace',
  '/tasks/new',
  '/tasks/t1',
  '/tasks/t1/edit',
  '/workspaces/new',
  '/workspaces/w1/edit',
  '/workspaces/w1/members',
  '/workspaces/w1/roles',
  '/settings',
  '/settings/profile',
  '/settings/password',
  '/settings/delete-account',
];
const _withoutWorkspace = [
  '/workspaces/new',
  '/settings',
  '/settings/profile',
  '/settings/password',
  '/settings/delete-account',
];

String _enc(String location) => Uri.encodeQueryComponent(location);

void main() {
  group('signed out', () {
    String? go(String location) =>
        _redirect(location, signedIn: false, verified: false);

    test('stays on the public screens', () {
      for (final path in _public) {
        expect(go(path), isNull, reason: path);
        expect(go('$path?from=%2Ftasks%2Ft1'), isNull, reason: path);
      }
    });

    test('leaves the launch route for the welcome screen', () {
      expect(go('/'), '/welcome');
      expect(go('/?from=%2Finbox'), '/welcome?from=%2Finbox');
    });

    test('keeps where the user wanted to go', () {
      for (final location in _inside) {
        final target = go(location)!;
        expect(target, '/welcome?from=${_enc(location)}');
        expect(Uri.parse(target).queryParameters['from'], location);
      }
      expect(
        go('https://example.com/tasks/t1?a=b'),
        '/welcome?from=${_enc('/tasks/t1?a=b')}',
      );
    });

    test('keeps nothing worth returning to for /verify and /start', () {
      expect(go('/verify'), '/welcome');
      expect(go('/start'), '/welcome');
      expect(go('/verify?from=%2Ftasks%2Ft1'), '/welcome?from=%2Ftasks%2Ft1');
    });
  });

  group('unverified', () {
    String? go(String location, {bool holding = false}) =>
        _redirect(location, verified: false, holdingLogin: holding);

    test('goes to /verify and keeps where the user wanted to go', () {
      for (final path in ['/', ..._public]) {
        expect(go(path), '/verify');
        expect(go('$path?from=%2Finbox'), '/verify?from=%2Finbox');
      }
      for (final location in _inside) {
        expect(go(location), '/verify?from=${_enc(location)}');
      }
      expect(go('/verify'), isNull);
      expect(go('/verify?from=%2Finbox'), isNull);
    });

    test('is held on the public screens while credentials are in flight', () {
      for (final path in ['/', ..._public]) {
        expect(go(path, holding: true), isNull);
      }
      expect(go('/today', holding: true), '/verify?from=%2Ftoday');
    });
  });

  group('verified', () {
    test('leaves the public screens and /verify', () {
      for (final path in ['/', '/verify', ..._public]) {
        for (final access in WorkspaceAccess.values) {
          expect(_redirect(path, workspaces: access), '/today');
          expect(
            _redirect(
              '$path?from=${_enc('/tasks?tab=done')}',
              workspaces: access,
            ),
            '/tasks?tab=done',
          );
        }
      }
      expect(_redirect('/sign-in', holdingLogin: true), isNull);
    });

    test('ignores an unsafe origin', () {
      for (final from in [
        '',
        'tasks/t1',
        'https://evil.example/tasks',
        '//evil.example/tasks',
        r'/\evil.example',
        'javascript:alert(1)',
        '/',
        '/verify',
        '/start',
        '/auth',
        ..._public,
        '/welcome?from=%2Ftoday',
      ]) {
        expect(
          _redirect('/welcome?from=${_enc(from)}'),
          '/today',
          reason: from,
        );
      }
    });

    test('stays anywhere inside the app', () {
      for (final location in _inside) {
        expect(_redirect(location), isNull, reason: location);
      }
    });

    test('goes to /start only for a list that loaded empty', () {
      for (final location in _inside) {
        final stays = _withoutWorkspace.contains(location);
        expect(
          _redirect(location, workspaces: WorkspaceAccess.none),
          stays ? isNull : '/start',
          reason: location,
        );
        for (final access in [
          WorkspaceAccess.loading,
          WorkspaceAccess.failed,
        ]) {
          expect(_redirect(location, workspaces: access), isNull);
        }
      }
    });

    test('leaves /start once there is a workspace', () {
      expect(_redirect('/start'), '/today');
      for (final access in [
        WorkspaceAccess.none,
        WorkspaceAccess.loading,
        WorkspaceAccess.failed,
      ]) {
        expect(_redirect('/start', workspaces: access), isNull);
      }
    });
  });

  test('signing out pins everything to the launch route', () {
    for (final location in ['/today', '/home', '/verify', ..._public]) {
      for (final signedIn in [true, false]) {
        expect(_redirect(location, signedIn: signedIn, signingOut: true), '/');
      }
    }
    expect(_redirect('/', signingOut: true), isNull);
  });

  test('old paths move, also for a signed-out user', () {
    const moved = {
      '/home': '/today',
      '/assigned': '/tasks?tab=assigned',
      '/history': '/tasks?tab=done',
      '/notifications': '/inbox',
      '/invitations/i1': '/inbox',
      '/workspace-settings': '/workspace',
      '/auth': '/sign-in',
      '/add-task': '/tasks/new',
      '/add-workspace': '/workspaces/new',
      '/edit-profile': '/settings/profile',
      '/workspace/w1/edit': '/workspaces/w1/edit',
      '/workspace/w1/members': '/workspaces/w1/members',
      '/workspace/w1/scheme': '/workspaces/w1/roles',
    };
    expect(moved.length, kLegacyPaths.length);
    moved.forEach((from, to) {
      expect(_redirect(from), to);
      expect(_redirect(from, signedIn: false), to);
    });
    expect(
      _redirect('/auth?from=%2Finbox', signedIn: false),
      '/sign-in?from=%2Finbox',
    );
    expect(legacyRedirect(Uri.parse(AppRoutes.workspace)), isNull);
  });
}
