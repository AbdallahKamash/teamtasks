import 'dart:ui';

import 'package:intl/intl.dart' as intl;
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/ui/core/utils/date_formats.dart';

/// Safe display guard preventing `"null"`, `"undefined"`, or blank API
/// strings from appearing directly in the UI.
extension NullableStringDisplayX on String? {
  String orPlaceholder([String fallback = '-']) {
    final raw = this?.trim();
    if (raw == null || raw.isEmpty) return fallback;
    final lower = raw.toLowerCase();
    if (lower == 'null' || lower == 'undefined') return fallback;
    return raw;
  }
}

/// Consistent locale-aware date, time, and numeric formatting helpers.
abstract final class DisplayFormatters {
  static final _count = intl.NumberFormat.decimalPattern('en_US');

  static String formatDateTime(DateTime date) =>
      dateFormat('yyyy/MM/dd · HH:mm', 'en_US').format(date.toLocal());

  static String formatDate(DateTime date) =>
      dateFormat('yyyy/MM/dd', 'en_US').format(date.toLocal());

  static String formatCount(num value) => _count.format(value);

  static String formatRelative(
    DateTime date, {
    DateTime? now,
    AppLocalizations? l10n,
  }) {
    final t = l10n ?? lookupAppLocalizations(const Locale('ar'));
    final reference = (now ?? DateTime.now()).toLocal();
    final local = date.toLocal();
    final diff = reference.difference(local);

    if (diff.isNegative || diff.inSeconds < 45) return t.timeJustNow;
    if (diff.inMinutes < 60) {
      return t.timeMinutesAgo(diff.inMinutes);
    }
    if (diff.inHours < 24) {
      return t.timeHoursAgo(diff.inHours);
    }
    if (diff.inDays < 7) {
      return t.timeDaysAgo(diff.inDays);
    }
    return formatDate(local);
  }
}
