import 'package:cloud_firestore/cloud_firestore.dart';

/// Replaces the top-level Firestore [Timestamp]s of a document with
/// [DateTime]s, which is what the domain models read.
///
/// Nested maps are left alone: `tasks.meta` is passed through as stored.
Map<String, dynamic> withDates(Map<String, dynamic> data) => {
  for (final MapEntry(:key, :value) in data.entries)
    key: value is Timestamp ? value.toDate() : value,
};

/// How dates are written: an absolute moment, independent of time zone.
Timestamp? timestampOrNull(DateTime? date) =>
    date == null ? null : Timestamp.fromDate(date.toUtc());

/// The reverse of [withDates], for a map about to be written.
Map<String, dynamic> withTimestamps(Map<String, dynamic> data) => {
  for (final MapEntry(:key, :value) in data.entries)
    key: value is DateTime ? timestampOrNull(value) : value,
};

/// How a calendar day such as a birth date is written: midnight UTC of that
/// day, wherever the phone is.
Timestamp? dayToTimestampOrNull(DateTime? day) => day == null
    ? null
    : Timestamp.fromDate(DateTime.utc(day.year, day.month, day.day));

/// The day written by [dayToTimestampOrNull], as local midnight.
///
/// Older app versions wrote midnight in the writer's own time zone. The
/// nearest midnight UTC is the day they meant, for offsets up to 12 hours.
DateTime? dayFromTimestampOrNull(Object? raw) {
  if (raw is! Timestamp) return null;
  final day = raw.toDate().toUtc().add(const Duration(hours: 12));
  return DateTime(day.year, day.month, day.day);
}
