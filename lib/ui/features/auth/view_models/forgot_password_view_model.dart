import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/domain/services/validation_service.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

part 'forgot_password_view_model.g.dart';

const int _resendCooldownSeconds = 30;

@immutable
class ForgotPasswordUiState {
  const ForgotPasswordUiState({
    this.isLoading = false,
    this.emailError = false,
    this.errorTick = 0,
    this.sentTo,
    this.resendSeconds = 0,
  });

  final bool isLoading;
  final bool emailError;
  final int errorTick;

  /// The address a link was asked for; null before the first request.
  final String? sentTo;

  /// Until another link may be asked for.
  final int resendSeconds;

  ForgotPasswordUiState copyWith({
    bool? isLoading,
    bool? emailError,
    int? errorTick,
    String? sentTo,
    int? resendSeconds,
  }) {
    return ForgotPasswordUiState(
      isLoading: isLoading ?? this.isLoading,
      emailError: emailError ?? this.emailError,
      errorTick: errorTick ?? this.errorTick,
      sentTo: sentTo ?? this.sentTo,
      resendSeconds: resendSeconds ?? this.resendSeconds,
    );
  }
}

@riverpod
class ForgotPasswordViewModel extends _$ForgotPasswordViewModel {
  Timer? _cooldown;

  @override
  ForgotPasswordUiState build() {
    ref.onDispose(() => _cooldown?.cancel());
    return const ForgotPasswordUiState();
  }

  /// Back to asking for an address.
  void startOver() {
    if (state.isLoading) return;
    _cooldown?.cancel();
    state = const ForgotPasswordUiState();
  }

  /// Asks for another link to the same address.
  Future<ActionResult> resend() async {
    final email = state.sentTo;
    if (email == null || state.resendSeconds > 0) {
      return const ActionResult.ignored();
    }
    return submit(email);
  }

  void _accepted(String email) {
    if (!ref.mounted) return;
    _cooldown?.cancel();
    state = state.copyWith(
      sentTo: email,
      resendSeconds: _resendCooldownSeconds,
    );
    _cooldown = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!ref.mounted) return timer.cancel();
      state = state.copyWith(resendSeconds: state.resendSeconds - 1);
      if (state.resendSeconds == 0) timer.cancel();
    });
  }

  void clearError() {
    if (!state.emailError) return;
    state = state.copyWith(emailError: false);
  }

  /// Sends the reset email. An address without an account counts as sent:
  /// saying otherwise would tell anyone who has one.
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
      try {
        await ref.read(authRepositoryProvider).sendPasswordResetEmail(trimmed);
      } on FirebaseAuthException catch (e) {
        if (e.code != 'user-not-found') rethrow;
      }
      _accepted(trimmed);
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
