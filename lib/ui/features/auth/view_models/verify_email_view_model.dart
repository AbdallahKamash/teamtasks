import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/router/auth_transition.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

part 'verify_email_view_model.g.dart';

const int _verifyCooldownSeconds = 120;

@immutable
class VerifyEmailUiState {
  const VerifyEmailUiState({
    this.timerSeconds = _verifyCooldownSeconds,
    this.canResend = false,
    this.isChecking = false,
    this.email = '',
    this.feedback,
  });

  final int timerSeconds;
  final bool canResend;
  final bool isChecking;
  final String email;

  /// The latest thing to tell the user. A new instance each time, so a view
  /// listening for changes shows a repeated message again.
  final ActionFeedback? feedback;

  VerifyEmailUiState copyWith({
    int? timerSeconds,
    bool? canResend,
    bool? isChecking,
    String? email,
    ActionFeedback? feedback,
  }) {
    return VerifyEmailUiState(
      timerSeconds: timerSeconds ?? this.timerSeconds,
      canResend: canResend ?? this.canResend,
      isChecking: isChecking ?? this.isChecking,
      email: email ?? this.email,
      feedback: feedback ?? this.feedback,
    );
  }
}

@riverpod
class VerifyEmailViewModel extends _$VerifyEmailViewModel {
  Timer? _cooldownTimer;
  Timer? _pollTimer;
  bool _checking = false;

  /// Whether the user waits for the answer of the running check.
  bool _asked = false;
  bool _leaving = false;

  @override
  VerifyEmailUiState build() {
    ref.onDispose(_disposeTimers);
    final user = ref.read(authRepositoryProvider).currentUser;
    unawaited(Future.microtask(_init));
    return VerifyEmailUiState(email: user?.email ?? '');
  }

  void _disposeTimers() {
    _cooldownTimer?.cancel();
    _pollTimer?.cancel();
  }

  Future<void> _init() async {
    if (!ref.mounted) return;
    await _initCooldown();
    // Leaving while the first email was being sent has disposed the timers.
    if (!ref.mounted || _leaving) return;
    _startPolling();
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      unawaited(checkVerified(manual: false));
    });
  }

  Future<void> _initCooldown() async {
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) return;

    final prefs = ref.read(sharedPreferencesProvider);
    final key = SharedPrefKeys.verifyLastSentFor(user.uid);
    final lastSentMillis = prefs.getInt(key);

    final elapsed = lastSentMillis == null
        ? _verifyCooldownSeconds
        : ref
              .read(clockProvider)()
              .difference(DateTime.fromMillisecondsSinceEpoch(lastSentMillis))
              .inSeconds;
    if (elapsed < _verifyCooldownSeconds) {
      _startCooldownTimer(_verifyCooldownSeconds - elapsed);
      return;
    }
    final feedback = await _sendVerification();
    if (!ref.mounted) return;
    // A first email that went out needs no message: the screen says so.
    _afterSending(feedback, announce: feedback.tone != FeedbackTone.success);
  }

  void _startCooldownTimer(int seconds) {
    _cooldownTimer?.cancel();
    state = state.copyWith(timerSeconds: seconds, canResend: false);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!ref.mounted) return;
      if (state.timerSeconds > 1) {
        state = state.copyWith(timerSeconds: state.timerSeconds - 1);
      } else {
        state = state.copyWith(timerSeconds: 0, canResend: true);
        _cooldownTimer?.cancel();
      }
    });
  }

  /// Only an email that went out has to be waited for.
  void _afterSending(ActionFeedback feedback, {bool announce = true}) {
    if (announce) state = state.copyWith(feedback: feedback);
    if (feedback.tone == FeedbackTone.success) {
      _startCooldownTimer(_verifyCooldownSeconds);
    } else {
      _cooldownTimer?.cancel();
      state = state.copyWith(timerSeconds: 0, canResend: true);
    }
  }

  Future<ActionFeedback> _sendVerification() async {
    final repo = ref.read(authRepositoryProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    final l10n = ref.read(appLocalizationsProvider);
    final clock = ref.read(clockProvider);
    final uid = repo.currentUser?.uid;
    try {
      await repo.sendEmailVerification();
      if (uid != null) {
        await prefs.setInt(
          SharedPrefKeys.verifyLastSentFor(uid),
          clock().millisecondsSinceEpoch,
        );
      }
      return ActionFeedback(
        FeedbackTone.success,
        l10n.verifyEmailResentTitle,
        l10n.verifyEmailResentMessage,
      );
    } catch (e) {
      return ActionFeedback.failure(describeAuthError(e, l10n));
    }
  }

  Future<void> resendEmail() async {
    if (!state.canResend) return;
    // Off at once, so a second tap cannot send a second email.
    state = state.copyWith(canResend: false);
    final feedback = await _sendVerification();
    if (!ref.mounted) return;
    _afterSending(feedback);
  }

  /// Enters the app once the email is verified. Says so through
  /// [VerifyEmailUiState.feedback], and why not when [manual].
  Future<void> checkVerified({bool manual = true}) async {
    if (_leaving) return;
    if (manual) {
      _asked = true;
      state = state.copyWith(isChecking: true);
    }
    // A check that is already running answers for this one too.
    if (_checking) return;
    _checking = true;
    final repo = ref.read(authRepositoryProvider);
    final transition = ref.read(authTransitionProvider);
    final l10n = ref.read(appLocalizationsProvider);

    ActionFeedback? feedback;
    try {
      final verified = await repo.refreshVerification();
      if (!ref.mounted || _leaving) return;

      final user = repo.currentUser;
      if (verified && user != null) {
        _leaving = true;
        _pollTimer?.cancel();
        // Whatever was read with the old token was refused.
        ref
          ..invalidate(workspaceIdsProvider)
          ..invalidate(workspacesProvider)
          ..invalidate(pendingAssignmentsProvider);
        // Verification doesn't re-emit auth state, so publish here.
        unawaited(repo.syncEmailLookup(user));
        // Before the screen goes: it is the one listening.
        state = state.copyWith(
          feedback: ActionFeedback(
            FeedbackTone.success,
            l10n.verifyEmailSuccessTitle,
            l10n.verifyEmailSuccessMessage,
          ),
        );
        final arrived = await transition.enterApp();
        if (!arrived && ref.mounted) {
          _leaving = false;
          _startPolling();
        }
      } else {
        feedback = ActionFeedback(
          FeedbackTone.info,
          l10n.verifyEmailNotYetTitle,
          l10n.verifyEmailNotYetMessage,
        );
      }
    } catch (e) {
      feedback = ActionFeedback.failure(describeAuthError(e, l10n));
    } finally {
      _checking = false;
      if (ref.mounted && _asked) {
        _asked = false;
        state = state.copyWith(isChecking: false, feedback: feedback);
      }
    }
  }

  Future<void> leaveAndSignOut() async {
    if (_leaving) return;
    _leaving = true;
    _pollTimer?.cancel();
    final ok = await ref.read(authTransitionProvider).signOut();
    if (!ok && ref.mounted) {
      _leaving = false;
      _startPolling();
    }
  }
}
