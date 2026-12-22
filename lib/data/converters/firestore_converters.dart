import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Called for a document that cannot be turned into a model. [reason] names
/// the field at fault and never contains stored values.
typedef MalformedHandler =
    void Function(String collection, String id, String reason);

/// A `<model>FromFirestore` function: null when the document is unusable.
typedef DocumentParser<T extends Object> =
    T? Function(
      String id,
      Map<String, dynamic> data, {
      MalformedHandler? onMalformed,
    });

/// Used when no handler is given, so a skipped document always leaves a trace.
void logMalformed(String collection, String id, String reason) =>
    debugPrint('Skipped malformed document $collection/$id: $reason');

/// Parses every document in [docs], leaving out the unusable ones, so one bad
/// document never breaks a list.
///
/// ```dart
/// mapDocs(snapshot.docs, taskFromFirestore)
/// ```
List<T> mapDocs<T extends Object>(
  Iterable<DocumentSnapshot<Map<String, dynamic>>> docs,
  DocumentParser<T> parse, {
  MalformedHandler? onMalformed,
}) => [
  for (final doc in docs)
    if (doc.data() case final data?)
      ?parse(doc.id, data, onMalformed: onMalformed),
];

/// Whether every one of [fields] holds a non-blank string. Reports the first
/// that does not.
bool hasRequiredStrings(
  Map<String, dynamic> data,
  List<String> fields, {
  required String collection,
  required String id,
  MalformedHandler? onMalformed,
}) {
  for (final field in fields) {
    final value = data[field];
    if (value is String && value.trim().isNotEmpty) continue;
    (onMalformed ?? logMalformed)(
      collection,
      id,
      'missing or invalid "$field"',
    );
    return false;
  }
  return true;
}
