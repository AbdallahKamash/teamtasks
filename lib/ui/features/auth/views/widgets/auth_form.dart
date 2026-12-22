import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/domain/services/validation_service.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_notices.dart';

/// Says what is wrong with a value, or null.
typedef AuthRule = String? Function(String value, AppLocalizations l10n);

/// One field of an [AuthForm]: its text, its focus and its rule.
class AuthFormField {
  AuthFormField(this.rule, {String text = ''})
    : controller = TextEditingController(text: text);

  final AuthRule rule;
  final TextEditingController controller;
  final focus = FocusNode();

  /// Whether the user has had a chance to finish the value.
  bool checked = false;

  String get text => controller.text;

  /// Worked out when drawn, so that it follows the text and the language.
  String? error(BuildContext context) =>
      checked ? rule(text, context.l10n) : null;

  void dispose() {
    controller.dispose();
    focus.dispose();
  }
}

/// The behaviour the forms share: a field is checked once left, all of them on
/// submit, and the first one to correct gets the focus.
mixin AuthForm<W extends StatefulWidget> on State<W>, AuthNotices<W> {
  /// In the order of the screen.
  Map<AuthField, AuthFormField> get fields;

  bool _sending = false;

  @override
  void initState() {
    super.initState();
    for (final field in fields.values) {
      field.focus.addListener(() => _onFocusChange(field));
      field.controller.addListener(_onTextChange);
    }
  }

  @override
  void dispose() {
    for (final field in fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  void _onFocusChange(AuthFormField field) {
    // Passing through an empty field is not a mistake yet.
    if (field.focus.hasFocus || field.checked || _sending) return;
    if (field.text.trim().isEmpty) return;
    setState(() => field.checked = true);
  }

  void _onTextChange() {
    if (fields.values.any((field) => field.checked)) setState(() {});
  }

  /// Sends the form if every field is right. Shows a failure in the banner, or
  /// over whatever replaced this screen meanwhile.
  Future<void> submit(Future<ActionResult> Function() send) async {
    if (_sending) return;
    showNotice(null);
    setState(() {
      for (final field in fields.values) {
        field.checked = true;
      }
    });
    final invalid = fields.values
        .where((field) => field.error(context) != null)
        .firstOrNull;
    if (invalid != null) return invalid.focus.requestFocus();

    _sending = true;
    final result = await send();
    _sending = false;
    if (result.ok) return;
    // An account that was created before something failed has already sent the
    // router on; this screen learns of it with the next frame.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? true)) {
      return showFeedbackSnack(result.feedback);
    }
    showNotice(result.feedback);
    // The fields can take the focus again only once they are drawn enabled.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) fields[result.value]?.focus.requestFocus();
    });
  }
}

abstract final class AuthRules {
  static String? email(String value, AppLocalizations l10n) {
    if (value.trim().isEmpty) return l10n.onbEmailRequired;
    if (!ValidationService.isValidEmail(value)) {
      return l10n.authInvalidEmailMessage;
    }
    return null;
  }

  static String? name(String value, AppLocalizations l10n) =>
      switch (value.trim().length) {
        0 => l10n.onbNameRequired,
        1 => l10n.validationDisplayNameShort,
        _ => null,
      };

  // Passwords are never trimmed, but blank ones count as missing.
  static String? password(String value, AppLocalizations l10n) =>
      value.trim().isEmpty ? l10n.onbPasswordRequired : null;

  static String? newPassword(String value, AppLocalizations l10n) {
    if (value.trim().isEmpty) return l10n.onbNewPasswordRequired;
    if (value.length < _minPasswordLength) {
      return l10n.validationPasswordTooShortMessage;
    }
    return null;
  }

  static const _minPasswordLength = 6;
}
