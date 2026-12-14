import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/router/auth_transition.dart';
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
  });

  final int timerSeconds;
  final bool canResend;
  final bool isChecking;
  final String email;

  VerifyEmailUiState copyWith({
    int? timerSeconds,
    bool? canResend,
    bool? isChecking,
    String? email,
  }) {
    return VerifyEmailUiState(
      timerSeconds: timerSeconds ?? this.timerSeconds,
      canResend: canResend ?? this.canResend,
      isChecking: isChecking ?? this.isChecking,
      email: email ?? this.email,
    );
  }
}

@riverpod
class VerifyEmailViewModel extends _$VerifyEmailViewModel {
  Timer? _cooldownTimer;
  Timer? _pollTimer;
  bool _checking = false;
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

    int remaining;
    if (lastSentMillis == null) {
      await _sendVerification(silent: true);
      remaining = _verifyCooldownSeconds;
    } else {
      final lastSent = DateTime.fromMillisecondsSinceEpoch(lastSentMillis);
      final elapsed = DateTime.now().difference(lastSent).inSeconds;
      if (elapsed >= _verifyCooldownSeconds) {
        await _sendVerification(silent: true);
        remaining = _verifyCooldownSeconds;
      } else {
        remaining = _verifyCooldownSeconds - elapsed;
      }
    }

    if (!ref.mounted) return;
    if (remaining > 0) {
      _startCooldownTimer(remaining);
    } else {
      state = state.copyWith(timerSeconds: 0, canResend: true);
    }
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

  Future<void> _sendVerification({bool silent = false}) async {
    final repo = ref.read(authRepositoryProvider);
    final uid = repo.currentUser?.uid;
    try {
      await repo.sendEmailVerification();
      if (uid != null) {
        await ref
            .read(sharedPreferencesProvider)
            .setInt(
              SharedPrefKeys.verifyLastSentFor(uid),
              DateTime.now().millisecondsSinceEpoch,
            );
      }
      if (!silent) {
        final l10n = ref.read(appLocalizationsProvider);
        Toast.success(
          l10n.verifyEmailResentTitle,
          message: l10n.verifyEmailResentMessage,
        );
      }
    } catch (e) {
      if (!silent) {
        final failure = describeAuthError(
          e,
          ref.read(appLocalizationsProvider),
        );
        Toast.error(failure.title, message: failure.message);
      }
    }
  }

  Future<void> resendEmail() async {
    if (!state.canResend) return;
    await _sendVerification();
    if (ref.mounted) {
      _startCooldownTimer(_verifyCooldownSeconds);
    }
  }

  Future<void> checkVerified({bool manual = true}) async {
    if (_checking || _leaving) return;
    _checking = true;
    if (manual) state = state.copyWith(isChecking: true);

    try {
      final repo = ref.read(authRepositoryProvider);
      await repo.reloadUser();
      if (!ref.mounted || _leaving) return;

      final user = repo.currentUser;
      if (user != null && user.emailVerified) {
        _leaving = true;
        _pollTimer?.cancel();
        // Verification doesn't re-emit auth state, so publish here.
        unawaited(repo.syncEmailLookup(user));
        final arrived = await ref.read(authTransitionProvider).enterApp();
        if (arrived) {
          final l10n = ref.read(appLocalizationsProvider);
          Toast.success(
            l10n.verifyEmailSuccessTitle,
            message: l10n.verifyEmailSuccessMessage,
          );
        } else if (ref.mounted) {
          _leaving = false;
          _startPolling();
        }
      } else if (manual) {
        final l10n = ref.read(appLocalizationsProvider);
        Toast.info(
          l10n.verifyEmailNotYetTitle,
          message: l10n.verifyEmailNotYetMessage,
        );
      }
    } catch (e) {
      if (manual) {
        final failure = describeAuthError(
          e,
          ref.read(appLocalizationsProvider),
        );
        Toast.error(failure.title, message: failure.message);
      }
    } finally {
      _checking = false;
      if (ref.mounted && manual) {
        state = state.copyWith(isChecking: false);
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
