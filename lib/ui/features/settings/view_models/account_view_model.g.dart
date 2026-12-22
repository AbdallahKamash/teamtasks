// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Changing the password and deleting the account.

@ProviderFor(AccountViewModel)
final accountViewModelProvider = AccountViewModelProvider._();

/// Changing the password and deleting the account.
final class AccountViewModelProvider
    extends $NotifierProvider<AccountViewModel, AccountUiState> {
  /// Changing the password and deleting the account.
  AccountViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountViewModelHash();

  @$internal
  @override
  AccountViewModel create() => AccountViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AccountUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AccountUiState>(value),
    );
  }
}

String _$accountViewModelHash() => r'4258b3be7804c9bdc0c8daeb3472fce41d9d55fb';

/// Changing the password and deleting the account.

abstract class _$AccountViewModel extends $Notifier<AccountUiState> {
  AccountUiState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AccountUiState, AccountUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AccountUiState, AccountUiState>,
              AccountUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
