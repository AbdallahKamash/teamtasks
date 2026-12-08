// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_shell_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(homeShell)
final homeShellProvider = HomeShellProvider._();

final class HomeShellProvider
    extends $FunctionalProvider<HomeShellState, HomeShellState, HomeShellState>
    with $Provider<HomeShellState> {
  HomeShellProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeShellProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeShellHash();

  @$internal
  @override
  $ProviderElement<HomeShellState> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HomeShellState create(Ref ref) {
    return homeShell(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HomeShellState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HomeShellState>(value),
    );
  }
}

String _$homeShellHash() => r'9d75347d0d3de859d5607371c2faacdd287ffae0';
