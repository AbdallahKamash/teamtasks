// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Read state of notifications. Answering an invitation is
/// `InvitationDetailViewModel`'s job.

@ProviderFor(NotificationsViewModel)
final notificationsViewModelProvider = NotificationsViewModelProvider._();

/// Read state of notifications. Answering an invitation is
/// `InvitationDetailViewModel`'s job.
final class NotificationsViewModelProvider
    extends $NotifierProvider<NotificationsViewModel, NotificationsUiState> {
  /// Read state of notifications. Answering an invitation is
  /// `InvitationDetailViewModel`'s job.
  NotificationsViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationsViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationsViewModelHash();

  @$internal
  @override
  NotificationsViewModel create() => NotificationsViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationsUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationsUiState>(value),
    );
  }
}

String _$notificationsViewModelHash() =>
    r'118c8e5051ee50ac5e32c4b534fe2e13fe4e01c6';

/// Read state of notifications. Answering an invitation is
/// `InvitationDetailViewModel`'s job.

abstract class _$NotificationsViewModel
    extends $Notifier<NotificationsUiState> {
  NotificationsUiState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NotificationsUiState, NotificationsUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NotificationsUiState, NotificationsUiState>,
              NotificationsUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
