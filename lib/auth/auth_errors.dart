import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/l10n/app_localizations.dart';

enum AuthField { name, email, password, confirmPassword }

AppLocalizations _fallbackL10n() => lookupAppLocalizations(const Locale('ar'));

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
  return AuthFailure(t.authInvalidEmailTitle, t.authInvalidEmailMessage, const {
    AuthField.email,
  });
}

AuthFailure describeAuthError(Object error, [AppLocalizations? l10n]) {
  final t = l10n ?? _fallbackL10n();
  final typed = _describeDataError(error, t);
  if (typed != null) return typed;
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
        return AuthFailure(t.authNoConnectionTitle, t.authNoConnectionMessage);
      case 'requires-recent-login':
      case 'user-token-expired':
        return AuthFailure(t.acctSignInAgainTitle, t.acctSignInAgainMessage);
      case 'operation-not-allowed':
        return AuthFailure(t.authNotAllowedTitle, t.authNotAllowedMessage);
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

/// Whether the server rejected a password the user entered.
bool isWrongPassword(Object error) =>
    error is FirebaseAuthException &&
    const {
      'wrong-password',
      'invalid-credential',
      'INVALID_LOGIN_CREDENTIALS',
    }.contains(error.code);

/// Like [describeAuthError], for actions of a signed-in user who re-entered
/// their password: a rejected credential can only mean that password.
AuthFailure describeAccountError(Object error, [AppLocalizations? l10n]) {
  final t = l10n ?? _fallbackL10n();
  return isWrongPassword(error)
      ? AuthFailure(t.acctWrongPasswordTitle, t.acctWrongPasswordMessage)
      : describeAuthError(error, t);
}

/// The data layer's own typed errors; null for anything else.
AuthFailure? _describeDataError(
  Object error,
  AppLocalizations t,
) => switch (error) {
  NeedsConnectionException() => AuthFailure(
    t.authNoConnectionTitle,
    t.acctNeedsConnectionMessage,
  ),
  NotSignedInException() => AuthFailure(
    t.acctSignInAgainTitle,
    t.acctSignInAgainMessage,
  ),
  LeaveBlockedException(:final isLastAdmin) => AuthFailure(
    t.acctLeaveErrorTitle,
    isLastAdmin ? t.acctLeaveLastAdminMessage : t.acctLeaveAdminMessage,
  ),
  AccountDeletionBlockedException(:final workspaces) => AuthFailure(
    t.acctDeleteErrorTitle,
    t.acctDeleteBlockedMessage(
      workspaces.map((w) => w.name).join(t.localeName == 'ar' ? '، ' : ', '),
    ),
  ),
  RoleAssignmentException(:final reason) => AuthFailure(
    t.cannotChangeRoleTitle,
    switch (reason) {
      RoleAssignmentRefusal.ownRole => t.acctOwnRoleMessage,
      RoleAssignmentRefusal.roleExceedsYours => t.acctRoleExceedsYoursMessage,
      RoleAssignmentRefusal.memberIsProtected => t.acctMemberProtectedMessage,
    },
  ),
  RoleSaveException(:final reason) => AuthFailure(
    t.schemeSaveErrorToast,
    switch (reason) {
      RoleSaveRefusal.needsAdd => t.acctRolesNeedAddMessage,
      RoleSaveRefusal.needsEdit => t.acctRolesNeedEditMessage,
      RoleSaveRefusal.needsDelete => t.acctRolesNeedDeleteMessage,
      RoleSaveRefusal.grantsUnheldPermission => t.acctRolesGrantMessage,
      RoleSaveRefusal.ownRole => t.acctRolesOwnRoleMessage,
      RoleSaveRefusal.weakensAdmin => t.acctRolesWeakensAdminMessage,
      RoleSaveRefusal.tooManyRoles => t.acctRolesTooManyMessage,
      RoleSaveRefusal.tooManyChanges => t.acctRolesTooManyChangesMessage,
    },
  ),
  UnsyncedChangesDiscardedException() => AuthFailure(
    t.authNoConnectionTitle,
    t.acctUnsyncedDiscardedMessage,
  ),
  _ => null,
};
