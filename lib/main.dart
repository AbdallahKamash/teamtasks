import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/router/auth_curtain.dart';
import 'package:teamtasks/router/auth_transition.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/features/settings/view_models/theme_mode_provider.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      retry: _retry,
      child: const MyApp(),
    ),
  );
}

/// Riverpod 3 retries failed providers automatically, showing them as
/// "loading" in between. Errors that can never succeed on retry (permission
/// rules, bad data) should surface immediately instead of looking like a
/// slow spinner; transient ones (network) keep the default backoff.
Duration? _retry(int retryCount, Object error) {
  if (error is FirebaseException &&
      const {
        'permission-denied',
        'unauthenticated',
        'not-found',
        'invalid-argument',
        'failed-precondition',
      }.contains(error.code)) {
    return null;
  }
  if (error is TypeError || error is FormatException) return null;
  return ProviderContainer.defaultRetry(retryCount, error);
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(appThemeModeProvider);

    // Clear toasts when the session ends outside AuthTransition (e.g. token
    // revoked remotely); AuthTransition clears them itself on logout.
    ref.listen(authStateProvider, (prev, next) {
      if (prev?.value != null && next.value == null) Toast.dismissAll();
    });

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      scaffoldMessengerKey: rootMessengerKey,
      // Layering, outermost first: RTL → toasts → auth curtain → Navigator.
      // RTL here (inside Localizations, above the Navigator) makes every
      // route, dialog and the iOS swipe-back gesture mirror correctly.
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: AppToastHost(child: AuthCurtainHost(child: child!)),
      ),
      title: 'TeamTasks',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
    );
  }
}
