import 'package:intl/intl.dart' show DateFormat;

final _formats = <(String, String), DateFormat>{};

/// The format of [pattern], an ICU pattern or skeleton such as `yMMMd`, in
/// [locale]. Each is made once: reading a pattern is slow, and every row of a
/// list writes a date.
///
/// Digits are Western in both languages, like every other number in the app.
DateFormat dateFormat(String pattern, String locale) =>
    _formats[(pattern, locale)] ??= (DateFormat(pattern, locale)
      ..useNativeDigits = false);
