import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/domain/models/pending_assignment_model.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

part 'invitation_detail_view_model.g.dart';

/// Answers the invitation [assignmentId], wherever it is shown. The state is
/// whether an answer is being sent.
@riverpod
class InvitationDetailViewModel extends _$InvitationDetailViewModel {
  @override
  bool build(String assignmentId) => false;

  Future<ActionResult> accept(PendingAssignmentModel assignment) async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return const ActionResult.ignored();
    final userData = ref.read(currentUserDataProvider).value;
    final repo = ref.read(invitationRepositoryProvider);
    final l10n = ref.read(appLocalizationsProvider);
    return _run(
      () => repo.acceptAssignment(
        assignment,
        user.uid,
        userData?.displayName ?? user.displayName,
        user.email,
        pfp: userData?.pfp ?? user.photoURL,
        fallbackDisplayName: l10n.defaultUserName,
      ),
      done: ActionFeedback(FeedbackTone.success, l10n.invitationAcceptedToast),
      errorTitle: l10n.invitationAcceptErrorToast,
    );
  }

  Future<ActionResult> reject(String assignmentId) async {
    final repo = ref.read(invitationRepositoryProvider);
    final l10n = ref.read(appLocalizationsProvider);
    return _run(
      () => repo.rejectAssignment(assignmentId),
      done: ActionFeedback(FeedbackTone.info, l10n.invitationRejectedToast),
      errorTitle: l10n.invitationRejectErrorToast,
    );
  }

  Future<ActionResult> _run(
    Future<void> Function() answer, {
    required ActionFeedback done,
    required String errorTitle,
  }) async {
    if (state) return const ActionResult.ignored();
    final l10n = ref.read(appLocalizationsProvider);
    state = true;
    try {
      await answer();
      return ActionResult.success(feedback: done);
    } catch (e) {
      debugPrint('Answering an invitation failed: $e');
      return ActionResult.failure(
        ActionFeedback(
          FeedbackTone.error,
          errorTitle,
          describeAuthError(e, l10n).message,
        ),
      );
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
