// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Closed while signing out: [authState] then reports nobody, so every
/// provider of user data drops its Firestore listeners while the credentials
/// are still valid.

@ProviderFor(SessionGate)
final sessionGateProvider = SessionGateProvider._();

/// Closed while signing out: [authState] then reports nobody, so every
/// provider of user data drops its Firestore listeners while the credentials
/// are still valid.
final class SessionGateProvider extends $NotifierProvider<SessionGate, bool> {
  /// Closed while signing out: [authState] then reports nobody, so every
  /// provider of user data drops its Firestore listeners while the credentials
  /// are still valid.
  SessionGateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionGateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionGateHash();

  @$internal
  @override
  SessionGate create() => SessionGate();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$sessionGateHash() => r'0f3229be095a4f2ff236eb8f59684ba3fb3e54cc';

/// Closed while signing out: [authState] then reports nobody, so every
/// provider of user data drops its Firestore listeners while the credentials
/// are still valid.

abstract class _$SessionGate extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The signed-in user, once their ID token agrees that their email is
/// verified: the security rules read the token, so anything loaded with an
/// old one would be refused.

@ProviderFor(authState)
final authStateProvider = AuthStateProvider._();

/// The signed-in user, once their ID token agrees that their email is
/// verified: the security rules read the token, so anything loaded with an
/// old one would be refused.

final class AuthStateProvider
    extends $FunctionalProvider<AsyncValue<User?>, User?, Stream<User?>>
    with $FutureModifier<User?>, $StreamProvider<User?> {
  /// The signed-in user, once their ID token agrees that their email is
  /// verified: the security rules read the token, so anything loaded with an
  /// old one would be refused.
  AuthStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authStateHash();

  @$internal
  @override
  $StreamProviderElement<User?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<User?> create(Ref ref) {
    return authState(ref);
  }
}

String _$authStateHash() => r'f6ce221511f9651cd4c663a6adc1329926858937';

@ProviderFor(currentUserData)
final currentUserDataProvider = CurrentUserDataProvider._();

final class CurrentUserDataProvider
    extends
        $FunctionalProvider<
          AsyncValue<UserModel?>,
          UserModel?,
          Stream<UserModel?>
        >
    with $FutureModifier<UserModel?>, $StreamProvider<UserModel?> {
  CurrentUserDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserDataProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserDataHash();

  @$internal
  @override
  $StreamProviderElement<UserModel?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<UserModel?> create(Ref ref) {
    return currentUserData(ref);
  }
}

String _$currentUserDataHash() => r'd55ce7b52e5f68210daf7f21f6f1a0db357d6df4';
