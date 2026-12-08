import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:teamtasks/l10n/app_localizations.dart';

enum AuthField { name, email, password, confirmPassword }

AppLocalizations _fallbackL10n() =>
    lookupAppLocalizations(const Locale('ar'));

extension AuthFieldLabel on AuthField {
  String get label => localizedLabel(_fallbackL10n());

  String localizedLabel(AppLocalizations l10n) => switch (this) {
    AuthField.name => l10n.authFieldName,
    AuthField.email => l10n.authFieldEmail,
    AuthField.password => l10n.authFieldPassword,
    AuthField.confirmPassword => l10n.authFieldConfirmPassword,
  };
}

/// A user-facing description of an auth failure, plus which fields to flag.
class AuthFailure {
  const AuthFailure(this.title, this.message, [this.fields = const {}]);

  final String title;
  final String message;
  final Set<AuthField> fields;
}

final _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

bool isValidEmail(String email) => _emailRegex.hasMatch(email);

/// Toast copy for one or more empty required fields (in the order given).
AuthFailure missingFields(List<AuthField> fields, [AppLocalizations? l10n]) {
  final t = l10n ?? _fallbackL10n();
  if (fields.length == 1) {
    return AuthFailure(
      t.authRequiredFieldTitle,
      t.authRequiredFieldMessage(fields.first.localizedLabel(t)),
      fields.toSet(),
    );
  }
  final separator = t.localeName == 'ar' ? '، ' : ', ';
  return AuthFailure(
    t.authMissingFieldsTitle,
    t.authMissingFieldsMessage(
      fields.map((f) => f.localizedLabel(t)).join(separator),
    ),
    fields.toSet(),
  );
}

AuthFailure buildInvalidEmailFailure([AppLocalizations? l10n]) {
  final t = l10n ?? _fallbackL10n();
  return AuthFailure(
    t.authInvalidEmailTitle,
    t.authInvalidEmailMessage,
    const {AuthField.email},
  );
}

const invalidEmailFailure = AuthFailure(
  'بريد إلكتروني غير صالح',
  'تأكد من كتابته بشكل صحيح، مثل name@example.com',
  {AuthField.email},
);

AuthFailure describeAuthError(Object error, [AppLocalizations? l10n]) {
  final t = l10n ?? _fallbackL10n();
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'invalid-email':
      case 'missing-email':
        return buildInvalidEmailFailure(t);
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'INVALID_LOGIN_CREDENTIALS':
        return AuthFailure(
          t.authWrongCredentialsTitle,
          t.authWrongCredentialsMessage,
          const {AuthField.email, AuthField.password},
        );
      case 'user-disabled':
        return AuthFailure(
          t.authUserDisabledTitle,
          t.authUserDisabledMessage,
          const {AuthField.email},
        );
      case 'email-already-in-use':
        return AuthFailure(
          t.authEmailInUseTitle,
          t.authEmailInUseMessage,
          const {AuthField.email},
        );
      case 'weak-password':
        return AuthFailure(
          t.authWeakPasswordTitle,
          t.authWeakPasswordMessage,
          const {AuthField.password},
        );
      case 'too-many-requests':
        return AuthFailure(
          t.authTooManyRequestsTitle,
          t.authTooManyRequestsMessage,
        );
      case 'network-request-failed':
        return AuthFailure(
          t.authNoConnectionTitle,
          t.authNoConnectionMessage,
        );
      case 'operation-not-allowed':
        return AuthFailure(
          t.authNotAllowedTitle,
          t.authNotAllowedMessage,
        );
    }
  }

  if (error is TimeoutException) {
    return AuthFailure(t.authTimeoutTitle, t.authTimeoutMessage);
  }

  if (error is SocketException) {
    return AuthFailure(t.authNoConnectionTitle, t.authNoConnectionMessage);
  }

  if (error is FirebaseException) {
    if (error.code == 'permission-denied') {
      return AuthFailure(
        t.authPermissionDeniedTitle,
        t.authPermissionDeniedMessage,
      );
    }
    if (error.code == 'unavailable' ||
        error.code == 'deadline-exceeded' ||
        error.code == 'aborted') {
      return AuthFailure(
        t.authNetworkUnstableTitle,
        t.authNetworkUnstableMessage,
      );
    }
  }

  return AuthFailure(t.unexpectedErrorTitle, t.unexpectedErrorMessage);
}
