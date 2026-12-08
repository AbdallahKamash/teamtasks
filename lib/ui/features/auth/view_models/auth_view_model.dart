import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/domain/services/validation_service.dart';
import 'package:teamtasks/router/auth_transition.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

part 'auth_view_model.g.dart';

@immutable
class AuthUiState {
  const AuthUiState({
    this.isSignup = false,
    this.isLoading = false,
    this.fieldErrors = const {},
    this.errorTick = 0,
  });

  final bool isSignup;
  final bool isLoading;
  final Set<AuthField> fieldErrors;
  final int errorTick;

  AuthUiState copyWith({
    bool? isSignup,
    bool? isLoading,
    Set<AuthField>? fieldErrors,
    int? errorTick,
  }) {
    return AuthUiState(
      isSignup: isSignup ?? this.isSignup,
      isLoading: isLoading ?? this.isLoading,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      errorTick: errorTick ?? this.errorTick,
    );
  }
}

@riverpod
class AuthViewModel extends _$AuthViewModel {
  @override
  AuthUiState build() => const AuthUiState();

  void toggleMode() {
    if (state.isLoading) return;
    state = state.copyWith(
      isSignup: !state.isSignup,
      fieldErrors: const {},
    );
  }

  void clearFieldError(AuthField field) {
    if (!state.fieldErrors.contains(field)) return;
    state = state.copyWith(
      fieldErrors: {...state.fieldErrors}..remove(field),
    );
  }

  AuthField? _fail(AuthFailure failure, {ToastType type = ToastType.error}) {
    state = state.copyWith(
      isLoading: false,
      fieldErrors: failure.fields,
      errorTick: state.errorTick + 1,
    );
    Toast.show(failure.title, message: failure.message, type: type);
    if (failure.fields.isEmpty) return null;
    return AuthField.values.firstWhere(failure.fields.contains);
  }

  Future<AuthField?> submitLogin({
    required String email,
    required String password,
  }) async {
    if (state.isLoading) return null;
    final l10n = ref.read(appLocalizationsProvider);
    final validation = ValidationService.validateLogin(
      email: email,
      password: password,
      l10n: l10n,
    );
    if (validation != null) {
      return _fail(
        validation,
        type: validation.title == l10n.authInvalidEmailTitle
            ? ToastType.error
            : ToastType.warning,
      );
    }

    state = state.copyWith(isLoading: true, fieldErrors: const {});
    try {
      final repo = ref.read(authRepositoryProvider);
      final ran = await ref
          .read(authTransitionProvider)
          .signIn(
            () => repo.signIn(email: email.trim(), password: password.trim()),
          );
      if (!ran) return null;

      final user = repo.currentUser;
      if (user != null && !user.emailVerified) {
        Toast.info(
          l10n.authVerifyRequiredTitle,
          message: l10n.authVerifyRequiredMessage(email.trim()),
        );
      } else {
        final name = user?.displayName;
        Toast.success(
          l10n.authSignedInTitle,
          message: name != null && name.isNotEmpty
              ? l10n.authWelcomeBackUser(name)
              : l10n.authSignInTitle,
        );
      }
      return null;
    } catch (e) {
      return _fail(describeAuthError(e, l10n));
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isLoading: false);
      }
    }
  }

  Future<AuthField?> submitSignUp({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    if (state.isLoading) return null;
    final l10n = ref.read(appLocalizationsProvider);
    final validation = ValidationService.validateSignUp(
      displayName: displayName,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
      l10n: l10n,
    );
    if (validation != null) {
      final isError =
          validation.title == l10n.authInvalidEmailTitle ||
          validation.fields.contains(AuthField.confirmPassword);
      return _fail(
        validation,
        type: isError ? ToastType.error : ToastType.warning,
      );
    }

    state = state.copyWith(isLoading: true, fieldErrors: const {});
    try {
      final repo = ref.read(authRepositoryProvider);
      final trimmedEmail = email.trim();
      final ran = await ref
          .read(authTransitionProvider)
          .signIn(
            () => repo.signUp(
              email: trimmedEmail,
              password: password.trim(),
              displayName: displayName.trim(),
            ),
          );
      if (!ran) return null;
      Toast.success(
        l10n.authAccountCreatedTitle,
        message: l10n.authVerificationSentMessage(trimmedEmail),
      );
      return null;
    } catch (e) {
      return _fail(describeAuthError(e, l10n));
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isLoading: false);
      }
    }
  }
}
