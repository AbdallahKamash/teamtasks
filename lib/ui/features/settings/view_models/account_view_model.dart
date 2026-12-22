import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/router/auth_transition.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

part 'account_view_model.g.dart';

@immutable
class AccountUiState {
  const AccountUiState({
    this.isBusy = false,
    this.currentPasswordError = false,
    this.newPasswordError = false,
    this.blockingWorkspaces = const [],
  });

  final bool isBusy;
  final bool currentPasswordError;
  final bool newPasswordError;

  /// Workspaces the user still administers, after a refused deletion.
  final List<BlockingWorkspace> blockingWorkspaces;
}

Duration? _noRetry(int retryCount, Object error) => null;

/// Whether the account signs in with a password. Without a list of sign-in
/// methods to go by, assume that it does: the server checks the password.
@Riverpod(retry: _noRetry)
FutureOr<bool> usesPassword(Ref ref) {
  final user = ref.watch(authRepositoryProvider).currentUser;
  final methods = [...?user?.providerData.map((info) => info.providerId)];
  return methods.isEmpty || methods.contains('password');
}

/// The workspaces that keep the account from being deleted, so that they can be
/// named before a password is asked for. An error means they could not be
/// checked; the deletion checks them again in any case.
@Riverpod(retry: _noRetry)
Future<List<BlockingWorkspace>> accountDeletionBlocks(Ref ref) async {
  final uid = ref.watch(authRepositoryProvider).currentUser?.uid;
  if (uid == null) return const [];
  final membership = ref.watch(membershipRepositoryProvider);
  final ids = await ref.watch(workspaceIdsProvider.future);
  final blocks = await Future.wait([
    for (final id in ids) membership.leaveBlock(id, uid: uid),
  ]);
  return blocks.nonNulls.toList();
}

/// Changing the password and deleting the account.
@riverpod
class AccountViewModel extends _$AccountViewModel {
  @override
  AccountUiState build() => const AccountUiState();

  /// The shortest password Firebase accepts.
  static const int minPasswordLength = 6;

  /// Takes the marks off the fields once the user corrects them.
  void clearFieldErrors() {
    if (!state.currentPasswordError && !state.newPasswordError) return;
    state = AccountUiState(
      isBusy: state.isBusy,
      blockingWorkspaces: state.blockingWorkspaces,
    );
  }

  /// Looks again whether a workspace stands in the way of the deletion.
  void recheckDeletion() {
    state = const AccountUiState();
    ref.invalidate(accountDeletionBlocksProvider);
  }

  Future<ActionResult> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (state.isBusy) return const ActionResult.ignored();
    final l10n = ref.read(appLocalizationsProvider);
    if (currentPassword.isEmpty) return _passwordMissing();
    if (newPassword == currentPassword) {
      state = const AccountUiState(newPasswordError: true);
      return ActionResult.failure(
        ActionFeedback(
          FeedbackTone.warning,
          l10n.acctPasswordErrorTitle,
          l10n.acctSamePasswordMessage,
        ),
      );
    }

    if (newPassword.length < minPasswordLength) {
      state = const AccountUiState(newPasswordError: true);
      return ActionResult.failure(
        ActionFeedback(
          FeedbackTone.warning,
          l10n.validationPasswordTooShortTitle,
          l10n.validationPasswordTooShortMessage,
        ),
      );
    }

    final repository = ref.read(authRepositoryProvider);
    state = const AccountUiState(isBusy: true);
    try {
      await repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      if (ref.mounted) state = const AccountUiState();
      return ActionResult.success(
        feedback: ActionFeedback(
          FeedbackTone.success,
          l10n.acctPasswordChangedToast,
        ),
      );
    } catch (e) {
      return _failed(e, l10n);
    }
  }

  /// Deletes the account and leaves the signed-in part of the app. On
  /// failure the user stays where they are, see
  /// [AccountUiState.blockingWorkspaces].
  Future<ActionResult> deleteAccount({required String currentPassword}) async {
    if (state.isBusy) return const ActionResult.ignored();
    if (currentPassword.isEmpty) return _passwordMissing();
    final l10n = ref.read(appLocalizationsProvider);
    final transition = ref.read(authTransitionProvider);
    state = const AccountUiState(isBusy: true);
    try {
      final ran = await transition.deleteAccount(
        currentPassword: currentPassword,
      );
      if (ref.mounted) state = const AccountUiState();
      if (!ran) return const ActionResult.ignored();
      return ActionResult.success(
        feedback: ActionFeedback(FeedbackTone.success, l10n.acctDeletedToast),
      );
    } catch (e) {
      return _failed(e, l10n);
    }
  }

  ActionResult _passwordMissing() {
    final l10n = ref.read(appLocalizationsProvider);
    state = const AccountUiState(currentPasswordError: true);
    return ActionResult.failure(
      ActionFeedback(
        FeedbackTone.warning,
        l10n.authRequiredFieldTitle,
        l10n.acctPasswordRequiredMessage,
      ),
    );
  }

  ActionResult _failed(Object error, AppLocalizations l10n) {
    debugPrint('Account action failed: $error');
    final failure = describeAccountError(error, l10n);
    if (ref.mounted) {
      state = AccountUiState(
        currentPasswordError: isWrongPassword(error),
        newPasswordError: failure.fields.contains(AuthField.password),
        blockingWorkspaces: error is AccountDeletionBlockedException
            ? error.workspaces
            : const [],
      );
    }
    return ActionResult.failure(ActionFeedback.failure(failure));
  }
}
