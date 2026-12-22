// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locale_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Persisted language preference (`system`, `ar`, `en`).

@ProviderFor(AppLocaleMode)
final appLocaleModeProvider = AppLocaleModeProvider._();

/// Persisted language preference (`system`, `ar`, `en`).
final class AppLocaleModeProvider
    extends $NotifierProvider<AppLocaleMode, AppLocalePreference> {
  /// Persisted language preference (`system`, `ar`, `en`).
  AppLocaleModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLocaleModeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLocaleModeHash();

  @$internal
  @override
  AppLocaleMode create() => AppLocaleMode();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLocalePreference value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLocalePreference>(value),
    );
  }
}

String _$appLocaleModeHash() => r'c469ae32cc0114ee83487d696862d1b3c6d71d8e';

/// Persisted language preference (`system`, `ar`, `en`).

abstract class _$AppLocaleMode extends $Notifier<AppLocalePreference> {
  AppLocalePreference build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppLocalePreference, AppLocalePreference>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppLocalePreference, AppLocalePreference>,
              AppLocalePreference,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Resolved active [Locale] (`ar` or `en`), synced with `Intl` & Firebase Auth.

@ProviderFor(effectiveLocale)
final effectiveLocaleProvider = EffectiveLocaleProvider._();

/// Resolved active [Locale] (`ar` or `en`), synced with `Intl` & Firebase Auth.

final class EffectiveLocaleProvider
    extends $FunctionalProvider<Locale, Locale, Locale>
    with $Provider<Locale> {
  /// Resolved active [Locale] (`ar` or `en`), synced with `Intl` & Firebase Auth.
  EffectiveLocaleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'effectiveLocaleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$effectiveLocaleHash();

  @$internal
  @override
  $ProviderElement<Locale> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Locale create(Ref ref) {
    return effectiveLocale(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Locale value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Locale>(value),
    );
  }
}

String _$effectiveLocaleHash() => r'00ca66dd1ffe3e88be0d600948fa84764e3518ce';

/// Synchronous [AppLocalizations] bound to [effectiveLocaleProvider] so ViewModels,
/// formatters, and non-widget services stay localized without `BuildContext`.

@ProviderFor(appLocalizations)
final appLocalizationsProvider = AppLocalizationsProvider._();

/// Synchronous [AppLocalizations] bound to [effectiveLocaleProvider] so ViewModels,
/// formatters, and non-widget services stay localized without `BuildContext`.

final class AppLocalizationsProvider
    extends
        $FunctionalProvider<
          AppLocalizations,
          AppLocalizations,
          AppLocalizations
        >
    with $Provider<AppLocalizations> {
  /// Synchronous [AppLocalizations] bound to [effectiveLocaleProvider] so ViewModels,
  /// formatters, and non-widget services stay localized without `BuildContext`.
  AppLocalizationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLocalizationsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLocalizationsHash();

  @$internal
  @override
  $ProviderElement<AppLocalizations> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppLocalizations create(Ref ref) {
    return appLocalizations(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLocalizations value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLocalizations>(value),
    );
  }
}

String _$appLocalizationsHash() => r'e1aa2cdb6b2fddd7495a924e85552e5f9947eb90';
