import 'dart:ui';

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
