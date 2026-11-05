import 'dart:convert';

import '../generated/protocol.dart';
import 'agents/canonical.dart';
import 'agents/intake_vision/attributes.dart';
import 'challenge.dart';

/// Version of the rules below, shown with the notes.
const matchNotesVersion = 'match-notes/1';

/// What a found item's record says, as match notes compare it: the shared
/// canonical form plus every sealed detail, labelled as staff see them.
class ItemRecord {
  const ItemRecord(this.canonical, this.details, {required this.foundAt});

  final Canonical canonical;

  /// Every sealed detail a mark is compared with: vision's, the finder's
  /// note, the contents photo and what staff added.
  final List<String> details;

  /// When the item was handed in.
  final DateTime foundAt;
}

/// The record of a found item from its sealed [attributes] (vision JSON),
/// the finder's category [tap], where it was found and when, what the
/// finder photographed inside and what staff [added].
ItemRecord itemRecord({
  required String tap,
  required String location,
  required DateTime foundAt,
  String? attributes,
  List<String> contentsInside = const [],
  List<AddedDetail> added = const [],
}) {
  Canonical canonical;
  try {
    canonical = attributes == null
        ? const Canonical()
        : VisionAttributes.fromModel(
            jsonDecode(attributes) as Map<String, dynamic>,
            frameCount: 0,
          ).toCanonical();
  } catch (_) {
    // Attributes from before intake-vision v2.
    canonical = const Canonical();
  }
  return ItemRecord(
    Canonical(
      category: [...canonical.category, tap],
      colours: canonical.colours,
      brand: canonical.brand,
      material: canonical.material,
      features: canonical.features,
      text: canonical.text,
      contents: canonical.contents,
      place: location,
    ),
    [
      for (final f in challengeFeatures(
        attributes: attributes,
        contentsInside: contentsInside,
        added: added,
      ))
        ...f.details,
    ],
    foundAt: foundAt,
  );
}

/// Sets what a seeker [said] against an item's [record], field by field,
/// by word match. No model and no score: each note says whether the words
/// agree, differ, or have nothing on record to compare with. Staff weigh
/// them; nothing here filters, ranks or decides (I2, I4).
///
/// A mark the photos don't show is "not on record", never "differs": it may
/// be on a side nobody photographed.
List<MatchNote> compareFields(
  List<LossField> said,
  ItemRecord record, {
  DateTime? lostAt,
}) {
  final item = record.canonical;
  final notes = <MatchNote>[];
  for (final f in said) {
    final value = f.value.trim();
    if (value.isEmpty) continue;
    MatchNote note(MatchOutcome outcome, [String? onRecord]) => MatchNote(
      field: f.field.name,
      said: value,
      sure: f.sure,
      outcome: outcome,
      onRecord: onRecord,
    );
    switch (f.field) {
      case LossFieldType.category:
        final recorded = [
          for (final c in item.category)
            if (c.trim().isNotEmpty) c.trim(),
        ];
        notes.add(
          recorded.isEmpty
              ? note(MatchOutcome.notOnRecord)
              : note(
                  recorded.any((c) => _sameKind(value, c))
                      ? MatchOutcome.agrees
                      : MatchOutcome.differs,
                  recorded.toSet().join(', '),
                ),
        );
      case LossFieldType.colour:
        notes.add(
          item.colours.isEmpty
              ? note(MatchOutcome.notOnRecord)
              : note(
                  _sameColour(value, item.colours.join(' '))
                      ? MatchOutcome.agrees
                      : MatchOutcome.differs,
                  item.colours.join(', '),
                ),
        );
      case LossFieldType.brand:
        notes.add(_compareWords(value, item.brand, note, aliases: _makers));
      case LossFieldType.material:
        notes.add(
          _compareWords(
            value,
            item.material,
            note,
            aliases: const {'aluminum': 'aluminium'},
          ),
        );
      case LossFieldType.place:
        notes.add(
          _compareWords(value, item.place, note, ignore: _placeWords),
        );
      case LossFieldType.marks:
        final details = record.details.isEmpty
            ? [...item.features, ...item.text, ...item.contents]
            : record.details;
        for (final piece in value.split(RegExp(r'[,;]|\band\b'))) {
          if (_words(piece).isEmpty) continue;
          notes.add(_compareMark(piece.trim(), details, f.sure));
        }
    }
  }
  if (lostAt != null) {
    // A day's slack: a seeker's "Tuesday" and a timestamp in UTC.
    final early = record.foundAt.isBefore(
      lostAt.subtract(const Duration(days: 1)),
    );
    notes.add(
      MatchNote(
        field: 'date',
        said: 'lost ${_day(lostAt)}',
        sure: true,
        outcome: early ? MatchOutcome.differs : MatchOutcome.agrees,
        onRecord: 'handed in ${_day(record.foundAt)}',
      ),
    );
  }
  return notes;
}

