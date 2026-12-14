import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/services/firebase_bootstrap.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/router/auth_curtain.dart';
import 'package:teamtasks/router/auth_transition.dart';
import 'package:teamtasks/router/router.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/core/theme/app_tokens.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';
import 'package:teamtasks/ui/features/settings/view_models/theme_mode_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorWidget.builder = buildFriendlyErrorWidget;
  final prefs = await SharedPreferences.getInstance();
  await FirebaseBootstrap.initialize();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      retry: _retry,
      child: const MyApp(),
    ),
  );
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
      final resolvedLocale = locale?.languageCode == 'en'
          ? const Locale('en')
          : const Locale('ar');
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
    final locale = ref.watch(effectiveLocaleProvider);
    final l10n = ref.watch(appLocalizationsProvider);

    // Clear toasts when the session ends outside AuthTransition (e.g. token
    // revoked remotely); AuthTransition clears them itself on logout.
    ref.listen(authStateProvider, (prev, next) {
      if (prev?.value != null && next.value == null) Toast.dismissAll();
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
      scaffoldMessengerKey: rootMessengerKey,
      // Layering, outermost first: TextScaler clamp -> Title -> toasts -> curtain -> Navigator.
      // RTL / LTR Directionality is driven automatically by MaterialApp.router's locale.
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: media.textScaler.clamp(
              minScaleFactor: 0.85,
              maxScaleFactor: 1.35,
            ),
          ),
          child: ListenableBuilder(
            listenable: router.routerDelegate,
            builder: (titleCtx, inner) {
              final location =
                  router.routerDelegate.currentConfiguration.uri.path;
              return Title(
                title: AppRoutes.titleForLocation(location, l10n),
                color: Theme.of(titleCtx).colorScheme.primary,
                child: inner!,
              );
            },
            child: AppToastHost(child: AuthCurtainHost(child: child!)),
          ),
        );
      },
      title: 'TeamTasks',
      theme: AppTheme.lightFor(locale),
      darkTheme: AppTheme.darkFor(locale),
      themeMode: themeMode,
    );
  }
}
