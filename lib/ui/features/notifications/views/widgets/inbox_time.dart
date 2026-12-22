import 'package:intl/intl.dart' show DateFormat;
import 'package:teamtasks/domain/models/json_readers.dart' show unknownDate;
import 'package:teamtasks/l10n/app_localizations.dart';

/// How long ago [date] was, as short as possible: "2 h". A date after a week.
/// Null when the date is unknown.
String? inboxAge(AppLocalizations l10n, DateTime date, DateTime now) {
  if (date == unknownDate) return null;
  final age = now.difference(date);
  if (age.inMinutes < 1) return l10n.inbNow;
  if (age.inHours < 1) return l10n.inbMinutes(age.inMinutes);
  if (age.inDays < 1) return l10n.inbHours(age.inHours);
  if (age.inDays < 7) return l10n.inbDays(age.inDays);
  return _format(
    date.toLocal().year == now.toLocal().year
        ? DateFormat.MMMd(l10n.localeName)
        : DateFormat.yMMMd(l10n.localeName),
    date,
  );
}

/// The date and time of [date] in full, for screen readers. Null when the date
/// is unknown.
String? inboxMoment(AppLocalizations l10n, DateTime date) => date == unknownDate
    ? null
    : _format(DateFormat.yMMMMd(l10n.localeName).add_jm(), date);

/// [text] closed with a full stop unless it ends in a mark of its own, so that
/// a screen reader pauses after it.
String asSentence(String text) =>
    RegExp(r'[.!?…؟]\s*$').hasMatch(text) ? text : '$text.';

/// Whether [date] is on the calendar day of [now], or later: the sender's
/// clock may run ahead.
bool isInboxToday(DateTime date, DateTime now) {
  final today = now.toLocal();
  return !date.toLocal().isBefore(DateTime(today.year, today.month, today.day));
}

/// Western digits in every language, as everywhere in the app.
String _format(DateFormat format, DateTime date) =>
    (format..useNativeDigits = false).format(date.toLocal());
