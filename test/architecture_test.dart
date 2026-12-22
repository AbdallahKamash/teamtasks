// Rules about the code that the analyzer cannot check: which layer may use
// which, what feature code takes from the design system, that every string is
// translated, and that the two languages match.
//
//   domain  <-  data  <-  ui
//
// Violations that existed when a rule was added are listed next to it. A new
// one fails the test. So does fixing an old one without taking it off the
// list, which keeps the lists honest.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _features = 'lib/ui/features';
const _designSystem = 'lib/ui/core/design_system';

/// Shows the components with sample text. Debug builds only.
const _gallery = '$_features/design_gallery/';

// ------------------------------------------------------------ known violations

/// `path -> import`, for the layers.
const knownLayerViolations = <String>{
  // TODO(lead): these put a value into words, which is up to the interface.
  'lib/domain/models/task_enums.dart -> '
      'package:teamtasks/l10n/app_localizations.dart',
  'lib/domain/services/auth_failure.dart -> '
      'package:teamtasks/l10n/app_localizations.dart',
  'lib/domain/services/validation_service.dart -> '
      'package:teamtasks/l10n/app_localizations.dart',
};

// TODO(lead): these exceptions belong in lib/domain. Views catch them, and find
// them only in the repositories that throw them.
const knownRepositoryImports = <String, int>{
  '$_features/tasks/views/task_form_screen.dart': 1,
  '$_features/tasks/views/tasks_screen.dart': 1,
  '$_features/tasks/views/widgets/detail/detail_actions.dart': 1,
  '$_features/tasks/views/widgets/detail/detail_checklist.dart': 1,
  '$_features/tasks/views/widgets/detail/detail_composer.dart': 1,
};

/// How often a file imports legacy code.
const knownLegacyImports = <String, int>{
  // TODO(lead): the toast of a view model that no screen uses any more.
  '$_features/tasks/view_models/add_task_view_model.dart': 1,
};

/// How many literal colours a file has.
const knownColors = <String, int>{
  // The colours a user can give a workspace. They are data, not theme.
  '$_features/workspace/views/widgets/color_picker/workspace_palette.dart': 10,
  // Sample workspaces, whose colours are data too. Debug builds only.
  '${_gallery}views/widgets/gallery_data.dart': 3,
  // Transparent, which is the same in every theme.
  '$_features/tasks/views/widgets/form/checklist_editor.dart': 1,
  '$_features/workspace/views/widgets/switcher/workspace_popover.dart': 1,
};

/// How many literal font sizes and families a file has.
const knownFonts = <String, int>{};

/// How often a file asks the system for the time.
const knownClocks = <String, int>{
  // Sample tasks, due around today. Debug builds only.
  '${_gallery}views/widgets/gallery_data.dart': 1,
  // TODO(lead): the wait before another email can be sent.
  '$_features/auth/view_models/verify_email_view_model.dart': 2,
  // TODO(lead): the creation dates of a workspace and of an invitation.
  '$_features/workspace/view_models/workspace_form_view_model.dart': 1,
  '$_features/workspace/view_models/workspace_users_view_model.dart': 1,
  // TODO(lead): not the time, but a new id made from it.
  '$_features/tasks/views/widgets/form/checklist_editor.dart': 1,
  '$_features/workspace/view_models/roles_editor_view_model.dart': 1,
  '$_features/workspace/view_models/workspace_scheme_view_model.dart': 1,
};

/// How many untranslated strings a file shows.
const knownStrings = <String, int>{};

// ----------------------------------------------------------------------- rules