MatchNote _compareWords(
  String said,
  String? recorded,
  MatchNote Function(MatchOutcome, [String?]) note, {
  Map<String, String> aliases = const {},
  Set<String> ignore = const {},
}) {
  if (recorded == null || recorded.trim().isEmpty) {
    return note(MatchOutcome.notOnRecord);
  }
  Set<String> words(String s) => {
    for (final w in _words(s))
      if (!ignore.contains(w)) aliases[w] ?? w,
  };
  final a = words(said);
  final b = words(recorded);
  final shared = a.any((x) => b.any((y) => _sameWord(x, y)));
  return note(
    shared ? MatchOutcome.agrees : MatchOutcome.differs,
    recorded.trim(),
  );
}

/// One mark the seeker named, against the record's details: the detail
/// sharing most words with it. Words that only say where ("back", "left")
/// are not enough. A shared word with clashing colours ("red sticker",
/// "blue sticker") differs.
MatchNote _compareMark(String piece, List<String> details, bool sure) {
  final said = _words(piece).difference(_positionWords);
  String? best;
  var most = 0;
  for (final d in details) {
    final words = _words(d).difference(_positionWords);
    final shared = said.where((x) => words.any((y) => _sameWord(x, y)));
    if (shared.length > most) {
      most = shared.length;
      best = d;
    }
  }
  if (best == null) {
    return MatchNote(
      field: LossFieldType.marks.name,
      said: piece,
      sure: sure,
      outcome: MatchOutcome.notOnRecord,
    );
  }
  final mine = _families(piece);
  final theirs = _families(best);
  final clash =
      mine.isNotEmpty && theirs.isNotEmpty && mine.intersection(theirs).isEmpty;
  return MatchNote(
    field: LossFieldType.marks.name,
    said: piece,
    sure: sure,
    outcome: clash ? MatchOutcome.differs : MatchOutcome.agrees,
    onRecord: best,
  );
}

/// Two names of a kind of item agree when every word of one is in the
/// other: "rain jacket" and "jacket", "iPhone" and "Phone", but not
/// "pencil case" and "glasses case".
bool _sameKind(String a, String b) {
  final x = _words(a);
  final y = _words(b);
  if (x.isEmpty || y.isEmpty) return false;
  bool within(Set<String> p, Set<String> q) =>
      p.every((w) => q.any((v) => _sameWord(w, v)));
  return within(x, y) || within(y, x);
}

/// The same word, or one long word inside another ("iphone", "phone").
bool _sameWord(String a, String b) =>
    a == b ||
    (a.length >= 5 && b.length >= 5 && (a.contains(b) || b.contains(a)));

/// Colours agree by family: a seeker's "navy" is the record's "dark blue".
/// A colour the table doesn't know is compared by its words.
bool _sameColour(String a, String b) {
  final x = _families(a);
  final y = _families(b);
  if (x.isEmpty || y.isEmpty) {
    return _words(a).any((w) => _words(b).any((v) => _sameWord(w, v)));
  }
  return x.intersection(y).isNotEmpty;
}

