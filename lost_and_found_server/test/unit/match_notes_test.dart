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
}
