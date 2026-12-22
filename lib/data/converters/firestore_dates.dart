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
