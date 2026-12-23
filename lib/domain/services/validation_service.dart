import 'dart:ui';

import 'package:teamtasks/domain/services/auth_failure.dart';
import 'package:teamtasks/l10n/app_localizations.dart';

/// Centralized input validation helpers returning user-facing localized errors.
abstract final class ValidationService {
  /// The longest name the security rules accept.
  static const int maxNameLength = 80;

  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  static AppLocalizations _l10n(AppLocalizations? l10n) =>
      l10n ?? lookupAppLocalizations(const Locale('ar'));

  static bool isValidEmail(String email) => _emailRegex.hasMatch(email.trim());

  static bool isValidHttpUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return false;
    return (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  static AuthFailure? validateLogin({
    required String email,
    required String password,
    AppLocalizations? l10n,
  }) {
    final t = _l10n(l10n);
    final trimmedEmail = email.trim();
    // Passwords are never trimmed: spaces are part of them. Whitespace-only
    // input still counts as missing.
    final missing = [
      if (trimmedEmail.isEmpty) AuthField.email,
      if (password.trim().isEmpty) AuthField.password,
    ];
    if (missing.isNotEmpty) return missingFields(missing, t);
    if (!isValidEmail(trimmedEmail)) return buildInvalidEmailFailure(t);
    return null;
  }

  static AuthFailure? validateSignUp({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
    AppLocalizations? l10n,
  }) {
    final t = _l10n(l10n);
    final name = displayName.trim();
    final trimmedEmail = email.trim();

    // Passwords are never trimmed: spaces are part of them. Whitespace-only
    // input still counts as missing.
    final missing = [
      if (name.isEmpty) AuthField.name,
      if (trimmedEmail.isEmpty) AuthField.email,
      if (password.trim().isEmpty) AuthField.password,
      if (confirmPassword.trim().isEmpty) AuthField.confirmPassword,
    ];
    if (missing.isNotEmpty) return missingFields(missing, t);

    if (name.length < 2) {
      return AuthFailure(
        t.validationNameTooShortTitle,
        t.validationNameTooShortMessage,
        const {AuthField.name},
      );
    }
    // Checked before the account is created: the profile would be refused.
    if (name.length > maxNameLength) {
      return AuthFailure(
        t.validationNameTooLongTitle,
        t.stgTooLong(maxNameLength),
        const {AuthField.name},
      );
    }
    if (!isValidEmail(trimmedEmail)) return buildInvalidEmailFailure(t);
    if (password.length < 6) {
      return AuthFailure(
        t.validationPasswordTooShortTitle,
        t.validationPasswordTooShortMessage,
        const {AuthField.password},
      );
    }
    if (password != confirmPassword) {
      return AuthFailure(
        t.validationPasswordsMismatchTitle,
        t.validationPasswordsMismatchMessage,
        const {AuthField.confirmPassword},
      );
    }
    return null;
  }

  static AuthFailure? validateForgotPassword({
    required String email,
    AppLocalizations? l10n,
  }) {
    final t = _l10n(l10n);
    final trimmed = email.trim();
    if (trimmed.isEmpty) return missingFields([AuthField.email], t);
    if (!isValidEmail(trimmed)) return buildInvalidEmailFailure(t);
    return null;
  }

  static String? validateDisplayName(String? value, [AppLocalizations? l10n]) {
    final t = _l10n(l10n);
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return t.validationDisplayNameEmpty;
    if (trimmed.length < 2) return t.validationDisplayNameShort;
    return null;
  }

  static String? validateOptionalHttpUrl(
    String? value, [
    AppLocalizations? l10n,
  ]) {
    final t = _l10n(l10n);
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (!isValidHttpUrl(trimmed)) {
      return t.validationInvalidHttpUrl;
    }
    return null;
  }

  static String? validateRequiredText(
    String? value, {
    required String emptyMessage,
    int minLength = 1,
    String? tooShortMessage,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return emptyMessage;
    if (trimmed.length < minLength) {
      return tooShortMessage ?? emptyMessage;
    }
    return null;
  }
}
