/// Text folding for search, so that what people type matches what is stored
/// even when the spelling differs in ways a reader would not notice.
library;

/// Combining marks: Latin accents, Arabic tashkeel (including the superscript
/// alef) and tatweel. Removed outright.
final RegExp _marks = RegExp('[\u0300-\u036F\u0640\u064B-\u065F\u0670]');

final RegExp _whitespace = RegExp(r'\s+');

/// Letters that fold to other letters. Keys are single UTF-16 code units and
/// already lower case.
final Map<int, String> _letters = {
  // Alef with hamza above, hamza below, madda, and alef wasla.
  for (final c in '\u0623\u0625\u0622\u0671'.codeUnits) c: '\u0627',
  0x0649: '\u064A', // alef maqsura -> ya
  0x0629: '\u0647', // ta marbuta -> ha
  0x0624: '\u0648', // waw with hamza -> waw
  0x0626: '\u064A', // ya with hamza -> ya
  // Arabic-Indic and Persian digits.
  for (var digit = 0; digit <= 9; digit++) ...{
    0x0660 + digit: '$digit',
    0x06F0 + digit: '$digit',
  },
  for (final MapEntry(key: base, value: accented) in _latin.entries)
    for (final c in accented.codeUnits) c: base,
};

const Map<String, String> _latin = {
  'a': 'àáâãäåāăą',
  'ae': 'æ',
  'c': 'çćĉċč',
  'd': 'ďđð',
  'e': 'èéêëēĕėęě',
  'g': 'ĝğġģ',
  'h': 'ĥħ',
  'i': 'ìíîïĩīĭįı',
  'j': 'ĵ',
  'k': 'ķ',
  'l': 'ĺļľŀł',
  'n': 'ñńņň',
  'o': 'òóôõöøōŏő',
  'oe': 'œ',
  'r': 'ŕŗř',
  's': 'śŝşšș',
  'ss': 'ß',
  't': 'ţťŧț',
  'th': 'þ',
  'u': 'ùúûüũūŭůűų',
  'w': 'ŵ',
  'y': 'ýÿŷ',
  'z': 'źżž',
};

/// Folds [input] to the form used for comparing text: lower case, trimmed,
/// single spaces, no accents or tashkeel, one shape per Arabic letter family,
/// and ASCII digits.
String foldForSearch(String input) {
  final bare = input.toLowerCase().replaceAll(_marks, '');
  final folded = StringBuffer();
  for (final unit in bare.codeUnits) {
    final replacement = _letters[unit];
    if (replacement == null) {
      folded.writeCharCode(unit);
    } else {
      folded.write(replacement);
    }
  }
  return folded.toString().replaceAll(_whitespace, ' ').trim();
}

/// Whether every word of [query] occurs somewhere in [haystack], in any order,
/// after folding both. An empty query matches everything.
bool matchesSearch(String haystack, String query) {
  final foldedQuery = foldForSearch(query);
  if (foldedQuery.isEmpty) return true;
  final foldedHaystack = foldForSearch(haystack);
  return foldedQuery.split(' ').every(foldedHaystack.contains);
}