void main() {
  group('legacy code stays away', () {
    for (final directory in ['lib/screens', 'lib/models', 'lib/auth']) {
      test('$directory is gone', () => _expectNoFiles(directory));
    }

    test('features and the design system do not import it', () {
      _expectKnown(
        _imports([
          _features,
          _designSystem,
        ], RegExp('^package:teamtasks/(components|screens|ui/core/widgets)/')),
        knownLegacyImports,
        'Use the components in $_designSystem/components.',
      );
    });
  });

  group('layers', () {
    test('import only what is below them', () {
      final found = [
        ..._imports(
          ['lib/domain'],
          RegExp(
            '^package:(flutter|material_ui|cupertino_ui|cloud_firestore|'
            'firebase_[a-z_]+)/|'
            '^package:teamtasks/(ui|data|screens|components|router|auth|l10n)/',
          ),
        ),
        ..._imports([
          'lib/data',
        ], RegExp('^package:teamtasks/(ui|screens|components|router)/')),
      ];
      final known = {for (final v in found) '${v.path} -> ${v.what}'};
      _expectNone([
        for (final v in found)
          if (!knownLayerViolations.contains('${v.path} -> ${v.what}')) v,
      ], 'Move the code to the right layer instead of importing across it.');
      expect(
        knownLayerViolations.difference(known),
        isEmpty,
        reason: 'Fixed. Take these off knownLayerViolations.',
      );
    });

    test('views reach data through providers and view models', () {
      _expectKnown(
        _imports(
          [_features],
          RegExp(
            '^package:(cloud_firestore|firebase_auth)/|'
            '^package:teamtasks/data/repositories/',
          ),
        ).where((v) => v.path.contains('/views/')).toList(),
        knownRepositoryImports,
        'Read a provider or call the view model.',
      );
    });
  });

  group('features use the design system', () {
    test('for colours', () {
      _expectKnown(
        _matches(RegExp(r'\bColor(\(|\.from)|(?<![\w.])Colors\.')),
        knownColors,
        'Use context.colors.',
      );
    });

    test('for type', () {
      _expectKnown(
        _matches(RegExp(r'''\bfontSize:\s*[\d.]|\bfontFamily:\s*['"]''')),
        knownFonts,
        'Use context.type.',
      );
    });

    test('and material_ui instead of the material library', () {
      _expectNone(
        _imports([
          _features,
        ], RegExp(r'^package:flutter/(material|cupertino)\.dart$')),
        'Import package:material_ui/material_ui.dart.',
      );
    });
  });

  test('features take the time from the clock providers', () {
    _expectKnown(
      _matches(RegExp(r'\bDateTime\.(now|timestamp)\b')),
      knownClocks,
      'Watch nowProvider, or read clockProvider '
      '(lib/data/providers/clock_providers.dart).',
    );
  });

  test('every string a feature shows is translated', () {
    // `Text('…')`, `TextSpan(text: '…')` and the named arguments that end up
    // on screen or are read aloud.
    final shown = RegExp(
      r'(\bText\(|\bSelectableText\(|'
      r'\b(text|label|title|subtitle|message|tooltip|hint|hintText|helper|'
      r'placeholder|errorText|semanticLabel|semanticsLabel|actionLabel|'
      r'confirmLabel):)\s*$',
    );
    // The start of an address is the same in every language.
    final words = RegExp(r'^(?!https?://).*\p{L}', unicode: true, dotAll: true);
    _expectKnown(
      [
        for (final file in _sources([_features]))
          if (!file.path.startsWith(_gallery))
            for (final literal in file.literals)
              if (words.hasMatch(literal.text) &&
                  shown.hasMatch(file.before(literal.start)))
                file.violation(literal.start, "'${literal.text}'"),
      ],
      knownStrings,
      'Add it to lib/l10n/app_en.arb and app_ar.arb and use context.l10n.',
    );
  });

  group('the two languages', () {
    final en = _Arb('lib/l10n/app_en.arb');
    final ar = _Arb('lib/l10n/app_ar.arb');

    test('have no key twice', () {
      expect(en.duplicates, isEmpty, reason: 'Defined twice in ${en.path}.');
      expect(ar.duplicates, isEmpty, reason: 'Defined twice in ${ar.path}.');
    });

    test('have the same keys', () {
      final english = en.messages.keys.toSet();
      final arabic = ar.messages.keys.toSet();
      expect(
        english.difference(arabic),
        isEmpty,
        reason: 'Missing in ${ar.path}.',
      );
      expect(
        arabic.difference(english),
        isEmpty,
        reason: 'Missing in ${en.path}.',
      );
    });

    test('use the same placeholders', () {
      expect(
        [
          for (final MapEntry(:key, value: message) in en.messages.entries)
            if (ar.messages[key] case final translation?)
              if (_placeholders(message).join(', ') !=
                  _placeholders(translation).join(', '))
                '$key: ${_placeholders(message)} in English, '
                    '${_placeholders(translation)} in Arabic',
        ],
        isEmpty,
        reason: 'Each language must say everything the other says.',
      );
    });
  });

  group('the rules themselves', () {
    test('see through comments, strings and line breaks', () {
      final file = _Source('x.dart', '''
// Colors.red
/* Color(0xFF000000) /* nested */ Colors.red */
final a = 'Colors.red // \${b ? 'in ' : "x}"} ';
final b = Text(
  // Why.
  'Hello \$name',
);
''');
      expect(file.code, isNot(contains('Colors.red')));
      expect(file.code, contains('final b = Text('));
      final hello = file.literals.singleWhere((l) => l.text == 'Hello ');
      expect(file.before(hello.start), endsWith('Text('));
      expect(file.violation(hello.start, '').line, 6);
    });

    test('find the placeholders inside a plural', () {
      expect(
        _placeholders('{n, plural, =0{None} other{{n} of {total} by {who}}}'),
        ['n', 'total', 'who'],
      );
    });
  });
}

