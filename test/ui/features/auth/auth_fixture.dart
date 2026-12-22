import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/repositories/auth_repository.dart';
import 'package:teamtasks/data/repositories/invitation_repository.dart';
import 'package:teamtasks/domain/models/pending_assignment_model.dart';
import 'package:teamtasks/domain/models/user_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/auth_transition.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/theme/app_theme.dart';
import 'package:teamtasks/ui/features/auth/views/first_run_screen.dart';
import 'package:teamtasks/ui/features/auth/views/forgot_password_screen.dart';
import 'package:teamtasks/ui/features/auth/views/sign_in_screen.dart';
import 'package:teamtasks/ui/features/auth/views/sign_up_screen.dart';
import 'package:teamtasks/ui/features/auth/views/verify_email_screen.dart';
import 'package:teamtasks/ui/features/auth/views/welcome_screen.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

/// Runs the credentials like the real one, and records what was asked.
class FakeTransition extends Fake implements AuthTransition {
  int signedIn = 0;
  int entered = 0;
  int signedOut = 0;

  /// Holds back the end of the way into the app, when set.
  Completer<void>? arriving;

  /// Where the router goes when the credentials fail after the account was
  /// created.
  void Function()? onFailure;

  @override
  Future<bool> signIn(Future<void> Function() credentials) async {
    try {
      await credentials();
    } catch (_) {
      onFailure?.call();
      rethrow;
    }
    signedIn++;
    await arriving?.future;
    return true;
  }

  @override
  Future<bool> enterApp() async {
    entered++;
    return true;
  }

  @override
  Future<bool> signOut() async {
    signedOut++;
    return true;
  }
}

class FakeAuthRepository extends Fake implements AuthRepository {
  @override
  FakeUser? currentUser;

  /// Arguments of the credential calls, in order.
  final calls = <String>[];
  final resets = <String>[];
  int verificationsSent = 0;

  /// Thrown by the next calls, when set.
  Exception? error;

  /// Holds the next calls until completed, when set.
  Completer<void>? hold;

  /// Likewise for the checks of the email.
  Completer<void>? holdCheck;

  Future<void> _answer() async {
    await hold?.future;
    if (error case final error?) throw error;
  }

  @override
  Future<void> signIn({required String email, required String password}) {
    calls.add('signIn $email $password');
    return _answer();
  }

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
    String? pfp,
    DateTime? dob,
  }) {
    calls.add('signUp $displayName $email $password');
    return _answer();
  }

  @override
  Future<void> sendPasswordResetEmail(String email) {
    resets.add(email);
    return _answer();
  }

  @override
  Future<void> sendEmailVerification() {
    verificationsSent++;
    return _answer();
  }

  @override
  Future<bool> refreshVerification() async {
    await holdCheck?.future;
    return currentUser?.verifiedOnServer ?? false;
  }

  @override
  Future<void> syncEmailLookup(User user, {String? displayName}) async {}

  @override
  Future<void> setLanguageCode(String languageCode) async {}
}

class FakeInvitationRepository extends Fake implements InvitationRepository {
  final accepted = <String>[];
  final rejected = <String>[];

  /// Answers wait for these, by invitation id.
  final holds = <String, Completer<void>>{};

  @override
  Future<void> acceptAssignment(
    PendingAssignmentModel assignment,
    String userId,
    String? displayName,
    String? email, {
    String? pfp,
    String? fallbackDisplayName,
  }) async {
    accepted.add(assignment.id);
    await holds[assignment.id]?.future;
  }

  @override
  Future<void> rejectAssignment(String assignmentId) async {
    rejected.add(assignmentId);
    await holds[assignmentId]?.future;
  }
}

PendingAssignmentModel invitation(String id, String workspaceId, String by) =>
    PendingAssignmentModel(
      id: id,
      workspaceId: workspaceId,
      inviterName: by,
      inviterId: 'boss',
      roleId: 'r1',
      email: 'sara@example.com',
      createdAt: DateTime(2026),
    );

final kInvitations = [
  invitation('i1', 'w1', 'Omar Hassan'),
  invitation('i2', 'w2', 'Lina Farouk'),
];

