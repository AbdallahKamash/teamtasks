// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approval_undo.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The approvals made in this session, by task id, so they can be undone.
///
/// Kept alive because the task screen, and with it its view model, usually
/// closes right after approving.

@ProviderFor(ApprovalUndo)
final approvalUndoProvider = ApprovalUndoProvider._();

/// The approvals made in this session, by task id, so they can be undone.
///
/// Kept alive because the task screen, and with it its view model, usually
/// closes right after approving.
final class ApprovalUndoProvider
    extends
        $NotifierProvider<
          ApprovalUndo,
          Map<String, ({TaskApproval approval, String workspaceId})>
        > {
  /// The approvals made in this session, by task id, so they can be undone.
  ///
  /// Kept alive because the task screen, and with it its view model, usually
  /// closes right after approving.
  ApprovalUndoProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'approvalUndoProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$approvalUndoHash();

  @$internal
  @override
  ApprovalUndo create() => ApprovalUndo();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(
    Map<String, ({TaskApproval approval, String workspaceId})> value,
  ) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<
            Map<String, ({TaskApproval approval, String workspaceId})>
          >(value),
    );
  }
}

String _$approvalUndoHash() => r'46a0a995cd4a5a0eb9adb68cd49d0079a8346b72';

/// The approvals made in this session, by task id, so they can be undone.
///
/// Kept alive because the task screen, and with it its view model, usually
/// closes right after approving.

abstract class _$ApprovalUndo
    extends
        $Notifier<Map<String, ({TaskApproval approval, String workspaceId})>> {
  Map<String, ({TaskApproval approval, String workspaceId})> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              Map<String, ({TaskApproval approval, String workspaceId})>,
              Map<String, ({TaskApproval approval, String workspaceId})>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                Map<String, ({TaskApproval approval, String workspaceId})>,
                Map<String, ({TaskApproval approval, String workspaceId})>
              >,
              Map<String, ({TaskApproval approval, String workspaceId})>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
