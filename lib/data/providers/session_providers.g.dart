// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(firestoreLocalStore)
final firestoreLocalStoreProvider = FirestoreLocalStoreProvider._();

final class FirestoreLocalStoreProvider
    extends
        $FunctionalProvider<
          FirestoreLocalStore,
          FirestoreLocalStore,
          FirestoreLocalStore
        >
    with $Provider<FirestoreLocalStore> {
  FirestoreLocalStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'firestoreLocalStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$firestoreLocalStoreHash();

  @$internal
  @override
  $ProviderElement<FirestoreLocalStore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FirestoreLocalStore create(Ref ref) {
    return firestoreLocalStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FirestoreLocalStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FirestoreLocalStore>(value),
    );
  }
}

String _$firestoreLocalStoreHash() =>
    r'96cb9cccfc60f010d32ba98b8444c5590c22efbb';

@ProviderFor(sessionTeardown)
final sessionTeardownProvider = SessionTeardownProvider._();

final class SessionTeardownProvider
    extends
        $FunctionalProvider<SessionTeardown, SessionTeardown, SessionTeardown>
    with $Provider<SessionTeardown> {
  SessionTeardownProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionTeardownProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionTeardownHash();

  @$internal
  @override
  $ProviderElement<SessionTeardown> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SessionTeardown create(Ref ref) {
    return sessionTeardown(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SessionTeardown value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SessionTeardown>(value),
    );
  }
}

String _$sessionTeardownHash() => r'a3eed1c98905f017f5d0ca73087fe11adcb3d329';
