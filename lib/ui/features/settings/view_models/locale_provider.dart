import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart' as intl;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/l10n/app_localizations.dart';

part 'locale_provider.g.dart';

/// User-selected app language mode persisted across restarts.
enum AppLocalePreference {
  system,
  arabic,
  english;

  Locale? get explicitLocale => switch (this) {
    AppLocalePreference.system => null,
    AppLocalePreference.arabic => const Locale('ar'),
    AppLocalePreference.english => const Locale('en'),
  };

  Locale resolve([Locale? platformLocale]) {
    final explicit = explicitLocale;
    if (explicit != null) return explicit;
    final sys = platformLocale ?? PlatformDispatcher.instance.locale;
    return sys.languageCode == 'ar' ? const Locale('ar') : const Locale('en');
  }
}

/// Persisted language preference (`system`, `ar`, `en`).
@Riverpod(keepAlive: true)
class AppLocaleMode extends _$AppLocaleMode {
  @override
  AppLocalePreference build() {
    SharedPreferences? prefs;
    try {
      prefs = ref.read(sharedPreferencesProvider);
    } catch (_) {
      prefs = null;
    }
    final raw = prefs?.getString(SharedPrefKeys.localeMode);
    return switch (raw) {
      'ar' => AppLocalePreference.arabic,
      'en' => AppLocalePreference.english,
      _ => AppLocalePreference.system,
    };
  }

  Future<void> setLocaleMode(AppLocalePreference preference) async {
    state = preference;
    final serialized = switch (preference) {
      AppLocalePreference.system => 'system',
      AppLocalePreference.arabic => 'ar',
      AppLocalePreference.english => 'en',
    };
    try {
      await ref
          .read(sharedPreferencesProvider)
          .setString(SharedPrefKeys.localeMode, serialized);
    } catch (_) {}
  }

  /// Toggles cleanly between Arabic and English (switching away from `system`).
  Future<void> toggleLanguage() {
    final current = state.resolve();
    return setLocaleMode(
      current.languageCode == 'ar'
          ? AppLocalePreference.english
          : AppLocalePreference.arabic,
    );
  }
}

/// Resolved active [Locale] (`ar` or `en`), synced with `Intl` & Firebase Auth.
@Riverpod(keepAlive: true)
Locale effectiveLocale(Ref ref) {
  final pref = ref.watch(appLocaleModeProvider);
  final resolved = pref.resolve();
  intl.Intl.defaultLocale = resolved.languageCode;
  // Without Firebase (tests, previews) reading the repository throws; the
  // language for Firebase's emails is best effort, so skip it then.
  try {
    unawaited(
      ref.read(authRepositoryProvider).setLanguageCode(resolved.languageCode),
    );
  } on Object catch (e) {
    debugPrint('Firebase Auth language not set: $e');
  }
  return resolved;
}

/// Synchronous [AppLocalizations] bound to [effectiveLocaleProvider] so ViewModels,
/// formatters, and non-widget services stay localized without `BuildContext`.
@Riverpod(keepAlive: true)
AppLocalizations appLocalizations(Ref ref) {
  final locale = ref.watch(effectiveLocaleProvider);
  return lookupAppLocalizations(locale);
}
