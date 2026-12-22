// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the account signs in with a password. Without a list of sign-in
/// methods to go by, assume that it does: the server checks the password.

@ProviderFor(usesPassword)
final usesPasswordProvider = UsesPasswordProvider._();

/// Whether the account signs in with a password. Without a list of sign-in
/// methods to go by, assume that it does: the server checks the password.

final class UsesPasswordProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether the account signs in with a password. Without a list of sign-in
  /// methods to go by, assume that it does: the server checks the password.
  UsesPasswordProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'usesPasswordProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$usesPasswordHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return usesPassword(ref);
  }
}

String _$usesPasswordHash() => r'a17f606d2c3f45377443e50e64fc3d2fa9043d54';

/// The workspaces that keep the account from being deleted, so that they can be
/// named before a password is asked for. An error means they could not be
/// checked; the deletion checks them again in any case.

@ProviderFor(accountDeletionBlocks)
final accountDeletionBlocksProvider = AccountDeletionBlocksProvider._();

/// The workspaces that keep the account from being deleted, so that they can be
/// named before a password is asked for. An error means they could not be
/// checked; the deletion checks them again in any case.

final class AccountDeletionBlocksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<BlockingWorkspace>>,
          List<BlockingWorkspace>,
          FutureOr<List<BlockingWorkspace>>
        >
    with
        $FutureModifier<List<BlockingWorkspace>>,
        $FutureProvider<List<BlockingWorkspace>> {
  /// The workspaces that keep the account from being deleted, so that they can be
  /// named before a password is asked for. An error means they could not be
  /// checked; the deletion checks them again in any case.
  AccountDeletionBlocksProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'accountDeletionBlocksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountDeletionBlocksHash();

  @$internal
  @override
  $FutureProviderElement<List<BlockingWorkspace>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<BlockingWorkspace>> create(Ref ref) {
    return accountDeletionBlocks(ref);
  }
}

String _$accountDeletionBlocksHash() =>
    r'46f67c393d9c3fdb40182e11bf809ad5645f49c8';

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

String _$accountViewModelHash() => r'2e67dada0c40d7ec0b8b608d2bdbb94b26ff24b7';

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
