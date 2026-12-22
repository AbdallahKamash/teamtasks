// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'edit_profile_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(EditProfileViewModel)
final editProfileViewModelProvider = EditProfileViewModelProvider._();

final class EditProfileViewModelProvider
    extends $NotifierProvider<EditProfileViewModel, EditProfileUiState> {
  EditProfileViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'editProfileViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$editProfileViewModelHash();

  @$internal
  @override
  EditProfileViewModel create() => EditProfileViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EditProfileUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EditProfileUiState>(value),
    );
  }
}

String _$editProfileViewModelHash() =>
    r'5e6a9e1a30f7b7e871f2199f35f18023315c2257';

abstract class _$EditProfileViewModel extends $Notifier<EditProfileUiState> {
  EditProfileUiState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<EditProfileUiState, EditProfileUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<EditProfileUiState, EditProfileUiState>,
              EditProfileUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
