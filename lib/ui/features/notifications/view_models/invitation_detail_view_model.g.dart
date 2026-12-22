// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invitation_detail_view_model.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Answers the invitation [assignmentId], wherever it is shown. The state is
/// whether an answer is being sent.

@ProviderFor(InvitationDetailViewModel)
final invitationDetailViewModelProvider = InvitationDetailViewModelFamily._();

/// Answers the invitation [assignmentId], wherever it is shown. The state is
/// whether an answer is being sent.
final class InvitationDetailViewModelProvider
    extends $NotifierProvider<InvitationDetailViewModel, bool> {
  /// Answers the invitation [assignmentId], wherever it is shown. The state is
  /// whether an answer is being sent.
  InvitationDetailViewModelProvider._({
    required InvitationDetailViewModelFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'invitationDetailViewModelProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$invitationDetailViewModelHash();

  @override
  String toString() {
    return r'invitationDetailViewModelProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  InvitationDetailViewModel create() => InvitationDetailViewModel();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is InvitationDetailViewModelProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$invitationDetailViewModelHash() =>
    r'73e0a3d233d9d0988a30346c02a698c3ded7773e';

/// Answers the invitation [assignmentId], wherever it is shown. The state is
/// whether an answer is being sent.

final class InvitationDetailViewModelFamily extends $Family
    with
        $ClassFamilyOverride<
          InvitationDetailViewModel,
          bool,
          bool,
          bool,
          String
        > {
  InvitationDetailViewModelFamily._()
    : super(
        retry: null,
        name: r'invitationDetailViewModelProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Answers the invitation [assignmentId], wherever it is shown. The state is
  /// whether an answer is being sent.

  InvitationDetailViewModelProvider call(String assignmentId) =>
      InvitationDetailViewModelProvider._(argument: assignmentId, from: this);

  @override
  String toString() => r'invitationDetailViewModelProvider';
}

/// Answers the invitation [assignmentId], wherever it is shown. The state is
/// whether an answer is being sent.

abstract class _$InvitationDetailViewModel extends $Notifier<bool> {
  late final _$args = ref.$arg as String;
  String get assignmentId => _$args;

  bool build(String assignmentId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
