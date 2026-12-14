import 'dart:convert';

import '../generated/protocol.dart';
import 'agents/canonical.dart';
import 'agents/intake_vision/attributes.dart';
import 'challenge.dart';
import 'loss_search.dart';

/// Version of the rules below, shown with the notes.
const matchNotesVersion = 'match-notes/3';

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
/// them; the notes filter, rank and decide nothing (I2, I4). The search's
/// kind check ([seekerKinds], [itemKinds]) uses the same kind words.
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
            if (c.trim().isNotEmpty &&
                !_vagueKinds.contains(c.trim().toLowerCase()))
              c.trim(),
        ];
        notes.add(
          recorded.isEmpty
              ? note(MatchOutcome.notOnRecord)
              : note(
                  recorded.any(
                        (c) => _sameKind(value, c) || _relatedKinds(value, c),
                      )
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

/// Everything a loss report said, set against [record]: the details the
/// seeker filled in, then what their own words say beyond them.
List<MatchNote> reportNotes(
  String words,
  List<LossField> fields,
  ItemRecord record, {
  DateTime? lostAt,
}) => [
  ...compareFields(fields, record, lostAt: lostAt),
  ...compareText(
    words,
    record,
    skip: {
      for (final f in fields)
        if (f.value.trim().isNotEmpty) f.field,
    },
  ),
];

/// What a seeker wrote in their own words, set against [record] by the same
/// word rules as [compareFields]: the kind of item, its colours, maker and
/// material, where they lost it, and each mark they describe. Most seekers
/// write a sentence and fill in no details. [skip] are the details they did
/// fill in, which [compareFields] covers.
///
/// The sentence up to "with" or "It has" names the item ("grey ASUS
/// laptop"); each piece after it is a mark ("a red Beats sticker"). A mark
/// nothing on record shares a word with is "not on record": staff check it
/// on the item.
List<MatchNote> compareText(
  String words,
  ItemRecord record, {
  Set<LossFieldType> skip = const {},
}) {
  if (_words(withoutOpening(words)).isEmpty) return const [];
  final (text, places) = _placesOut(withoutOpening(words));
  final item = record.canonical;
  final notes = <MatchNote>[];
  MatchNote Function(MatchOutcome, [String?]) noteOn(
    LossFieldType field,
    String said,
  ) =>
      (outcome, [onRecord]) => MatchNote(
        field: field.name,
        said: said,
        sure: true,
        outcome: outcome,
        onRecord: onRecord,
      );

  if (places.isNotEmpty && !skip.contains(LossFieldType.place)) {
    final said = places.join('; ');
    notes.add(
      _compareWords(
        said,
        item.place,
        noteOn(LossFieldType.place, said),
        ignore: _placeWords,
      ),
    );
  }

  final head = text.split(_headEnd).first;
  final tail = [
    for (final p in text.substring(head.length).split(_pieceBreak))
      if (_words(p).isNotEmpty) p.trim(),
  ];
  // A mark says what is on the item, not only which part ("red cover"):
  // a piece with only a colour and a part says the item's colour.
  final marks = [
    for (final p in tail)
      if (_content(
        p,
      ).difference(_colourWords).difference(_partWords).isNotEmpty)
        p,
  ];
  final colourText = [
    head,
    for (final p in tail)
      if (!marks.contains(p)) p,
  ].join(' ');
  final details = record.details.isEmpty
      ? [...item.features, ...item.text, ...item.contents]
      : record.details;
  final names = _makerWords(head, brand: item.brand);
  final kinds = _kindsIn(head, names);

  if (!skip.contains(LossFieldType.category) && kinds.isNotEmpty) {
    final recorded = [
      for (final c in item.category)
        if (c.trim().isNotEmpty &&
            !_vagueKinds.contains(c.trim().toLowerCase()))
          c.trim(),
    ];
    final onRecord = {
      for (final c in recorded) ..._kindsIn(c, const {}).map(_kindOf),
    };
    final note = noteOn(LossFieldType.category, kinds.toSet().join(', '));
    notes.add(
      onRecord.isEmpty
          ? note(MatchOutcome.notOnRecord)
          : note(
              kinds.any((w) => onRecord.any((k) => _related(_kindOf(w), k)))
                  ? MatchOutcome.agrees
                  : MatchOutcome.differs,
              recorded.toSet().join(', '),
            ),
    );
  }

  if (!skip.contains(LossFieldType.colour)) {
    final said = [
      for (final w in _tokens(colourText))
        if (_colourWords.contains(w)) w,
    ];
    if (said.isNotEmpty) {
      final note = noteOn(LossFieldType.colour, said.toSet().join(', '));
      notes.add(
        item.colours.isEmpty
            ? note(MatchOutcome.notOnRecord)
            : note(
                _sameColour(said.join(' '), item.colours.join(' '))
                    ? MatchOutcome.agrees
                    : MatchOutcome.differs,
                item.colours.join(', '),
              ),
      );
    }
  }

  if (!skip.contains(LossFieldType.brand)) {
    notes.addAll(
      _named(
        LossFieldType.brand,
        head,
        item.brand,
        _brands,
        noteOn,
        aliases: _makers,
      ),
    );
  }
  if (!skip.contains(LossFieldType.material)) {
    notes.addAll(
      _named(
        LossFieldType.material,
        head,
        item.material,
        _materials,
        noteOn,
        aliases: const {'aluminum': 'aluminium'},
      ),
    );
  }

  if (!skip.contains(LossFieldType.marks)) {
    // What the item's name says beyond its kind ("a French book by Michel
    // Onfray") counts only when the record has it.
    final more = _content(head)
        .difference(_colourWords)
        .difference(_materials)
        .difference({for (final n in names) _stem(n), ..._makers.keys})
        .where((w) => !_kindWords.containsKey(w));
    final ignore = {..._colourWords, ..._partWords};
    if (more.isNotEmpty) {
      final note = _compareMark(
        head.trim(),
        details,
        true,
        ignore: {...ignore, for (final n in names) _stem(n)},
      );
      if (note.outcome == MatchOutcome.agrees) notes.add(note);
    }
    for (final p in marks) {
      notes.add(_compareMark(p, details, true, ignore: ignore));
    }
  }
  return notes;
}

/// A maker or material the seeker named in [head]: the one on record,
/// another one staff would know of, or one with nothing on record.
List<MatchNote> _named(
  LossFieldType field,
  String head,
  String? recorded,
  Set<String> known,
  MatchNote Function(MatchOutcome, [String?]) Function(LossFieldType, String)
  noteOn, {
  Map<String, String> aliases = const {},
}) {
  String norm(String w) => aliases[w] ?? w;
  final said = _tokens(head).map(norm).toSet();
  final onRecord = recorded?.trim() ?? '';
  // "stainless steel" has "steel"; "Hydro Flask" is not any flask.
  final mine = {
    for (final w in _tokens(onRecord).map(norm))
      if (w.length >= 3 &&
          !_stopWords.contains(w) &&
          !_kindWords.containsKey(_stem(w)))
        w,
  };
  if (mine.any(said.contains)) {
    return [noteOn(field, onRecord)(MatchOutcome.agrees, onRecord)];
  }
  final others = [
    for (final k in known)
      if (k.split(' ').every(said.contains)) k,
  ];
  if (others.isEmpty) return const [];
  final note = noteOn(field, others.join(', '));
  return [
    onRecord.isEmpty
        ? note(MatchOutcome.notOnRecord)
        : note(MatchOutcome.differs, onRecord),
  ];
}

final _colourWords = _colourFamilies.keys.toSet();

/// Parts of an item. Two marks on the same part ("red cover", "worn
/// cover corners") are not the same mark.
final _partWords = {
  for (final w in [
    'cover',
    'lid',
    'base',
    'strap',
    'pocket',
    'handle',
    'zip',
    'zipper',
    'sole',
    'insole',
    'heel',
    'collar',
    'lining',
    'tongue',
    'lace',
    'corner',
    'edge',
    'sleeve',
    'pouch',
    'spine',
    'page',
  ])
    _stem(w),
};

/// What a record says when nobody could tell what the item is: nothing to
/// compare a kind with.
const _vagueKinds = {
  'other',
  'unidentified item',
  'unidentified object',
  'unknown',
  'unknown item',
  'item',
  'object',
};

// Where the item's name ends and its marks begin.
final _headEnd = RegExp(
  r"\.(?:\s|$)|[!?;]|\bwith\b|\bit\s+has\b|\bthere(?:'s|\s+is)\b"
  r"|\bit\s+says\b",
  caseSensitive: false,
);

/// Words of [piece] that could say something about an item: not where on
/// it, and not what people say around one ("left", "pretty", "just").
Set<String> _content(String piece) =>
    _words(piece).difference(_positionWords).difference(_filler);

/// The kind families a seeker is sure they lost, for the search's kind
/// check ([differentKind]): from the category they filled in, if they are
/// sure of it, otherwise from what their own words call the item ("brown
/// leather shoes, size 9"). Empty when they named no kind or are not sure
/// of it, and then nothing is checked.
Set<String> seekerKinds(String words, List<LossField> fields) {
  final category = [
    for (final f in fields)
      if (f.field == LossFieldType.category && f.value.trim().isNotEmpty) f,
  ];
  if (category.isNotEmpty) {
    return category.every((f) => f.sure)
        ? kindFamilies([for (final f in category) f.value])
        : const {};
  }
  final (text, _) = _placesOut(withoutOpening(words));
  final head = text.split(_headEnd).first;
  return _familiesOf(_namedKinds(head, _makerWords(head)));
}

/// The kind families of a found item, from the desk's category [tap] and
/// what vision called it in its sealed [attributes]. Both count, so one
/// wrong label cannot hide the item from its owner.
Set<String> itemKinds({required String tap, String? attributes}) {
  var vision = const <String>[];
  if (attributes != null) {
    try {
      vision = VisionAttributes.fromModel(
        jsonDecode(attributes) as Map<String, dynamic>,
        frameCount: 0,
      ).category;
    } catch (_) {
      // Attributes from before intake-vision v2: the tap alone.
    }
  }
  return kindFamilies([tap, ...vision]);
}

/// The kind families [names] name. A vague name ("Other") names none.
Set<String> kindFamilies(Iterable<String> names) => {
  for (final n in names)
    if (n.trim().isNotEmpty && !_vagueKinds.contains(n.trim().toLowerCase()))
      ..._familiesOf(_namedKinds(n, const {})),
};

Set<String> _familiesOf(Iterable<String> kinds) => {
  for (final k in kinds) ...(_kindFamilies[_kindOf(k)] ?? {_kindOf(k)}),
};

/// Two names of an item name related kinds: one is the broader kind of the
/// other ("shoes" and "Clothing"), never two of one family ("duffel bag"
/// and "backpack").
bool _relatedKinds(String a, String b) {
  final x = _kindsIn(a, const {}).map(_kindOf);
  final y = _kindsIn(b, const {}).map(_kindOf);
  return x.any((k) => y.any((v) => _related(k, v)));
}

/// Which families each kind is in, for the kind check. Kinds an owner
/// could honestly mix up share a family: a duffel for a backpack, a thermos
/// for a bottle, a raincoat for an umbrella, a bracelet for a watch, a
/// lanyard for keys, an ID for the wallet it is in. A kind not listed is a
/// family of its own. Change it only with bin/eval_match.dart and the
/// owner kind test: no owner's item may fall to the check.
const _kindFamilies = <String, Set<String>>{
  'bag': {'bag'},
  'backpack': {'bag'},
  'duffel': {'bag'},
  'tote': {'bag'},
  'handbag': {'bag'},
  'wallet': {'bag', 'documents'},
  'electronics': {'electronics'},
  'laptop': {'electronics'},
  'phone': {'electronics'},
  'tablet': {'electronics'},
  'earbuds': {'electronics'},
  'headphones': {'electronics'},
  'camera': {'electronics'},
  'charger': {'electronics'},
  'calculator': {'electronics'},
  'watch': {'electronics', 'jewelry'},
  'jewelry': {'jewelry'},
  'ring': {'jewelry'},
  'necklace': {'jewelry'},
  'bracelet': {'jewelry'},
  'earring': {'jewelry'},
  'clothing': {'clothing'},
  'shoe': {'clothing'},
  'jacket': {'clothing'},
  'sweater': {'clothing'},
  'shirt': {'clothing'},
  'hat': {'clothing'},
  'scarf': {'clothing'},
  'gloves': {'clothing'},
  'umbrella': {'clothing'},
  'keys': {'keys'},
  'lanyard': {'keys', 'documents'},
  'documents': {'documents'},
  'id': {'documents'},
  'book': {'documents'},
  'bottle': {'drinkware'},
  'flask': {'drinkware'},
  'cup': {'drinkware'},
};

/// [text] without the places it names ("at the Marino gym", never "in the
/// corner"), and those places.
(String, List<String>) _placesOut(String text) {
  final places = [
    for (final m in _where.allMatches(text))
      if (m[1]!.trim() case final place
          when place.isNotEmpty &&
              !_notPlaces.contains(_stem(place.split(' ').first.toLowerCase())))
        (m, place),
  ];
  var rest = text;
  for (final (m, _) in places.reversed) {
    rest = rest.replaceRange(m.start, m.end, ' ');
  }
  return (rest, [for (final (_, p) in places) p]);
}

/// The words of makers [head] names: a maker's name is not a kind of item
/// ("Hydro Flask", "Totes"). [brand] is the record's own.
Set<String> _makerWords(String head, {String? brand}) {
  final tokens = _tokens(head).toSet();
  return {
    for (final b in [..._brands, ?brand?.toLowerCase()])
      if (_tokens(b) case final t when t.isNotEmpty && t.every(tokens.contains))
        ...t,
  };
}

/// Every kind of item [text] names, as written, leaving out maker [names]:
/// "laptop bag" names a laptop and a bag. The kind check takes them all,
/// so it never drops an item for a word it took the wrong way.
List<String> _namedKinds(String text, Set<String> names) => [
  for (final w in _tokens(text))
    if (!names.contains(w) && _kindWords.containsKey(_stem(w))) w,
];

/// The kinds of item [text] names, as written, leaving out maker [names]:
/// the narrow ones when it names both ("duffel bag" is a duffel).
List<String> _kindsIn(String text, Set<String> names) {
  final named = _namedKinds(text, names);
  final narrow = [
    for (final w in named)
      if (!_broader.containsValue(_kindOf(w))) w,
  ];
  return narrow.isEmpty ? named : narrow;
}

/// Lower-case words of [text], kept whole (no stemming), for names.
List<String> _tokens(String text) => [
  for (final w in text.toLowerCase().split(RegExp(r'[^a-z0-9]+')))
    if (w.isNotEmpty) w,
];

String _kindOf(String word) => _kindWords[_stem(word)] ?? _stem(word);

/// The same kind, or one the broader kind of the other ("bag", "backpack").
bool _related(String a, String b) =>
    a == b || _broader[a] == b || _broader[b] == a;

// "at the Marino gym", "in Snell library", up to a comma or a time; not
// "the inside collar", a part of it.
final _where = RegExp(
  r"(?<!\bthe\s)\b(?:at|in|near|outside|inside)\s+(?:the\s+)?"
  r"(?!(?:a|an|my|its|his|her|their|our|one|some)\b)"
  r"([a-z0-9][a-z0-9'’ -]*?)"
  r"(?=\s+(?:on|last|this|yesterday|today|around|about|when|while|after|before)\b|[,.;!?]|$)",
  caseSensitive: false,
);

// Where a sentence moves on to another thing about the item.
final _pieceBreak = RegExp(
  r"[,.;!?]|\b(?:and|plus)\s+(?=(?:a|an|the|it|its|my|some|one)\b)"
  r"|\bwith\b|\bit\s+has\b|\bthere(?:'s|\s+is)\b",
  caseSensitive: false,
);

/// After "in" or "at", a part of the item or how it is, not a place.
final _notPlaces = {
  for (final w in [
    ..._positionWords,
    'corner',
    'lid',
    'base',
    'cover',
    'strap',
    'pocket',
    'handle',
    'zip',
    'zipper',
    'sole',
    'heel',
    'case',
    'box',
    'sleeve',
    'pouch',
    'condition',
    'colour',
    'color',
    'good',
    'bad',
    'great',
    'perfect',
    'shape',
    'pair',
    ..._colourFamilies.keys,
  ])
    _stem(w),
  ..._partWords,
};

/// What people write around an item, not about it.
final _filler = {
  for (final w in [
    'left',
    'lost',
    'dropped',
    'forgot',
    'misplaced',
    'found',
    'pretty',
    'really',
    'quite',
    'just',
    'only',
    'kind',
    'sort',
    'thing',
    'stuff',
    'somewhere',
    // How sure they are, not what the item is: "probably in the gym".
    'probably',
    'maybe',
    'perhaps',
    'possibly',
    'likely',
    'think',
    'guess',
    'pair',
    'dark',
    'light',
    'bright',
    'pale',
    'please',
    'anyone',
    'seen',
    'thank',
    'thanks',
    'hello',
  ])
    _stem(w),
};

/// Kinds of item, by the words people and records use for them.
final _kindWords = {
  for (final e in const {
    'backpack': 'backpack', 'rucksack': 'backpack', 'knapsack': 'backpack',
    'bookbag': 'backpack', 'duffel': 'duffel', 'duffle': 'duffel',
    'tote': 'tote', 'handbag': 'handbag', 'satchel': 'handbag',
    'wallet': 'wallet', 'purse': 'wallet', 'cardholder': 'wallet',
    'laptop': 'laptop', 'macbook': 'laptop', 'chromebook': 'laptop',
    'phone': 'phone', 'iphone': 'phone', 'smartphone': 'phone',
    'tablet': 'tablet', 'ipad': 'tablet', 'kindle': 'tablet',
    'earbud': 'earbuds', 'airpod': 'earbuds', 'earphone': 'earbuds',
    'headphone': 'headphones', 'headset': 'headphones',
    'camera': 'camera', 'dslr': 'camera', 'charger': 'charger',
    'calculator': 'calculator', 'watch': 'watch', 'smartwatch': 'watch',
    'key': 'keys', 'keyring': 'keys', 'keychain': 'keys', 'fob': 'keys',
    'lanyard': 'lanyard', 'bottle': 'bottle', 'flask': 'flask',
    'thermos': 'flask', 'cup': 'cup', 'mug': 'cup', 'tumbler': 'cup',
    'book': 'book', 'paperback': 'book', 'hardcover': 'book',
    'novel': 'book', 'textbook': 'book', 'notebook': 'book',
    'shoe': 'shoe', 'sneaker': 'shoe', 'trainer': 'shoe', 'boot': 'shoe',
    'sandal': 'shoe', 'slipper': 'shoe', 'loafer': 'shoe',
    'jacket': 'jacket', 'coat': 'jacket', 'parka': 'jacket',
    'raincoat': 'jacket', 'windbreaker': 'jacket', 'hoodie': 'sweater',
    'sweater': 'sweater', 'sweatshirt': 'sweater', 'jumper': 'sweater',
    'cardigan': 'sweater', 'shirt': 'shirt', 'jersey': 'shirt',
    'hat': 'hat', 'cap': 'hat', 'beanie': 'hat', 'scarf': 'scarf',
    'glove': 'gloves', 'mitten': 'gloves', 'glasses': 'glasses',
    'sunglasses': 'glasses', 'spectacles': 'glasses', 'umbrella': 'umbrella',
    'ring': 'ring', 'necklace': 'necklace', 'bracelet': 'bracelet',
    'earring': 'earring', 'passport': 'id', 'license': 'id', 'licence': 'id',
    // The desk's broader categories.
    'bag': 'bag', 'electronics': 'electronics', 'clothing': 'clothing',
    'clothes': 'clothing', 'jewelry': 'jewelry', 'jewellery': 'jewelry',
    'documents': 'documents',
  }.entries)
    _stem(e.key): e.value,
};

/// The broader kind a kind is one of.
const _broader = {
  'backpack': 'bag',
  'duffel': 'bag',
  'tote': 'bag',
  'handbag': 'bag',
  'laptop': 'electronics',
  'phone': 'electronics',
  'tablet': 'electronics',
  'earbuds': 'electronics',
  'headphones': 'electronics',
  'camera': 'electronics',
  'charger': 'electronics',
  'calculator': 'electronics',
  'watch': 'electronics',
  'shoe': 'clothing',
  'jacket': 'clothing',
  'sweater': 'clothing',
  'shirt': 'clothing',
  'hat': 'clothing',
  'scarf': 'clothing',
  'gloves': 'clothing',
  'ring': 'jewelry',
  'necklace': 'jewelry',
  'bracelet': 'jewelry',
  'earring': 'jewelry',
  'id': 'documents',
};

/// Makers staff would know, so a seeker naming another one shows.
const _brands = {
  'apple',
  'samsung',
  'google',
  'dell',
  'lenovo',
  'asus',
  'acer',
  'hp',
  'microsoft',
  'sony',
  'bose',
  'beats',
  'jbl',
  'sennheiser',
  'anker',
  'logitech',
  'canon',
  'nikon',
  'fujifilm',
  'gopro',
  'fitbit',
  'garmin',
  'casio',
  'timex',
  'fossil',
  'nike',
  'adidas',
  'puma',
  'umbro',
  'reebok',
  'converse',
  'vans',
  'skechers',
  'asics',
  'new balance',
  'timberland',
  'columbia',
  'patagonia',
  'north face',
  'jansport',
  'herschel',
  'samsonite',
  'osprey',
  'yeti',
  'stanley',
  'hydro flask',
  'contigo',
  'starbucks',
  'ray ban',
  'oakley',
  'warby parker',
  'gucci',
  'prada',
  'coach',
  'lululemon',
  'uniqlo',
  'champion',
  'under armour',
  'moleskine',
  'toyota',
  'honda',
  'ford',
  'tesla',
  'nissan',
  'trailmark',
  'olympikus',
  'totes',
};

/// Materials staff would know.
// Weaves (knit, mesh) are left out: photos can't tell one fabric's from
// another's.
const _materials = {
  'leather',
  'canvas',
  'plastic',
  'metal',
  'steel',
  'aluminium',
  'ceramic',
  'glass',
  'cotton',
  'wool',
  'nylon',
  'polyester',
  'denim',
  'rubber',
  'suede',
  'silicone',
  'wood',
  'wooden',
  'paper',
  'velvet',
  'silk',
};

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
MatchNote _compareMark(
  String piece,
  List<String> details,
  bool sure, {
  Set<String> ignore = const {},
}) {
  final said = _words(piece).difference(_positionWords).difference(ignore);
  String? best;
  var most = 0;
  for (final d in details) {
    final words = _words(d).difference(_positionWords).difference(ignore);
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
