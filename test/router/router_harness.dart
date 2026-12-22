import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/notification_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/network_status_service.dart';
import 'package:teamtasks/domain/models/permissions_model.dart';
import 'package:teamtasks/domain/models/user_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/ui/core/design_system/theme/app_theme.dart';
import 'package:teamtasks/ui/features/auth/view_models/verify_email_view_model.dart';

import '../helpers/pump_app.dart';

class TestUser extends Fake implements User {
  TestUser({this.uid = 'u1', this.emailVerified = true});

  @override
  final String uid;
  @override
  bool emailVerified;
  @override
  String? get email => 'sara@example.com';
  @override
  String? get displayName => 'Sara Ali';
}

class TestAuth extends Fake implements FirebaseAuth {
  TestAuth(this.currentUser);

  // Lives as long as the test.
  // ignore: close_sinks
  final changes = StreamController<User?>.broadcast();
  @override
  User? currentUser;

  @override
  Stream<User?> authStateChanges() async* {
    yield currentUser;
    yield* changes.stream;
  }
}

/// The verify screen's state without its polling, which needs Firestore.
class IdleVerifyEmail extends VerifyEmailViewModel {
  @override
  VerifyEmailUiState build() =>
      const VerifyEmailUiState(email: 'sara@example.com');
}

final kWorkspace = WorkspaceModel(
  id: 'w1',
  name: 'Studio',
  color: '#336699',
  createdAt: DateTime(2026),
);

/// The real router and shell over fake data, driven like the real sources:
/// an empty list while signed out, then loading until [workspaces] says more.
class RouterHarness {
  RouterHarness({User? user}) : auth = TestAuth(user);

  final TestAuth auth;
  final workspaces = StreamController<List<WorkspaceModel>>.broadcast();
  int workspaceLoads = 0;
  late ProviderContainer container;

  GoRouter get router => container.read(routerProvider);

  /// The location on top, including pushed pages.
  String get location => router.state.uri.toString();

  /// Every location the router has rested at.
  final visited = <String>[];

  void signIn(User user) {
    auth.currentUser = user;
    auth.changes.add(user);
  }

  Future<void> pump(
    WidgetTester tester, {
    String at = '/',
    Locale locale = kEnglish,
    Size size = TestSizes.phone,
    bool reducedMotion = false,
    double textScale = 1,
    bool canAddTasks = true,
    int unread = 0,
    List<Override> overrides = const [],
  }) async {
    tester.useScreen(size);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        fbAuthProvider.overrideWithValue(auth),
        authStateProvider.overrideWith((_) => auth.authStateChanges()),
        currentUserDataProvider.overrideWith(
          (ref) => Stream.value(switch (ref.watch(authStateProvider).value) {
            null => null,
            final user => UserModel(
              uid: user.uid,
              email: user.email!,
              displayName: user.displayName!,
            ),
          }),
        ),
        workspaceIdsProvider.overrideWith((ref) {
          final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
          if (uid == null) return Stream.value(const []);
          return workspaces.stream.map((all) => [for (final w in all) w.id]);
        }),
        workspacesProvider.overrideWith((ref) {
          final uid = ref.watch(authStateProvider.select((a) => a.value?.uid));
          workspaceLoads++;
          return uid == null ? Stream.value(const []) : workspaces.stream;
        }),
        selectedWorkspaceProvider.overrideWith(
          (ref) => ref.watch(workspacesProvider).value?.firstOrNull,
        ),
        currentUserPermissionsProvider.overrideWithValue(
          AsyncData(Permissions.fromMap({'tasks_add': canAddTasks})),
        ),
        unreadNotificationsCountProvider.overrideWithValue(unread),
        connectivityProbeProvider.overrideWithValue(() async => true),
        verifyEmailViewModelProvider.overrideWith(IdleVerifyEmail.new),
        ...overrides,
      ],
    );
    addTearDown(container.dispose);
    container.listen(routerProvider, (_, _) {});
    router.routerDelegate.addListener(() {
      final matches = router.routerDelegate.currentConfiguration;
      if (matches.isNotEmpty) visited.add(location); // Empty for an error page.
    });
    if (at != '/') router.go(at);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: kAppLocalizationDelegates,
          theme: AppTheme.light(locale),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: reducedMotion,
              textScaler: TextScaler.linear(textScale),
            ),
            child: child!,
          ),
        ),
      ),
    );
    await settle(tester);
  }

  /// Not pumpAndSettle: a skeleton never comes to rest.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> loadWorkspaces(
    WidgetTester tester, [
    List<WorkspaceModel>? list,
  ]) async {
    workspaces.add(list ?? [kWorkspace]);
    await settle(tester);
  }
}
