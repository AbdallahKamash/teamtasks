// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deferred_approvals.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds approvals during their undo window.
///
/// Approving a task schedules the write here instead of performing it, so
/// Undo simply cancels the timer: nothing reaches Firestore and the creator
/// is never notified. The provider is kept alive because the task screen
/// closes right after approving. The state is the set of task ids still
/// waiting. An approval pending when the app is killed is not written.

@ProviderFor(DeferredApprovals)
final deferredApprovalsProvider = DeferredApprovalsProvider._();

/// Holds approvals during their undo window.
///
/// Approving a task schedules the write here instead of performing it, so
/// Undo simply cancels the timer: nothing reaches Firestore and the creator
/// is never notified. The provider is kept alive because the task screen
/// closes right after approving. The state is the set of task ids still
/// waiting. An approval pending when the app is killed is not written.
final class DeferredApprovalsProvider
    extends $NotifierProvider<DeferredApprovals, Set<String>> {
  /// Holds approvals during their undo window.
  ///
  /// Approving a task schedules the write here instead of performing it, so
  /// Undo simply cancels the timer: nothing reaches Firestore and the creator
  /// is never notified. The provider is kept alive because the task screen
  /// closes right after approving. The state is the set of task ids still
  /// waiting. An approval pending when the app is killed is not written.
  DeferredApprovalsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deferredApprovalsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deferredApprovalsHash();

  @$internal
  @override
  DeferredApprovals create() => DeferredApprovals();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$deferredApprovalsHash() => r'089bbd6edb9c76d17e3a943de215134f6f8a0e6f';

/// Holds approvals during their undo window.
///
/// Approving a task schedules the write here instead of performing it, so
/// Undo simply cancels the timer: nothing reaches Firestore and the creator
/// is never notified. The provider is kept alive because the task screen
/// closes right after approving. The state is the set of task ids still
/// waiting. An approval pending when the app is killed is not written.

abstract class _$DeferredApprovals extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
