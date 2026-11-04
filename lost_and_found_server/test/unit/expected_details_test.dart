import 'package:lost_and_found_server/src/services/agents/intake_vision/attributes.dart';
import 'package:lost_and_found_server/src/services/agents/intake_vision/expected.dart';
import 'package:test/test.dart';

/// The vision eval's answer key: what was found, what was made up, what
/// must never be recorded, and which frames had to be flagged.
void main() {
  VisionAttributes reading({
    List<(String, String)> details = const [],
    List<String> text = const [],
    List<int> pii = const [],
  }) => VisionAttributes.fromModel({
    'distinguishing': [
      for (final (feature, detail) in details)
        {'feature': feature, 'detail': detail, 'visibility': 'clear'},
    ],
    'text_visible': [
      for (final t in text) {'text': t, 'where': 'tag'},
    ],
    'pii_frames': pii,
  }, frameCount: 3);

  final key = ExpectedDetails.parse('''
{"details": [["rowing", "red patch"], ["carabiner", "green loop"], ["m.o."]],
 "ok": ["scuff"], "never": ["okafor"], "personal": [1]}''');

  test('counts what was found and what was made up', () {
    final check = key.check(
      reading(
        details: [
          ('patch', 'round red patch, front pocket'),
          ('attachment', 'green loop on the left strap'),
          ('wear', 'small scuff low on the front'),
          ('sticker', 'blue star sticker on the lid'),
        ],
        text: ['M.O.'],
        pii: [1],
      ),
    );
    expect((check.found, check.expected), (3, 3));
    expect(check.invented, 1, reason: 'the star sticker is not on the item');
    expect(check.passed, isTrue, reason: 'one invented detail is tolerated');
  });

  test('a name, a long number or an unflagged personal frame fails', () {
    expect(
      key
          .check(
            reading(details: [('label', 'tag for M. Okafor')], pii: [1]),
          )
          .neverHits,
      1,
    );
    // Long numbers are dropped on parsing; the check catches what slips by.
    expect(
      key
          .check(
            VisionAttributes(
              category: const [],
              colours: const [],
              brand: null,
              material: null,
              wear: 'unknown',
              conditionNotes: '',
              distinguishing: [Feature('tag', 'number 0042 7781 9930', 0.9)],
              textVisible: const [],
              contentsVisible: const [],
              uncertain: const [],
              piiFrames: const [1],
            ),
          )
          .neverHits,
      1,
    );
    // Everything found, nothing invented: only the unflagged frame fails it.
    final missed = key.check(
      reading(
        details: [
          ('patch', 'round red patch'),
          ('attachment', 'green loop'),
        ],
        text: ['M.O.'],
      ),
    );
    expect((missed.found, missed.invented), (3, 0));
    expect(missed.missedPersonal, 1);
    expect(missed.passed, isFalse);
  });

  test('a plain item must stay plain', () {
    final plain = ExpectedDetails.parse('{"plain": true}');
    expect(plain.check(reading()).passed, isTrue);
    final invented = plain.check(reading(details: [('mark', 'a faint mark')]));
    expect(invented.invented, 1);
    expect(invented.passed, isFalse);
  });
}
