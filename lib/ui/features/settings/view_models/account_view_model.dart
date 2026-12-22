import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/services/data_errors.dart';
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

/// Changing the password and deleting the account.
@riverpod
class AccountViewModel extends _$AccountViewModel {
  @override
  AccountUiState build() => const AccountUiState();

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
