import 'package:intl/intl.dart' as intl;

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
  static String formatDateTime(DateTime date) =>
      intl.DateFormat('yyyy/MM/dd · HH:mm').format(date.toLocal());

  static String formatDate(DateTime date) =>
      intl.DateFormat('yyyy/MM/dd').format(date.toLocal());

  static String formatCount(num value) =>
      intl.NumberFormat.decimalPattern().format(value);

  static String formatRelative(DateTime date, {DateTime? now}) {
    final reference = (now ?? DateTime.now()).toLocal();
    final local = date.toLocal();
    final diff = reference.difference(local);

    if (diff.isNegative || diff.inSeconds < 45) return 'الآن';
    if (diff.inMinutes < 60) {
      return 'منذ ${formatCount(diff.inMinutes)} دقيقة';
    }
    if (diff.inHours < 24) {
      return 'منذ ${formatCount(diff.inHours)} ساعة';
    }
    if (diff.inDays < 7) {
      return 'منذ ${formatCount(diff.inDays)} يوم';
    }
    return formatDate(local);
  }
}
