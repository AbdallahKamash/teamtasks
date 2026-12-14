// Enforces the layering in docs/IMPROVEMENT_GUIDE.md (Phase 1, step 26):
//   domain  <-  data  <-  ui
// `lib/domain` stays plain Dart, and `lib/data` never imports UI code.
//
// The violations that existed when this test was added are listed in
// [knownViolations]. A NEW violation fails the test, and so does fixing a
// known one without removing it from the list, which keeps the list honest.
// Phase 5 (steps 102-106) should empty it.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Imports that `lib/domain/**` must not use.
final _domainForbidden = RegExp(
  r"^import 'package:("
  r'flutter/|cloud_firestore/|firebase_[a-z_]+/|'
  r'teamtasks/(ui|data|screens|components|router|auth|l10n)/'
  r')',
);

/// Imports that `lib/data/**` must not use.
final _dataForbidden = RegExp(
  r"^import 'package:teamtasks/(ui|screens|components|router)/",
);

/// `path -> import` pairs present when the rule was introduced.
const knownViolations = <String>{
  'lib/domain/models/task_enums.dart -> '
      'package:teamtasks/l10n/app_localizations.dart',
  'lib/domain/services/validation_service.dart -> '
      'package:teamtasks/auth/auth_errors.dart',
  'lib/domain/services/validation_service.dart -> '
      'package:teamtasks/l10n/app_localizations.dart',
};

Set<String> _violations(String dir, RegExp forbidden) {
  final found = <String>{};
  final files = Directory(dir)
      .listSync(recursive: true)
      .whereType<File>()
      .where(
        (f) =>
            f.path.endsWith('.dart') &&
            !f.path.endsWith('.g.dart') &&
            !f.path.endsWith('.freezed.dart'),
      );
  for (final file in files) {
    for (final line in file.readAsLinesSync()) {
      if (!forbidden.hasMatch(line)) continue;
      final target = RegExp(r"^import '([^']+)'").firstMatch(line)!.group(1);
      found.add('${file.path.replaceAll(r'\', '/')} -> $target');
    }
  }
  return found;
}

void main() {
  test('layer boundaries hold (no new violations, no stale entries)', () {
    final actual = {
      ..._violations('lib/domain', _domainForbidden),
      ..._violations('lib/data', _dataForbidden),
    };

    final added = actual.difference(knownViolations);
    final fixed = knownViolations.difference(actual);

    expect(
      added,
      isEmpty,
      reason:
          'New layering violations. Move the code to the right layer '
          'instead of importing across it.',
    );
    expect(
      fixed,
      isEmpty,
      reason:
          'These known violations are fixed. Remove them from '
          'knownViolations so they cannot come back.',
    );
  });
}
