import 'package:teamtasks/auth/auth_errors.dart';

/// Centralized input validation helpers returning user-facing Arabic errors.
abstract final class ValidationService {
  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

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
  }) {
    final trimmedEmail = email.trim();
    final trimmedPassword = password.trim();
    final missing = [
      if (trimmedEmail.isEmpty) AuthField.email,
      if (trimmedPassword.isEmpty) AuthField.password,
    ];
    if (missing.isNotEmpty) return missingFields(missing);
    if (!isValidEmail(trimmedEmail)) return invalidEmailFailure;
    return null;
  }

  static AuthFailure? validateSignUp({
    required String displayName,
    required String email,
    required String password,
    required String confirmPassword,
  }) {
    final name = displayName.trim();
    final trimmedEmail = email.trim();
    final trimmedPassword = password.trim();
    final trimmedConfirm = confirmPassword.trim();

    final missing = [
      if (name.isEmpty) AuthField.name,
      if (trimmedEmail.isEmpty) AuthField.email,
      if (trimmedPassword.isEmpty) AuthField.password,
      if (trimmedConfirm.isEmpty) AuthField.confirmPassword,
    ];
    if (missing.isNotEmpty) return missingFields(missing);

    if (name.length < 2) {
      return const AuthFailure(
        'الاسم قصير جدًا',
        'أدخل اسمك الكامل ليتعرّف عليك فريقك.',
        {AuthField.name},
      );
    }
    if (!isValidEmail(trimmedEmail)) return invalidEmailFailure;
    if (trimmedPassword.length < 6) {
      return const AuthFailure(
        'كلمة المرور قصيرة',
        'يجب أن تتكون من 6 أحرف على الأقل.',
        {AuthField.password},
      );
    }
    if (trimmedPassword != trimmedConfirm) {
      return const AuthFailure(
        'كلمتا المرور غير متطابقتين',
        'أعد كتابة كلمة المرور في حقل التأكيد.',
        {AuthField.confirmPassword},
      );
    }
    return null;
  }

  static AuthFailure? validateForgotPassword({required String email}) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return missingFields([AuthField.email]);
    if (!isValidEmail(trimmed)) return invalidEmailFailure;
    return null;
  }

  static String? validateDisplayName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'الرجاء إدخال الاسم بالكامل';
    if (trimmed.length < 2) return 'الاسم يجب أن يتكون من حرفين على الأقل';
    return null;
  }

  static String? validateOptionalHttpUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (!isValidHttpUrl(trimmed)) {
      return 'أدخل رابطًا صالحًا يبدأ بـ http:// أو https://';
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