// ----------------------------------------------------------------- expectations

class _Violation {
  const _Violation(this.path, this.line, this.what);

  final String path;
  final int line;
  final String what;

  @override
  String toString() => '$path:$line  $what';
}

void _expectNone(Iterable<_Violation> found, String instead) {
  if (found.isNotEmpty) fail('$instead\n  ${found.join('\n  ')}');
}

/// [known] says how many there may be in a file. Counted rather than named by
/// line, which would change with every edit above it.
void _expectKnown(
  List<_Violation> found,
  Map<String, int> known,
  String instead,
) {
  final byFile = <String, List<_Violation>>{};
  for (final violation in found) {
    (byFile[violation.path] ??= []).add(violation);
  }
  _expectNone([
    for (final MapEntry(key: path, value: list) in byFile.entries)
      if (list.length > (known[path] ?? 0)) ...list,
  ], instead);
  final fixed = [
    for (final MapEntry(key: path, value: count) in known.entries)
      if ((byFile[path]?.length ?? 0) < count)
        '$path: $count listed, ${byFile[path]?.length ?? 0} left',
  ];
  expect(fixed, isEmpty, reason: 'Fixed. Lower the numbers in the list.');
}

void _expectNoFiles(String directory) {
  final files = _dartFiles(directory);
  if (files.isNotEmpty) {
    fail(
      '$directory is not coming back. See "Target structure" in '
      'docs/REDESIGN_PLAN.md.\n  ${files.map((f) => f.path).join('\n  ')}',
    );
  }
}

// --------------------------------------------------------------------- reading

List<File> _dartFiles(String directory) {
  final root = Directory(directory);
  if (!root.existsSync()) return const [];
  return root
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
}

