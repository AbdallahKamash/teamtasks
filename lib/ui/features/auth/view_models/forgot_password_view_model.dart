import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/domain/services/validation_service.dart';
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

  /// Returns `true` if reset email was sent successfully.
  Future<bool> submit(String email) async {
    if (state.isLoading) return false;
    final l10n = ref.read(appLocalizationsProvider);
    final validation = ValidationService.validateForgotPassword(
      email: email,
      l10n: l10n,
    );
    if (validation != null) {
      state = state.copyWith(
        emailError: validation.fields.contains(AuthField.email),
        errorTick: state.errorTick + 1,
      );
      Toast.show(
        validation.title,
        message: validation.message,
        type: validation.title == l10n.authInvalidEmailTitle
            ? ToastType.error
            : ToastType.warning,
      );
      return false;
    }

    state = state.copyWith(isLoading: true, emailError: false);
    try {
      final trimmed = email.trim();
      await ref.read(authRepositoryProvider).sendPasswordResetEmail(trimmed);
      Toast.success(
        l10n.forgotPasswordSentTitle,
        message: l10n.forgotPasswordSentMessage(trimmed),
      );
      return true;
    } catch (e) {
      final failure = describeAuthError(e, l10n);
      state = state.copyWith(
        emailError: failure.fields.contains(AuthField.email),
        errorTick: state.errorTick + 1,
      );
      Toast.error(failure.title, message: failure.message);
      return false;
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isLoading: false);
      }
    }
  }
}
