import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/domain/services/validation_service.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

part 'forgot_password_view_model.g.dart';

@immutable
class ForgotPasswordUiState {
  const ForgotPasswordUiState({
    this.isLoading = false,
    this.emailError = false,
    this.errorTick = 0,
  });

  final bool isLoading;
  final bool emailError;
  final int errorTick;

  ForgotPasswordUiState copyWith({
    bool? isLoading,
    bool? emailError,
    int? errorTick,
  }) {
    return ForgotPasswordUiState(
      isLoading: isLoading ?? this.isLoading,
      emailError: emailError ?? this.emailError,
      errorTick: errorTick ?? this.errorTick,
    );
  }
}

@riverpod
class ForgotPasswordViewModel extends _$ForgotPasswordViewModel {
  @override
  ForgotPasswordUiState build() => const ForgotPasswordUiState();

  void clearError() {
    if (!state.emailError) return;
    state = state.copyWith(emailError: false);
  }

  /// Sends the reset email.
  Future<ActionResult> submit(String email) async {
    if (state.isLoading) return const ActionResult.ignored();
    final l10n = ref.read(appLocalizationsProvider);
    final validation = ValidationService.validateForgotPassword(
      email: email,
      l10n: l10n,
    );
    if (validation != null) {
      return _fail(
        validation,
        tone: validation.title == l10n.authInvalidEmailTitle
            ? FeedbackTone.error
            : FeedbackTone.warning,
      );
    }

    state = state.copyWith(isLoading: true, emailError: false);
    try {
      final trimmed = email.trim();
      await ref.read(authRepositoryProvider).sendPasswordResetEmail(trimmed);
      return ActionResult.success(
        feedback: ActionFeedback(
          FeedbackTone.success,
          l10n.forgotPasswordSentTitle,
          l10n.forgotPasswordSentMessage(trimmed),
        ),
      );
    } catch (e) {
      return _fail(describeAuthError(e, l10n));
    } finally {
      if (ref.mounted) state = state.copyWith(isLoading: false);
    }
  }

  ActionResult _fail(
    AuthFailure failure, {
    FeedbackTone tone = FeedbackTone.error,
  }) {
    if (ref.mounted) {
      state = state.copyWith(
        emailError: failure.fields.contains(AuthField.email),
        errorTick: state.errorTick + 1,
      );
    }
    return ActionResult.failure(ActionFeedback.failure(failure, tone: tone));
  }
}
