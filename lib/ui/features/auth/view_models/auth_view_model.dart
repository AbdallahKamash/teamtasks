import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/repositories/auth_repository.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/domain/services/validation_service.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/router/auth_transition.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

part 'auth_view_model.g.dart';

@immutable
class AuthUiState {
  const AuthUiState({this.isLoading = false, this.email = ''});

  final bool isLoading;

  /// The email typed so far, for the next screen of the flow to start with.
  final String email;

  AuthUiState copyWith({bool? isLoading, String? email}) => AuthUiState(
    isLoading: isLoading ?? this.isLoading,
    email: email ?? this.email,
  );
}

@riverpod
class AuthViewModel extends _$AuthViewModel {
  @override
  AuthUiState build() => const AuthUiState();

  void rememberEmail(String email) =>
      state = state.copyWith(email: email.trim());

  /// The result's value is the first field to correct, if any.
  static ActionResult<AuthField> _failure(
    AuthFailure failure, {
    FeedbackTone tone = FeedbackTone.error,
  }) => ActionResult.failure(
    ActionFeedback.failure(failure, tone: tone),
    AuthField.values.where(failure.fields.contains).firstOrNull,
  );

  Future<ActionResult<AuthField>> submitLogin({
    required String email,
    required String password,
  }) async {
    if (state.isLoading) return const ActionResult.ignored();
    final l10n = ref.read(appLocalizationsProvider);
    final validation = ValidationService.validateLogin(
      email: email,
      password: password,
      l10n: l10n,
    );
    if (validation != null) {
      return _failure(
        validation,
        tone: validation.title == l10n.authInvalidEmailTitle
            ? FeedbackTone.error
            : FeedbackTone.warning,
      );
    }

    final trimmedEmail = email.trim();
    return _run(
      l10n: l10n,
      credentials: (repo) =>
          repo.signIn(email: trimmedEmail, password: password),
      feedback: (repo) {
        final user = repo.currentUser;
        if (user != null && !user.emailVerified) {
          return ActionFeedback(
            FeedbackTone.info,
            l10n.authVerifyRequiredTitle,
            l10n.authVerifyRequiredMessage(trimmedEmail),
          );
        }
        final name = user?.displayName;
        return ActionFeedback(
          FeedbackTone.success,
          l10n.authSignedInTitle,
          name != null && name.isNotEmpty
              ? l10n.authWelcomeBackUser(name)
              : l10n.authSignInTitle,
        );
      },
    );
  }

  Future<ActionResult<AuthField>> submitSignUp({
    required String displayName,
    required String email,
    required String password,
  }) async {
    if (state.isLoading) return const ActionResult.ignored();
    final l10n = ref.read(appLocalizationsProvider);
    final validation = ValidationService.validateSignUp(
      displayName: displayName,
      email: email,
      password: password,
      confirmPassword: password,
      l10n: l10n,
    );
    if (validation != null) {
      return _failure(
        validation,
        tone: validation.title == l10n.authInvalidEmailTitle
            ? FeedbackTone.error
            : FeedbackTone.warning,
      );
    }

    final trimmedEmail = email.trim();
    return _run(
      l10n: l10n,
      credentials: (repo) => repo.signUp(
        email: trimmedEmail,
        password: password,
        displayName: displayName.trim(),
      ),
      feedback: (_) => ActionFeedback(
        FeedbackTone.success,
        l10n.authAccountCreatedTitle,
        l10n.authVerificationSentMessage(trimmedEmail),
      ),
    );
  }

  Future<ActionResult<AuthField>> _run({
    required AppLocalizations l10n,
    required Future<void> Function(AuthRepository repo) credentials,
    required ActionFeedback Function(AuthRepository repo) feedback,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    final transition = ref.read(authTransitionProvider);
    state = state.copyWith(isLoading: true);
    try {
      final ran = await transition.signIn(() => credentials(repo));
      if (!ran) return const ActionResult.ignored();
      return ActionResult.success(feedback: feedback(repo));
    } catch (e) {
      return _failure(describeAuthError(e, l10n));
    } finally {
      if (ref.mounted) state = state.copyWith(isLoading: false);
    }
  }
}
