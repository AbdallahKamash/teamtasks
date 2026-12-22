// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_icon_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The home screen icon in use. Null where it cannot be chosen, and Settings
/// then leaves the choice out.

@ProviderFor(AppIconViewModel)
final appIconViewModelProvider = AppIconViewModelProvider._();

/// The home screen icon in use. Null where it cannot be chosen, and Settings
/// then leaves the choice out.
final class AppIconViewModelProvider
    extends $AsyncNotifierProvider<AppIconViewModel, AppIconStyle?> {
  /// The home screen icon in use. Null where it cannot be chosen, and Settings
  /// then leaves the choice out.
  AppIconViewModelProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appIconViewModelProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appIconViewModelHash();

  @$internal
  @override
  AppIconViewModel create() => AppIconViewModel();
}

String _$appIconViewModelHash() => r'cf3a025795fe881b2d74360e64947cc3e48ee356';

/// The home screen icon in use. Null where it cannot be chosen, and Settings
/// then leaves the choice out.

abstract class _$AppIconViewModel extends $AsyncNotifier<AppIconStyle?> {
  FutureOr<AppIconStyle?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AppIconStyle?>, AppIconStyle?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AppIconStyle?>, AppIconStyle?>,
              AsyncValue<AppIconStyle?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
