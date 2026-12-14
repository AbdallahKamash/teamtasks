// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verify_email_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(VerifyEmailViewModel)
final verifyEmailViewModelProvider = VerifyEmailViewModelProvider._();

final class VerifyEmailViewModelProvider
    extends $NotifierProvider<VerifyEmailViewModel, VerifyEmailUiState> {
  VerifyEmailViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'verifyEmailViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$verifyEmailViewModelHash();

  @$internal
  @override
  VerifyEmailViewModel create() => VerifyEmailViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VerifyEmailUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VerifyEmailUiState>(value),
    );
  }
}

String _$verifyEmailViewModelHash() =>
    r'bdfd1da5c17031f166a1a66aa764cfdf2589adf0';

abstract class _$VerifyEmailViewModel extends $Notifier<VerifyEmailUiState> {
  VerifyEmailUiState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<VerifyEmailUiState, VerifyEmailUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<VerifyEmailUiState, VerifyEmailUiState>,
              VerifyEmailUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
