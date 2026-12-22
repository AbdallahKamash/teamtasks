import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/repositories/auth_repository.dart';
import 'package:teamtasks/data/services/firebase_bootstrap.dart';
import 'package:teamtasks/data/services/network_signals.dart';
import 'package:teamtasks/data/services/provider_retry.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/auth_curtain.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/settings/view_models/theme_mode_provider.dart';
import 'package:teamtasks/ui/features/shell/views/widgets/late_write_listener.dart';

void main() {
  // The binding and runApp must share a zone, so both are inside.
  runZonedGuarded(() {
    WidgetsFlutterBinding.ensureInitialized();
    installErrorHandlers();
    unawaited(startApp());
  }, _logUncaughtError);
}

/// Logs what would otherwise vanish in a release build. A crash reporter, if
/// one is added, belongs here.
@visibleForTesting
void installErrorHandlers() {
  FlutterError.onError = (details) {
    // Prints in debug builds only.
    FlutterError.presentError(details);
    if (!kDebugMode) {
      debugPrint('Flutter error: ${details.exceptionAsString()}');
    }
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    _logUncaughtError(error, stack);
    return true;
  };
  // Debug builds keep the red screen, which shows more.
  if (!kDebugMode) ErrorWidget.builder = buildFriendlyErrorWidget;
}

void _logUncaughtError(Object error, StackTrace stack) =>
    debugPrint('Uncaught error: $error\n$stack');

/// Starts Firebase, then the app; or says that it cannot start and lets the
/// user try again.
@visibleForTesting
Future<void> startApp({
  Future<void> Function() initialize = FirebaseBootstrap.initialize,
  Widget Function(SharedPreferences prefs) buildApp = _buildApp,
}) async {
  /// Null when it failed.
  Future<Widget?> start() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await initialize();
      return buildApp(prefs);
    } catch (error, stack) {
      _logUncaughtError(error, stack);
      return null;
    }
  }

  _run(await start() ?? StartupFailureApp(start: start));
}

// The app has its ProviderScope from _buildApp; the failure screen has no
// providers.
// ignore: riverpod_lint/missing_provider_scope
void _run(Widget root) => runApp(root);

Widget _buildApp(SharedPreferences prefs) {
  // Not from a provider: this decides about providers that failed.
  final auth = AuthRepository(
    FirebaseAuth.instance,
    FirebaseFirestore.instance,
  );
  return ProviderScope(
    // The root scope: the value exists for the whole app, not for a subtree.
    // ignore: riverpod_lint/scoped_providers_should_specify_dependencies
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    retry: ProviderRetry(
      isVerified: () => auth.isVerified,
      refreshToken: auth.refreshToken,
    ).call,
    observers: const [_ConnectionObserver()],
    child: const MyApp(),
  );
}

/// Tells the connection status about failed reads, so the offline notice does
/// not wait for the next check.
final class _ConnectionObserver extends ProviderObserver {
  const _ConnectionObserver();

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) => NetworkSignals.reportError(error);
}

/// Shown instead of the app when it could not start. Nothing else is up yet:
/// no providers, no saved language, so it follows the device's.
class StartupFailureApp extends StatefulWidget {
  const StartupFailureApp({required this.start, super.key});

  /// Returns the app, or null if it could not start.
  final Future<Widget?> Function() start;

  @override
  State<StartupFailureApp> createState() => _StartupFailureAppState();
}

class _StartupFailureAppState extends State<StartupFailureApp> {
  bool _retrying = false;

