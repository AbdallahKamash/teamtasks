import 'package:freezed_annotation/freezed_annotation.dart';

// Tolerant readers for stored values. None of them throws: a missing or
// wrongly typed value becomes null (or the documented default), so one bad
// field never costs the whole document.

/// Stands in for a required date that is missing or unreadable. Fixed rather
/// than "now", so the same document always parses to an equal model and sorts
/// as the oldest entry instead of jumping to the top.
final DateTime unknownDate = DateTime.fromMillisecondsSinceEpoch(0);

String readString(Object? raw, {String fallback = ''}) =>
    raw is String ? raw : fallback;

String? readStringOrNull(Object? raw) => raw is String ? raw : null;

/// Reads a date as local time.
///
/// Older app versions stored `DateTime.now().toIso8601String()`, which has no
/// offset and means the writer's local time; those are read as local. Always
/// returning local time also keeps equality meaningful, because `DateTime ==`
/// treats the same instant in UTC and in local time as different.
DateTime? readDateOrNull(Object? raw) => switch (raw) {
  final DateTime date => date.toLocal(),
  final int millis when millis.abs() <= _maxEpochMillis =>
    DateTime.fromMillisecondsSinceEpoch(millis),
  final String text => DateTime.tryParse(text)?.toLocal(),
  _ => null,
};

/// The largest offset from the epoch a [DateTime] can hold.
const int _maxEpochMillis = 8640000000000000;

DateTime readDate(Object? raw) => readDateOrNull(raw) ?? unknownDate;

/// Keeps only the entries whose key and value are both strings.
Map<String, String>? readStringMapOrNull(Object? raw) {
  if (raw is! Map) return null;
  return {
    for (final entry in raw.entries)
      if (entry.key case final String key)
        if (entry.value case final String value) key: value,
  };
}

/// Keeps only the entries whose key is a string.
Map<String, dynamic>? readMapOrNull(Object? raw) {
  if (raw is! Map) return null;
  return {
    for (final entry in raw.entries)
      if (entry.key case final String key) key: entry.value,
  };
}

// The same readers as annotations, for models with generated JSON code.

class TolerantString implements JsonConverter<String, Object?> {
  const TolerantString();

  @override
  String fromJson(Object? json) => readString(json);

  @override
  Object? toJson(String object) => object;
}

class TolerantNullableString implements JsonConverter<String?, Object?> {
  const TolerantNullableString();

  @override
  String? fromJson(Object? json) => readStringOrNull(json);

  @override
  Object? toJson(String? object) => object;
}

class TolerantDate implements JsonConverter<DateTime, Object?> {
  const TolerantDate();

  @override
  DateTime fromJson(Object? json) => readDate(json);

  @override
  Object? toJson(DateTime object) => object.toIso8601String();
}

class TolerantNullableDate implements JsonConverter<DateTime?, Object?> {
  const TolerantNullableDate();

  @override
  DateTime? fromJson(Object? json) => readDateOrNull(json);

  @override
  Object? toJson(DateTime? object) => object?.toIso8601String();
}

class TolerantNullableStringMap
    implements JsonConverter<Map<String, String>?, Object?> {
  const TolerantNullableStringMap();

  @override
  Map<String, String>? fromJson(Object? json) => readStringMapOrNull(json);

  @override
  Object? toJson(Map<String, String>? object) => object;
}