/// The colour families [text] names.
Set<String> _families(String text) => {
  for (final w in _words(text)) ...?_colourFamilies[w],
};

const _colourFamilies = <String, Set<String>>{
  'black': {'black'},
  'white': {'white'},
  'cream': {'white'},
  'ivory': {'white'},
  'grey': {'grey'},
  'gray': {'grey'},
  'charcoal': {'grey'},
  'slate': {'grey'},
  'silver': {'silver'},
  'chrome': {'silver'},
  'blue': {'blue'},
  'navy': {'blue'},
  'cobalt': {'blue'},
  'denim': {'blue'},
  'turquoise': {'blue', 'green'},
  'teal': {'blue', 'green'},
  'green': {'green'},
  'olive': {'green'},
  'lime': {'green'},
  'mint': {'green'},
  'sage': {'green'},
  'red': {'red'},
  'maroon': {'red'},
  'burgundy': {'red'},
  'crimson': {'red'},
  'pink': {'pink'},
  'rose': {'pink'},
  'magenta': {'pink'},
  'purple': {'purple'},
  'violet': {'purple'},
  'lavender': {'purple'},
  'lilac': {'purple'},
  'yellow': {'yellow'},
  'mustard': {'yellow'},
  'orange': {'orange'},
  'brown': {'brown'},
  'tan': {'brown'},
  'beige': {'brown'},
  'khaki': {'brown', 'green'},
  'camel': {'brown'},
  'tortoiseshell': {'brown'},
  'tortoise': {'brown'},
  'gold': {'gold'},
  'golden': {'gold'},
  'brass': {'gold'},
  'clear': {'clear'},
  'transparent': {'clear'},
};

/// Product lines owners name instead of the maker.
const _makers = {
  'macbook': 'apple',
  'iphone': 'apple',
  'ipad': 'apple',
  'airpods': 'apple',
  'imac': 'apple',
  'galaxy': 'samsung',
  'pixel': 'google',
  'surface': 'microsoft',
  'thinkpad': 'lenovo',
};

/// Words that say where on an item, not what is there.
const _positionWords = {
  'back',
  'front',
  'left',
  'right',
  'top',
  'bottom',
  'side',
  'inside',
  'outside',
  'lower',
  'upper',
  'middle',
};

/// Words every second place name has.
const _placeWords = {
  'hall',
  'center',
  'centre',
  'room',
  'building',
  'floor',
  'street',
  'station',
  'entrance',
  'lobby',
  'campus',
};

const _stopWords = {
  'the',
  'and',
  'with',
  'has',
  'have',
  'had',
  'its',
  'my',
  'his',
  'her',
  'their',
  'near',
  'from',
  'into',
  'onto',
  'one',
  'two',
  'some',
  'very',
  'small',
  'big',
  'large',
  'little',
  'old',
  'new',
  'this',
  'that',
  'there',
  'was',
  'are',
  'for',
  'all',
  'also',
  'nothing',
  'something',
  'special',
  'coming',
  'think',
  'maybe',
};

/// Content words, lowercased and roughly stemmed: "frayed" and "fraying"
/// are both "fray".
Set<String> _words(String s) => {
  for (final w in s.toLowerCase().split(RegExp(r'[^a-z0-9]+')))
    if (w.length >= 3 && !_stopWords.contains(w)) _stem(w),
};

String _stem(String w) {
  // Not "string" or "ring".
  if (w.length > 6 && w.endsWith('ing')) return w.substring(0, w.length - 3);
  if (w.length > 4 && w.endsWith('ed')) return w.substring(0, w.length - 2);
  if (w.length > 3 && w.endsWith('s') && !w.endsWith('ss')) {
    return w.substring(0, w.length - 1);
  }
  return w;
}

String _day(DateTime d) => d.toUtc().toIso8601String().substring(0, 10);
