/// Keeps [text], such as an email, left-to-right inside an Arabic sentence.
String ltrIsolate(String text) => '\u2066$text\u2069';

/// What to call someone: the first word of [fullName], or two when the first
/// is not a name by itself, as in "Abd Allah" or "Abu Bakr".
String? firstNameOf(String? fullName) {
  final words = (fullName ?? '').trim().split(RegExp(r'\s+'));
  if (words.first.isEmpty) return null;
  final compound =
      words.length > 1 && _incomplete.contains(words.first.toLowerCase());
  return compound ? '${words[0]} ${words[1]}' : words.first;
}

const _incomplete = {
  'عبد',
  'أبو',
  'ابو',
  'أم',
  'ام',
  'abd',
  'abdul',
  'abdel',
  'abu',
  'umm',
};
