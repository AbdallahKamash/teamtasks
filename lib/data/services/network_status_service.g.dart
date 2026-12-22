// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'network_status_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(connectivityProbe)
final connectivityProbeProvider = ConnectivityProbeProvider._();

final class ConnectivityProbeProvider
    extends
        $FunctionalProvider<
          ConnectivityProbe,
          ConnectivityProbe,
          ConnectivityProbe
        >
    with $Provider<ConnectivityProbe> {
  ConnectivityProbeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectivityProbeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectivityProbeHash();

  @$internal
  @override
  $ProviderElement<ConnectivityProbe> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ConnectivityProbe create(Ref ref) {
    return connectivityProbe(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectivityProbe value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectivityProbe>(value),
    );
  }
}

String _$connectivityProbeHash() => r'6380dfc01824862180c21960ee7f3f2b31928f56';

@ProviderFor(NetworkStatus)
final networkStatusProvider = NetworkStatusProvider._();

final class NetworkStatusProvider
    extends $NotifierProvider<NetworkStatus, AppConnectionStatus> {
  NetworkStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'networkStatusProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$networkStatusHash();

  @$internal
  @override
  NetworkStatus create() => NetworkStatus();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppConnectionStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppConnectionStatus>(value),
    );
  }
}

String _$networkStatusHash() => r'f231cdd87e5850fdd110b3d3bbd07ade4afb9ce4';

abstract class _$NetworkStatus extends $Notifier<AppConnectionStatus> {
  AppConnectionStatus build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppConnectionStatus, AppConnectionStatus>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppConnectionStatus, AppConnectionStatus>,
              AppConnectionStatus,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