/// Hand-written code only.
Iterable<_Source> _sources(List<String> directories) => directories
    .expand(_dartFiles)
    .where((file) => !RegExp(r'\.(g|freezed)\.dart$').hasMatch(file.path))
    .map(
      (file) =>
          _Source(file.path.replaceAll(r'\', '/'), file.readAsStringSync()),
    );

final _import = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

List<_Violation> _imports(List<String> directories, RegExp forbidden) => [
  for (final file in _sources(directories))
    for (final match in _import.allMatches(file.text))
      if (forbidden.hasMatch(match[1]!)) file.violation(match.start, match[1]!),
];

/// Where feature code matches [forbidden].
List<_Violation> _matches(RegExp forbidden) => [
  for (final file in _sources([_features]))
    for (final match in forbidden.allMatches(file.code))
      file.violation(match.start, file.lineAt(match.start)),
];

typedef _Literal = ({int start, String text});

/// A Dart file with its comments and strings told apart from its code.
class _Source {
  _Source(this.path, this.text) {
    _readCode(0);
    code = String.fromCharCodes(_code);
  }

  final String path;
  final String text;

  /// [text] with spaces for comments and for what is inside quotes, so that
  /// places in one are places in the other.
  late final String code;

  /// The strings, without what they interpolate.
  final literals = <_Literal>[];

  late final List<int> _code = [
    for (final unit in text.codeUnits) unit == 0x0A ? 0x0A : 0x20,
  ];

  /// The code up to [offset], without the space at its end.
  String before(int offset) => code.substring(0, offset).trimRight();

  String lineAt(int offset) {
    final end = text.indexOf('\n', offset);
    return text
        .substring(
          text.lastIndexOf('\n', offset) + 1,
          end < 0 ? text.length : end,
        )
        .trim();
  }

  _Violation violation(int offset, String what) => _Violation(
    path,
    '\n'.allMatches(text.substring(0, offset)).length + 1,
    what,
  );

  /// Reads code from [i] to the end, or to the brace that closes an
  /// interpolation. Returns where it stopped.
  int _readCode(int i, {bool interpolated = false}) {
    var depth = 0;
    while (i < text.length) {
      if (text.startsWith('//', i)) {
        final end = text.indexOf('\n', i);
        i = end < 0 ? text.length : end;
      } else if (text.startsWith('/*', i)) {
        i = _skipBlockComment(i);
      } else if (text[i] == "'" || text[i] == '"') {
        i = _readString(i);
      } else {
        if (text[i] == '{') depth++;
        if (text[i] == '}' && --depth < 0 && interpolated) return i;
        _code[i] = text.codeUnitAt(i);
        i++;
      }
    }
    return i;
  }

  int _skipBlockComment(int i) {
    var depth = 0;
    while (i < text.length) {
      if (text.startsWith('/*', i)) {
        depth++;
        i += 2;
      } else if (text.startsWith('*/', i)) {
        i += 2;
        if (--depth == 0) return i;
      } else {
        i++;
      }
    }
    return i;
  }

  int _readString(int start) {
    final quote = text.startsWith(text[start] * 3, start)
        ? text[start] * 3
        : text[start];
    final raw = RegExp(r'(^|\W)r$').hasMatch(text.substring(0, start));
    final content = StringBuffer();
    _code[start] = text.codeUnitAt(start);
    var i = start + quote.length;
    while (i < text.length && !text.startsWith(quote, i)) {
      if (!raw && text[i] == r'\') {
        i += 2;
      } else if (!raw && text.startsWith(r'${', i)) {
        i = _readCode(i + 2, interpolated: true) + 1;
      } else if (!raw && text[i] == r'$') {
        i += RegExp(r'\$\w*').matchAsPrefix(text, i)!.end - i;
      } else {
        content.write(text[i++]);
      }
    }
    literals.add((start: start, text: content.toString()));
    return i + quote.length;
  }
}

/// A file of translations.
class _Arb {
  _Arb(this.path) {
    final text = File(path).readAsStringSync();
    final json = jsonDecode(text) as Map<String, dynamic>;
    for (final MapEntry(:key, :value) in json.entries) {
      if (!key.startsWith('@')) messages[key] = value as String;
    }
    // Decoding keeps only the last of two equal keys.
    final seen = <String>{};
    var depth = 0;
    for (final token in RegExp(
      r'[{}]|"((?:[^"\\]|\\.)*)"(\s*:)?',
    ).allMatches(text)) {
      switch (token[0]) {
        case '{':
          depth++;
        case '}':
          depth--;
        case _ when depth == 1 && token[2] != null && !seen.add(token[1]!):
          duplicates.add(token[1]!);
      }
    }
  }

  final String path;
  final messages = <String, String>{};
  final duplicates = <String>[];
}

/// The names of what is filled in to [message], sorted. Inside a plural or a
/// select, only its variable and what its branches use.
List<String> _placeholders(String message) {
  final names = <String>{};
  void read(String text) {
    var start = 0;
    for (final part in _braces(text)) {
      start = part.indexOf(',');
      if (start < 0) {
        names.add(part.trim());
      } else {
        names.add(part.substring(0, start).trim());
        _braces(part).forEach(read);
      }
    }
  }

  read(message);
  return names.toList()..sort();
}

/// What is inside each outermost pair of braces.
Iterable<String> _braces(String text) sync* {
  var depth = 0;
  var start = 0;
  for (var i = 0; i < text.length; i++) {
    if (text[i] == '{' && depth++ == 0) start = i + 1;
    if (text[i] == '}' && --depth == 0) yield text.substring(start, i);
  }
}