  Future<void> _retry() async {
    setState(() => _retrying = true);
    final app = await widget.start();
    if (app != null) return _run(app);
    if (mounted) setState(() => _retrying = false);
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalePreference.system.resolve();
    final l10n = lookupAppLocalizations(locale);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: kAppLocalizationDelegates,
      theme: AppTheme.lightFor(locale),
      darkTheme: AppTheme.darkFor(locale),
      home: Builder(
        builder: (context) => Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.acctStartupFailedTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.acctStartupFailedMessage,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton(
                      onPressed: _retrying ? null : _retry,
                      child: Text(l10n.acctStartupRetryButton),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Branded localized fallback shown if a widget fails to build in release mode.
Widget buildFriendlyErrorWidget(FlutterErrorDetails details) {
  return Builder(
    builder: (context) {
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      final isDark = theme.brightness == Brightness.dark;
      final danger = isDark
          ? AppSemanticColors.dark.danger
          : AppSemanticColors.light.danger;
      final locale = Localizations.maybeLocaleOf(context);
      final resolvedLocale = AppLocalePreference.system.resolve(locale);
      final l10n = lookupAppLocalizations(resolvedLocale);
      final dir =
          Directionality.maybeOf(context) ??
          (resolvedLocale.languageCode == 'ar'
              ? TextDirection.rtl
              : TextDirection.ltr);
      return Directionality(
        textDirection: dir,
        child: Material(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(AppRadii.md),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline_rounded, color: danger, size: 32),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.renderErrorFallback,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamilyForLocale(resolvedLocale),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                if (kDebugMode) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    details.exceptionAsString(),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamilyForLocale(resolvedLocale),
                      fontSize: 11,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Global scroll behavior displaying a crisp themed scrollbar on vertical lists.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (axisDirectionToAxis(details.direction) == Axis.horizontal) {
      return child;
    }
    final controller =
        details.controller ?? PrimaryScrollController.maybeOf(context);
    if (controller == null) return child;
    return Scrollbar(controller: controller, child: child);
  }
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(appThemeModeProvider);
    final locale = ref.watch(effectiveLocaleProvider);
    final l10n = ref.watch(appLocalizationsProvider);

    // Clear toasts when the session ends outside AuthTransition (e.g. token
    // revoked remotely); AuthTransition clears them itself on logout.
    ref.listen(authStateProvider, (prev, next) {
      if (prev?.value == null || next.value != null) return;
      Toast.dismissAll();
      TTSnackbar.messengerKey.currentState?.clearSnackBars();
    });
    // Keep the signed-in user's email_lookup entry current so teammates can
    // invite them. Fires when the restored session loads at startup, so it
    // also backfills accounts created before the lookup existed.
    ref.listen(authStateProvider.select((a) => a.value), (_, user) {
      if (user != null && user.emailVerified) {
        unawaited(ref.read(authRepositoryProvider).syncEmailLookup(user));
      }
    });

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: kAppLocalizationDelegates,
      scrollBehavior: const AppScrollBehavior(),
      scaffoldMessengerKey: TTSnackbar.messengerKey,
      // Layering, outermost first: TextScaler clamp -> Title -> toasts -> curtain -> Navigator.
      // RTL / LTR Directionality is driven automatically by MaterialApp.router's locale.
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: media.textScaler.clamp(
              minScaleFactor: 0.85,
              maxScaleFactor: 2.0,
            ),
          ),
          child: _RouteTitle(
            router: router,
            l10n: l10n,
            child: LateWriteListener(
              child: AppToastHost(child: AuthCurtainHost(child: child!)),
            ),
          ),
        );
      },
      title: 'TeamTasks',
      // The design system theme plus the colours that legacy toasts read.
      theme: AppTheme.lightFor(locale),
      darkTheme: AppTheme.darkFor(locale),
      themeMode: themeMode,
    );
  }
}

/// Names the window or browser tab after the page on top.
///
/// The router reports its first location while the first frame is still being
/// built, so a change that arrives during a build is applied after the frame.
class _RouteTitle extends StatefulWidget {
  const _RouteTitle({
    required this.router,
    required this.l10n,
    required this.child,
  });

  final GoRouter router;
  final AppLocalizations l10n;
  final Widget child;

  @override
  State<_RouteTitle> createState() => _RouteTitleState();
}

class _RouteTitleState extends State<_RouteTitle> {
  late String _location = _current;

  String get _current =>
      widget.router.routerDelegate.currentConfiguration.uri.toString();

  @override
  void initState() {
    super.initState();
    widget.router.routerDelegate.addListener(_onRoute);
  }

  @override
  void didUpdateWidget(_RouteTitle old) {
    super.didUpdateWidget(old);
    if (old.router == widget.router) return;
    old.router.routerDelegate.removeListener(_onRoute);
    widget.router.routerDelegate.addListener(_onRoute);
    _location = _current;
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_onRoute);
    super.dispose();
  }

  void _onRoute() {
    if (_current == _location) return;
    final building =
        SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks;
    if (!building) return setState(() => _location = _current);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && _current != _location) {
        setState(() => _location = _current);
      }
    });
  }

  @override
  Widget build(BuildContext context) => Title(
    title: AppRoutes.titleForLocation(_location, widget.l10n),
    color: Theme.of(context).colorScheme.primary,
    child: widget.child,
  );
}
