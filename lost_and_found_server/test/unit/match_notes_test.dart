import 'dart:convert';
import 'dart:io';

import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/services/agents/canonical.dart';
import 'package:lost_and_found_server/src/services/challenge.dart';
import 'package:lost_and_found_server/src/services/match_eval.dart';
import 'package:lost_and_found_server/src/services/match_notes.dart';
import 'package:test/test.dart';

/// Match notes: what a seeker said, set against an item's record by word
/// match, for staff. Never a score, never a filter.
void main() {
  final foundAt = DateTime.utc(2026, 10, 1);
  List<LossField> fields(Map<LossFieldType, String> m, {bool sure = true}) => [
    for (final e in m.entries)
      LossField(field: e.key, value: e.value, sure: sure),
  ];
  MatchOutcome outcomeOf(List<MatchNote> notes, LossFieldType field) =>
      notes.singleWhere((n) => n.field == field.name).outcome;

  group('the 12 match pairs', () {
    late List<EvalPair> pairs;
    setUpAll(() {
      pairs = EvalPair.listFromJson(
        File('test/fixtures/match_pairs.json').readAsStringSync(),
      );
    });
    ItemRecord recordOf(EvalPair p) =>
        ItemRecord(p.found, p.found.features, foundAt: foundAt);

    test("nothing an owner says about their own item differs", () {
      for (final p in pairs) {
        for (final n in compareFields(fields(p.report), recordOf(p))) {
          expect(
            n.outcome,
            isNot(MatchOutcome.differs),
            reason: '${p.name}: ${n.field} "${n.said}" vs "${n.onRecord}"',
          );
        }
      }
    });

    test('every mark an owner names is found on the record', () {
      for (final p in pairs) {
        final marks = [
          for (final n in compareFields(fields(p.report), recordOf(p)))
            if (n.field == 'marks') n,
        ];
        if (p.found.features.isEmpty) continue;
        expect(marks, isNotEmpty, reason: p.name);
        for (final n in marks) {
          expect(
            n.outcome,
            MatchOutcome.agrees,
            reason: '${p.name}: ${n.said}',
          );
        }
      }
    });

    test('a wrong value never agrees', () {
      for (final p in pairs) {
        for (final n in compareFields(fields(p.wrong), recordOf(p))) {
          expect(
            n.outcome,
            isNot(MatchOutcome.agrees),
            reason: '${p.name}: ${n.field} "${n.said}" vs "${n.onRecord}"',
          );
        }
      }
    });

    test('one field corrupted shows as that field, the rest agree', () {
      for (final p in pairs) {
        for (final field in [
          LossFieldType.category,
          LossFieldType.colour,
          LossFieldType.material,
          LossFieldType.place,
        ]) {
          final said = {...p.report, field: p.wrong[field]!};
          final notes = compareFields(fields(said), recordOf(p));
          expect(outcomeOf(notes, field), MatchOutcome.differs, reason: p.name);
          for (final n in notes) {
            if (n.field == field.name) continue;
            expect(n.outcome, isNot(MatchOutcome.differs), reason: p.name);
          }
        }
      }
    });
  });

  ItemRecord backpack({List<String>? details}) => ItemRecord(
    const Canonical(
      category: ['backpack', 'Bag/Backpack'],
      colours: ['navy'],
      brand: 'The North Face',
      material: 'nylon',
      features: ['sticker faded concert sticker, lower back panel'],
      place: 'Snell Library',
    ),
    details ?? ['sticker: faded concert sticker, lower back panel'],
    foundAt: foundAt,
  );

  test('colours agree by family, not by a shared word', () {
    final record = backpack();
    String colour(String said) => outcomeOf(
      compareFields(fields({LossFieldType.colour: said}), record),
      LossFieldType.colour,
    ).name;
    expect(colour('dark blue'), 'agrees');
    expect(colour('Navy'), 'agrees');
    expect(colour('dark green'), 'differs');
    expect(colour('black'), 'differs');
  });

  test('a mark shares more than where it is', () {
    final record = backpack(
      details: [
        'sticker: blue star sticker on the back',
        'damage: scratch on the left side',
      ],
    );
    List<MatchNote> marks(String said) =>
        compareFields(fields({LossFieldType.marks: said}), record);
    expect(marks('a pin on the back').single.outcome, MatchOutcome.notOnRecord);
    expect(marks('star sticker').single.outcome, MatchOutcome.agrees);
    expect(
      marks('red star sticker').single.outcome,
      MatchOutcome.differs,
      reason: 'the colours clash',
    );
    expect(
      marks('scratched on the side, a keyring').map((n) => n.outcome),
      [MatchOutcome.agrees, MatchOutcome.notOnRecord],
      reason: 'one note for each mark, and a missing one never differs',
    );
  });

  test('nothing on record to compare with is said so', () {
    final record = ItemRecord(
      const Canonical(category: ['Keys']),
      const [],
      foundAt: foundAt,
    );
    final notes = compareFields(
      fields({
        LossFieldType.brand: 'Toyota',
        LossFieldType.colour: 'silver',
        LossFieldType.material: 'metal',
        LossFieldType.place: 'gym',
      }),
      record,
    );
    expect(notes.map((n) => n.outcome).toSet(), {MatchOutcome.notOnRecord});
    expect(notes.map((n) => n.onRecord).toSet(), {null});
  });

  test('a product line agrees with its maker', () {
    final record = ItemRecord(
      const Canonical(brand: 'Apple'),
      const [],
      foundAt: foundAt,
    );
    expect(
      outcomeOf(
        compareFields(fields({LossFieldType.brand: 'MacBook'}), record),
        LossFieldType.brand,
      ),
      MatchOutcome.agrees,
    );
  });

  test('an item handed in before it was lost differs', () {
    final record = backpack();
    MatchNote date(DateTime lostAt) =>
        compareFields(const [], record, lostAt: lostAt).single;
    expect(date(DateTime.utc(2026, 9, 28)).outcome, MatchOutcome.agrees);
    expect(
      date(DateTime.utc(2026, 10, 1, 23)).outcome,
      MatchOutcome.agrees,
      reason: 'a day of slack for time zones',
    );
    final early = date(DateTime.utc(2026, 10, 5));
    expect(early.outcome, MatchOutcome.differs);
    expect(early.onRecord, 'handed in 2026-10-01');
    expect(compareFields(const [], record), isEmpty);
  });

  test("a seeker's not-sure detail keeps its label", () {
    final notes = compareFields(
      fields({LossFieldType.colour: 'black'}, sure: false),
      backpack(),
    );
    expect(notes.single.sure, isFalse);
    expect(notes.single.outcome, MatchOutcome.differs);
  });

  test('the record includes the finder tap, staff details and contents', () {
    final record = itemRecord(
      tap: 'Bag/Backpack',
      location: 'Snell Library',
      foundAt: foundAt,
      attributes: jsonEncode({
        'category': ['backpack'],
        'colours': [
          {'name': 'navy', 'visibility': 'clear'},
        ],
        'distinguishing': [
          {
            'kind': 'marking',
            'feature': 'sticker',
            'detail': 'faded concert sticker',
            'visibility': 'clear',
          },
        ],
      }),
      contentsInside: ['black phone charger'],
      added: [
        AddedDetail(QuestionKind.attachment, 'green carabiner', 'staff, a@b'),
      ],
    );
    expect(record.canonical.category, ['backpack', 'Bag/Backpack']);
    expect(record.canonical.place, 'Snell Library');
    final notes = compareFields(
      fields({
        LossFieldType.category: 'bag',
        LossFieldType.marks: 'carabiner, phone charger inside',
      }),
      record,
    );
    expect(notes.map((n) => n.outcome).toSet(), {MatchOutcome.agrees});
    expect(notes.map((n) => n.onRecord), contains('green carabiner'));
  });

  test('old attributes the parser refuses still give notes', () {
    final record = itemRecord(
      tap: 'Keys',
      location: 'Gym',
      foundAt: foundAt,
      attributes: '{"colours": "not a list"}',
    );
    final notes = compareFields(
      fields({LossFieldType.category: 'keys', LossFieldType.colour: 'red'}),
      record,
    );
    expect(outcomeOf(notes, LossFieldType.category), MatchOutcome.agrees);
    expect(outcomeOf(notes, LossFieldType.colour), MatchOutcome.notOnRecord);
  });

  group('what seekers write in their own words', () {
    late List<EvalPair> pairs;
    setUpAll(() {
      pairs = EvalPair.listFromJson(
        File('test/fixtures/match_pairs.json').readAsStringSync(),
      );
    });
    ItemRecord recordOf(EvalPair p) =>
        ItemRecord(p.found, p.found.features, foundAt: foundAt);
    String sentence(Map<LossFieldType, String> r) =>
        'I lost my ${r[LossFieldType.colour]} ${r[LossFieldType.brand]} '
        '${r[LossFieldType.material]} ${r[LossFieldType.category]} at '
        '${r[LossFieldType.place]}. It has ${r[LossFieldType.marks]}.';
    MatchNote? noteOn(List<MatchNote> notes, LossFieldType field) =>
        notes.where((n) => n.field == field.name).firstOrNull;

    test('nothing an owner writes about their own item differs', () {
      for (final p in pairs) {
        for (final n in compareText(sentence(p.report), recordOf(p))) {
          expect(
            n.outcome,
            isNot(MatchOutcome.differs),
            reason: '${p.name}: ${n.field} "${n.said}" vs "${n.onRecord}"',
          );
        }
      }
    });

    test('the kind, colour and place an owner writes are found', () {
      for (final p in pairs) {
        final notes = compareText(sentence(p.report), recordOf(p));
        for (final field in [
          LossFieldType.category,
          LossFieldType.colour,
          LossFieldType.place,
        ]) {
          expect(
            noteOn(notes, field)?.outcome,
            MatchOutcome.agrees,
            reason: '${p.name}: ${field.name}',
          );
        }
      }
    });

    test('a wrong colour or place differs, and no wrong kind or maker '
        'agrees', () {
      var kinds = 0;
      for (final p in pairs) {
        final notes = compareText(sentence(p.wrong), recordOf(p));
        expect(
          noteOn(notes, LossFieldType.colour)?.outcome,
          MatchOutcome.differs,
          reason: '${p.name}: colour',
        );
        expect(
          noteOn(notes, LossFieldType.place)?.outcome,
          MatchOutcome.differs,
          reason: '${p.name}: place',
        );
        for (final field in [LossFieldType.category, LossFieldType.brand]) {
          expect(
            noteOn(notes, field)?.outcome,
            isNot(MatchOutcome.agrees),
            reason: '${p.name}: ${field.name}',
          );
        }
        if (noteOn(notes, LossFieldType.category)?.outcome ==
            MatchOutcome.differs) {
          kinds++;
        }
      }
      expect(kinds, greaterThanOrEqualTo(9), reason: 'most wrong kinds show');
    });

    final laptop = ItemRecord(
      const Canonical(
        category: ['laptop', 'Electronics'],
        colours: ['grey'],
        brand: 'ASUS',
        features: [
          'sticker: red Beats logo sticker on the lid',
          'sticker: white Apple logo sticker, lid corner',
        ],
        place: 'Snell Library, 1st floor couches',
      ),
      const [
        'sticker: red Beats logo sticker on the lid',
        'sticker: white Apple logo sticker, lid corner',
      ],
      foundAt: foundAt,
    );

    test('a claim on a laptop: each thing they said, against the record', () {
      final notes = compareText(
        'I lost my grey ASUS laptop with a red Beats sticker and an Apple '
        'sticker in the corner',
        laptop,
      );
      expect(notes.map((n) => n.outcome).toSet(), {MatchOutcome.agrees});
      expect(noteOn(notes, LossFieldType.brand)?.said, 'ASUS');
      expect(
        [
          for (final n in notes)
            if (n.field == 'marks') n.onRecord,
        ],
        [
          'sticker: red Beats logo sticker on the lid',
          'sticker: white Apple logo sticker, lid corner',
        ],
      );
      expect(noteOn(notes, LossFieldType.place), isNull, reason: 'a corner');

      final dell = compareText('silver Dell laptop', laptop);
      expect(noteOn(dell, LossFieldType.brand)?.outcome, MatchOutcome.differs);
      expect(noteOn(dell, LossFieldType.colour)?.outcome, MatchOutcome.differs);
    });

    test('a sneaker is a shoe, and "just the one" is not a mark', () {
      final shoe = ItemRecord(
        const Canonical(
          category: ['shoe', 'running shoe', 'Clothing'],
          colours: ['red', 'black', 'white'],
          brand: 'umbro',
          text: ['umbro, BREATHABLE EXTRA BOUNCE'],
          place: 'Marino gym, basketball court',
        ),
        const ['writing: umbro, BREATHABLE EXTRA BOUNCE'],
        foundAt: foundAt,
      );
      final notes = compareText(
        'One red and black Umbro sneaker, just the one shoe.',
        shoe,
      );
      expect(notes.map((n) => n.field).toSet(), {
        'category',
        'colour',
        'brand',
      });
      expect(notes.map((n) => n.outcome).toSet(), {MatchOutcome.agrees});
    });

    test('"probably" is how sure they are, not a mark', () {
      final watch = ItemRecord(
        const Canonical(
          category: ['smartwatch', 'Electronics'],
          colours: ['black'],
          features: ['black sport band'],
          place: 'Weight room, on a bench by the squat racks',
        ),
        const ['band: black sport band'],
        foundAt: foundAt,
      );
      final notes = compareText(
        'I lost my black smartwatch with a black sport band at the Marino '
        'Center, probably in the weight room.',
        watch,
      );
      expect(notes.map((n) => n.said), isNot(contains('probably')));
      expect(
        notes.where((n) => n.field == LossFieldType.marks.name),
        hasLength(1),
      );
    });

    test('a book by its author and title, which is no place', () {
      final book = ItemRecord(
        const Canonical(
          category: ['book', 'Other'],
          colours: ['red', 'yellow'],
          text: ['PETER SIMS, LITTLE BETS, How breakthrough ideas emerge'],
          place: 'Snell Library',
        ),
        const ['writing: PETER SIMS, LITTLE BETS, How breakthrough ideas'],
        foundAt: foundAt,
      );
      final notes = compareText(
        'Little Bets by Peter Sims, red paperback book.',
        book,
      );
      expect(noteOn(notes, LossFieldType.place), isNull);
      expect(noteOn(notes, LossFieldType.marks)?.outcome, MatchOutcome.agrees);
      expect(notes.map((n) => n.outcome).toSet(), {MatchOutcome.agrees});
    });

    test('a mark with nothing on record is for staff to check', () {
      final notes = compareText(
        'navy backpack with a keychain, left it at the Curry food court',
        recordOf(pairs.first),
      );
      expect(
        noteOn(notes, LossFieldType.marks)?.outcome,
        MatchOutcome.notOnRecord,
      );
      expect(noteOn(notes, LossFieldType.place)?.outcome, MatchOutcome.differs);
      expect(noteOn(notes, LossFieldType.place)?.said, 'Curry food court');
    });

    test('a colour alone does not make a mark agree', () {
      final record = ItemRecord(
        const Canonical(
          category: ['sneakers'],
          colours: ['navy'],
          features: ['logo: white logo on the tongue'],
        ),
        const ['logo: white logo on the tongue'],
        foundAt: foundAt,
      );
      final notes = compareText('navy sneakers with white soles', record);
      expect(
        noteOn(notes, LossFieldType.marks)?.outcome,
        isNot(MatchOutcome.agrees),
      );
    });

    test('details they filled in are not compared twice', () {
      final notes = reportNotes(
        'navy North Face backpack',
        fields({LossFieldType.colour: 'navy'}),
        recordOf(pairs.first),
      );
      expect(notes.where((n) => n.field == 'colour'), hasLength(1));
      expect(
        noteOn(notes, LossFieldType.category)?.outcome,
        MatchOutcome.agrees,
      );
    });

    test('no words, no notes', () {
      expect(compareText('', recordOf(pairs.first)), isEmpty);
      expect(compareText('I lost my', recordOf(pairs.first)), isEmpty);
    });
  });

  test('a record that could not tell what the item is has no kind to '
      'differ from', () {
    final record = ItemRecord(
      const Canonical(
        category: ['unidentified item', 'Other'],
        colours: ['black'],
      ),
      const [],
      foundAt: foundAt,
    );
    expect(
      outcomeOf(
        compareFields(fields({LossFieldType.category: 'umbrella'}), record),
        LossFieldType.category,
      ),
      MatchOutcome.notOnRecord,
    );
    expect(
      compareText(
        'Black umbrella',
        record,
      ).singleWhere((n) => n.field == 'category').outcome,
      MatchOutcome.notOnRecord,
    );
  });

  test('a knit or mesh weave is not a different material', () {
    final record = ItemRecord(
      const Canonical(
        category: ['sneakers'],
        colours: ['navy'],
        material: 'mesh fabric upper with foam sole',
      ),
      const [],
      foundAt: foundAt,
    );
    final notes = compareText('navy blue knit running shoes', record);
    expect(notes.where((n) => n.field == 'material'), isEmpty);
    expect(notes.map((n) => n.outcome), isNot(contains(MatchOutcome.differs)));
  });

  test('a part of the item is not a mark: "red cover" is its colour', () {
    final book = ItemRecord(
      const Canonical(
        category: ['book', 'paperback book'],
        colours: ['red', 'white'],
        features: ['corner wear: worn and bent corners of the front cover'],
        text: ['DIARY of a Wimpy Kid', 'Jeff Kinney'],
      ),
      const [
        'corner wear: worn and bent corners of the front cover',
        '"DIARY of a Wimpy Kid" at front cover',
        '"Jeff Kinney" at bottom of front cover',
      ],
      foundAt: foundAt,
    );
    final notes = compareText(
      'I lost my Diary of a Wimpy Kid book. Red cover, by Jeff Kinney, it '
      'has a sticker on the front.',
      book,
    );
    expect(
      [
        for (final n in notes)
          if (n.field == 'marks') n.said,
      ],
      isNot(contains('Red cover')),
    );
    expect(
      notes.singleWhere((n) => n.field == 'colour').outcome,
      MatchOutcome.agrees,
    );
    expect(
      notes.singleWhere((n) => n.said == 'by Jeff Kinney').onRecord,
      '"Jeff Kinney" at bottom of front cover',
    );
  });

  test('"the inside collar" is a part of it, not where it was lost', () {
    final shoe = ItemRecord(
      const Canonical(
        category: ['shoe', 'slip-on shoe'],
        colours: ['brown'],
        brand: 'Skechers',
        features: [
          'collar tear: torn and frayed material along the inner collar',
        ],
        text: ['SKECHERS'],
        place: 'Marino Center, outside the squash courts',
      ),
      const [
        'collar tear: torn and frayed material along the inner collar',
        '"SKECHERS" at inner sole/insole',
      ],
      foundAt: foundAt,
    );
    final notes = compareText(
      'One brown leather Skechers slip-on shoe, the inside collar is torn',
      shoe,
    );
    expect(notes.where((n) => n.field == 'place'), isEmpty);
    expect(notes.map((n) => n.outcome), isNot(contains(MatchOutcome.differs)));
    expect(
      [
        for (final n in notes)
          if (n.field == 'marks') n.onRecord,
      ],
      isNot(contains('"SKECHERS" at inner sole/insole')),
      reason: 'the maker is the brand note',
    );
  });
}