final kWorkspaces = {
  'w1': WorkspaceModel(
    id: 'w1',
    name: 'Nile Studio',
    color: '#2F5D50',
    roles: const {'r1': 'Designer'},
    createdAt: DateTime(2026),
  ),
  'w2': WorkspaceModel(
    id: 'w2',
    name: 'Harbour Logistics',
    color: '#E0B040',
    roles: const {'r1': 'Coordinator'},
    createdAt: DateTime(2026),
  ),
};

/// The auth screens on a small router of their own, in the app's language.
class AuthHarness {
  final repository = FakeAuthRepository();
  final invitationRepository = FakeInvitationRepository();
  final transition = FakeTransition();

  /// What the invitation query says; replaced to say something else after a
  /// retry.
  Stream<List<PendingAssignmentModel>> Function() invitations = () =>
      Stream.value(const []);

  late GoRouter router;
  late ProviderContainer container;

  String get location => router.state.uri.toString();
  AppLocalizations get l10n => container.read(appLocalizationsProvider);

  Future<void> pump(
    WidgetTester tester,
    String at, {
    Locale locale = kEnglish,
    Brightness brightness = Brightness.light,
    double textScale = 1,
    Size size = TestSizes.phone,
    double keyboard = 0,
    bool reducedMotion = false,
    Map<String, WorkspaceModel?>? workspaces,
    Map<String, Object> prefs = const {},
    List<Override> overrides = const [],
  }) async {
    tester.useScreen(size);
    if (keyboard > 0) {
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
    }
    SharedPreferences.setMockInitialValues({
      SharedPrefKeys.localeMode: locale.languageCode,
      ...prefs,
    });
    final preferences = await SharedPreferences.getInstance();
    final user = repository.currentUser;
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        authRepositoryProvider.overrideWithValue(repository),
        invitationRepositoryProvider.overrideWithValue(invitationRepository),
        authTransitionProvider.overrideWithValue(transition),
        authStateProvider.overrideWith((_) => Stream.value(user)),
        currentUserDataProvider.overrideWith(
          (_) => Stream.value(
            user == null
                ? null
                : UserModel(
                    uid: user.uid,
                    email: user.email!,
                    displayName: user.displayName ?? '',
                  ),
          ),
        ),
        workspaceIdsProvider.overrideWith((_) => Stream.value(const [])),
        workspacesProvider.overrideWith((_) => Stream.value(const [])),
        pendingAssignmentsProvider.overrideWith((_) => invitations()),
        workspaceByIdProvider.overrideWith(
          (_, id) async => (workspaces ?? kWorkspaces)[id],
        ),
        ...overrides,
      ],
    );
    addTearDown(container.dispose);

    GoRoute route(String path, Widget screen) =>
        GoRoute(path: path, builder: (_, _) => screen);
    router = GoRouter(
      initialLocation: at,
      routes: [
        route(AppRoutes.welcome, const WelcomeScreen()),
        route(AppRoutes.signIn, const SignInScreen()),
        route(AppRoutes.signUp, const SignUpScreen()),
        route(AppRoutes.forgotPassword, const ForgotPasswordScreen()),
        route(AppRoutes.verify, const VerifyEmailScreen()),
        route(AppRoutes.start, const FirstRunScreen()),
        route(AppRoutes.workspaceNew, const Text('new workspace')),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            final language = ref.watch(effectiveLocaleProvider);
            return MaterialApp.router(
              debugShowCheckedModeBanner: false,
              routerConfig: router,
              scaffoldMessengerKey: TTSnackbar.messengerKey,
              locale: language,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: kAppLocalizationDelegates,
              theme: brightness == Brightness.light
                  ? AppTheme.light(language)
                  : AppTheme.dark(language),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(textScale),
                  disableAnimations: reducedMotion,
                ),
                child: child!,
              ),
            );
          },
        ),
      ),
    );
    await settle(tester);
  }

  /// Not pumpAndSettle: spinners, skeletons and polling never come to rest.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Finder button(String label) => find.widgetWithText(TTButton, label);

  Future<void> tap(WidgetTester tester, String label) async {
    final target = button(label);
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await settle(tester);
  }
}

FakeUser unverifiedUser() => FakeUser(
  'u1',
  email: 'sara@example.com',
  displayName: 'Sara Ali',
  emailVerified: false,
);

FakeUser verifiedUser() =>
    FakeUser('u1', email: 'sara@example.com', displayName: 'Sara Ali');
