// Word search over a desk's inventory, the way a desk has always looked
// things up: every word typed must be in what is recorded about the item.
// "keys" finds "key", "#12" finds item 12. No AI: it works with Gemini down,
// and finds exactly what is written down.

/// The words of [query] an item must have, as [hasEveryWord] compares them.
List<String> searchWords(String query) => [
  for (final w in _words(query))
    if (!_ignored.contains(w)) w,
];

/// Whether [query] is an item number ("#12" or "12"): the desk wants that
/// item, not ones like it.
bool isItemNumber(String query) => RegExp(r'^#?\d+$').hasMatch(query.trim());

/// Whether [recorded] (everything written down about an item) has every
/// one of [words].
bool hasEveryWord(List<String> words, Iterable<String> recorded) {
  if (words.isEmpty) return false;
  final have = {for (final r in recorded) ..._words(r)};
  return words.every(have.contains);
}

/// Lower-case words, plurals made singular, so "Keys" and "key" agree.
Iterable<String> _words(String text) => RegExp(
  r'[a-z0-9]+',
).allMatches(text.toLowerCase()).map((m) => _singular(m[0]!));

String _singular(String w) {
  if (w.length <= 3 || !w.endsWith('s') || w.endsWith('ss')) return w;
  // glasses, boxes, watches, brushes
  if (RegExp(r'(?:ss|x|z|ch|sh)es$').hasMatch(w)) {
    return w.substring(0, w.length - 2);
  }
  return w.substring(0, w.length - 1);
}

// What people type around the item, never what sets one apart.
const _ignored = {'a', 'an', 'the', 'my', 'i', 'with', 'and', 'of', 'lost'};
