import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/session_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/app_icon_service.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/data/services/firestore_local_store.dart';
import 'package:teamtasks/domain/models/user_model.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/auth_transition.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/theme/app_theme.dart';
import 'package:teamtasks/ui/features/settings/view_models/account_view_model.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/settings/view_models/theme_mode_provider.dart';
import 'package:teamtasks/ui/features/settings/views/change_password_screen.dart';
import 'package:teamtasks/ui/features/settings/views/delete_account_screen.dart';
import 'package:teamtasks/ui/features/settings/views/profile_screen.dart';
import 'package:teamtasks/ui/features/settings/views/settings_screen.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';

class SettingsUser extends FakeUser {
  SettingsUser({List<String> methods = const ['password']})
    : providerData = [for (final id in methods) _Method(id)],
      super('u1', email: 'sara@studio.com', displayName: 'Sara Ali');

  @override
  final List<UserInfo> providerData;

  /// Thrown by [updatePassword], when set.
  FirebaseAuthException? passwordError;

  @override
  Future<void> updatePassword(String newPassword) {
    if (passwordError case final error?) throw error;
    return super.updatePassword(newPassword);
  }
}

class _Method extends Fake implements UserInfo {
  _Method(this.providerId);

  @override
  final String providerId;
}

class FakeTransition extends Fake implements AuthTransition {
  int signOuts = 0;
  final deletions = <String>[];
  Exception? deleteError;

  /// Keeps a deletion running until completed, when set.
  Completer<void>? deleting;

  @override
  Future<bool> signOut() async {
    signOuts++;
    return true;
  }

  @override
  Future<bool> deleteAccount({required String currentPassword}) async {
    deletions.add(currentPassword);
    await deleting?.future;
    if (deleteError case final error?) throw error;
    return true;
  }
}

class FakeLocalStore extends Fake implements FirestoreLocalStore {
  bool synced = true;

  @override
  Future<bool> flush({Duration timeout = Duration.zero}) async => synced;
}

class FakeAppIconService extends Fake implements AppIconService {
  /// The icon in use. Null as on a platform where it cannot be chosen.
  AppIconStyle? style;

  /// Whether the system refuses a change.
  bool refuses = false;

  final chosen = <AppIconStyle>[];

  @override
  Future<AppIconStyle?> current() async => style;

  @override
  Future<void> choose(AppIconStyle style) async {
    if (refuses) throw PlatformException(code: 'refused');
    chosen.add(style);
    this.style = style;
  }
}

final kSara = UserModel(
  uid: 'u1',
  email: 'sara@studio.com',
  displayName: 'Sara Ali',
  dob: DateTime(1998, 5, 12),
);

const kBlocks = [
  BlockingWorkspace(id: 'w1', name: 'Studio', isLastAdmin: true),
  BlockingWorkspace(id: 'w2', name: 'مكتب الرياض', isLastAdmin: false),
];

/// The settings screens on a small router, over fakes. Theme and language are
/// wired as in the app.
class SettingsHarness {
  SettingsHarness({SettingsUser? user}) : user = user ?? SettingsUser();

  final SettingsUser user;
  final transition = FakeTransition();
  final store = FakeLocalStore();
  final appIcon = FakeAppIconService();
  final db = FakeFirebaseFirestore();
  // Lives as long as the test.
  // ignore: close_sinks
  final profile = StreamController<UserModel?>.broadcast();
  List<BlockingWorkspace> blocks = const [];
  late ProviderContainer container;
  late GoRouter router;
  late SharedPreferences prefs;

  AppLocalizations get l10n => container.read(appLocalizationsProvider);

  String get location => router.state.uri.toString();

  Future<void> pump(
    WidgetTester tester,
    String at, {
    Locale locale = kEnglish,
    Brightness brightness = Brightness.light,
    double textScale = 1,
    Size size = TestSizes.phone,
    UserModel? data,
    bool loadProfile = true,
    double keyboard = 0,
  }) async {
    tester.useScreen(size);
    SharedPreferences.setMockInitialValues({
      SharedPrefKeys.localeMode: locale.languageCode,
      SharedPrefKeys.themeMode: brightness.name,
    });
    prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        fbAuthProvider.overrideWithValue(FakeAuth(user)),
        fbFirestoreProvider.overrideWithValue(db),
        firestoreLocalStoreProvider.overrideWithValue(store),
        appIconServiceProvider.overrideWithValue(appIcon),
        authTransitionProvider.overrideWithValue(transition),
        authStateProvider.overrideWith((_) => Stream.value(user)),
        currentUserDataProvider.overrideWith((_) => profile.stream),
        accountDeletionBlocksProvider.overrideWith((_) async => blocks),
        workspacesProvider.overrideWith(
          (_) => Stream.value([
            WorkspaceModel(
              id: 'w1',
              name: 'Studio',
              color: '#336699',
              createdAt: DateTime(2026),
            ),
          ]),
        ),
        clockProvider.overrideWithValue(() => DateTime(2026, 3, 4)),
      ],
    );
    addTearDown(container.dispose);

    router = GoRouter(
      initialLocation: at,
      routes: [
        GoRoute(
          path: AppRoutes.settings,
          builder: (_, _) => const SettingsScreen(),
          routes: [
            GoRoute(path: 'profile', builder: (_, _) => const ProfileScreen()),
            GoRoute(
              path: 'password',
              builder: (_, _) => const ChangePasswordScreen(),
            ),
            GoRoute(
              path: 'delete-account',
              builder: (_, _) => const DeleteAccountScreen(),
            ),
          ],
        ),
        for (final path in [AppRoutes.workspace, AppRoutes.designGallery])
          GoRoute(
            path: path,
            builder: (_, _) => Scaffold(body: Text(path)),
          ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            final locale = ref.watch(effectiveLocaleProvider);
            return MaterialApp.router(
              debugShowCheckedModeBanner: false,
              routerConfig: router,
              scaffoldMessengerKey: TTSnackbar.messengerKey,
              locale: locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: kAppLocalizationDelegates,
              theme: AppTheme.light(locale),
              darkTheme: AppTheme.dark(locale),
              themeMode: ref.watch(appThemeModeProvider),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(textScale),
                  viewInsets: EdgeInsets.only(bottom: keyboard),
                ),
                child: child!,
              ),
            );
          },
        ),
      ),
    );
    await tester.pump();
    if (loadProfile) {
      profile.add(data ?? kSara);
      await tester.pumpAndSettle();
    }
  }

  BuildContext context(WidgetTester tester) =>
      tester.element(find.byType(Scaffold).last);
}

Finder fieldNamed(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (w) => w is Semantics && w.properties.label == label,
  ),
  matching: find.byType(TextField),
);
