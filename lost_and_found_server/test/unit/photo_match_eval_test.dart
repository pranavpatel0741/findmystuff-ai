import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:lost_and_found_server/src/services/agents/replay.dart';
import 'package:lost_and_found_server/src/services/match_notes.dart';
import 'package:lost_and_found_server/src/services/photo_match_eval.dart';
import 'package:lost_and_found_server/src/services/reembed.dart';
import 'package:test/test.dart';

import '../support/hashing_embedder.dart';

/// Stand-in photos: bytes made from a description, so the hashing
/// embedder puts similar "photos" close together.
Uint8List _bytes(String path) => Uint8List.fromList(
  utf8.encode(
    switch (path) {
      'desk/bottle.jpg' => 'teal bottle paracord handle ' * 20,
      'owner/bottle.jpg' => 'teal bottle paracord handle outdoors ' * 20,
      'desk/bottle-twin.jpg' => 'teal bottle carabiner ' * 20,
      'desk/backpack.jpg' => 'black backpack zip ' * 20,
      'owner/backpack.jpg' => 'black backpack zip strap ' * 20,
      'desk/keys.jpg' => 'silver keys toyota fob ' * 20,
      'owner/keys.jpg' => 'silver keys toyota fob ring ' * 20,
      'owner/umbrella.jpg' => 'red umbrella folded ' * 20,
      _ => throw ArgumentError(path),
    },
  ),
);

const _manifest = '''
{
  "items": [
    {"id": "teal bottle", "photo": "desk/bottle.jpg",
     "found": {"category": "water bottle", "colour": "teal", "brand": "RAYMYLO", "material": "metal",
               "features": ["handle braided paracord handle", "charm small compass"], "place": "Marino Center"}},
    {"id": "teal bottle twin", "photo": "desk/bottle-twin.jpg", "twin_of": "teal bottle",
     "found": {"category": "water bottle", "colour": "teal", "brand": "RAYMYLO", "material": "metal",
               "features": ["clip black carabiner"], "place": "Snell Library"}},
    {"id": "black backpack", "photo": "desk/backpack.jpg",
     "found": {"category": "backpack", "colour": "black", "brand": "JanSport", "material": "nylon",
               "features": ["damage zip pull missing"], "place": "Curry Student Center"}},
    {"id": "key ring", "photo": "desk/keys.jpg",
     "found": {"category": "keys", "colour": "silver", "brand": null, "material": "metal",
               "features": ["fob Toyota car remote"], "place": "West Village H"}}
  ],
  "reports": [
    {"id": "bottle owner", "owner_of": "teal bottle", "photo": "owner/bottle.jpg",
     "words": "teal metal water bottle with a paracord handle",
     "details": {"category": "water bottle", "colour": "teal", "brand": "RAYMYLO"}, "not_sure": ["brand"]},
    {"id": "backpack owner", "owner_of": "black backpack", "photo": "owner/backpack.jpg",
     "words": "black JanSport backpack", "details": {"category": "backpack"}},
    {"id": "keys owner", "owner_of": "key ring", "photo": "owner/keys.jpg",
     "words": "keys with a Toyota fob"},
    {"id": "umbrella, never handed in", "owner_of": null, "photo": "owner/umbrella.jpg",
     "words": "red folding umbrella", "details": {"category": "umbrella"}}
  ]
}
''';

void main() {
  final manifest = PhotoManifest.parse(_manifest);

  group('the manifest', () {
    test('reads items, twins and reports, with not-sure details', () {
      expect(manifest.items.map((i) => i.id), [
        'teal bottle',
        'teal bottle twin',
        'black backpack',
        'key ring',
      ]);
      expect(manifest.twinOf('teal bottle')?.id, 'teal bottle twin');
      expect(manifest.twinOf('teal bottle twin')?.id, 'teal bottle');
      expect(manifest.twinOf('key ring'), isNull);
      final bottle = manifest.reports.first;
      expect(bottle.details.where((d) => !d.sure).map((d) => d.value), [
        'RAYMYLO',
      ]);
      expect(manifest.reports.last.ownerOf, isNull);
      expect(manifest.items.first.photo.sha256, isEmpty);
    });

    test('a stored record is indexed and given kinds as the server does', () {
      const attributes =
          '{"category":["laptop"],"colours":[{"name":"black","confidence":0.95}],'
          '"brand":{"value":"Compaq","confidence":0.9,"visible_where":"center of lid","visibility":"clear"},'
          '"material":"plastic","condition":{"wear":"light","notes":""},'
          '"distinguishing":[{"kind":"marking","feature":"stickers","detail":"specification stickers on the palm rest","confidence":0.9,"frame":0,"visibility":"clear"}],'
          '"text_visible":[],"contents_visible":[],"uncertain":[],"pii_detected":false,"pii_frames":[],"finder_reported":[]}';
      final stored = PhotoManifest.fromJson({
        'items': [
          {
            'id': 'item #13',
            'tap': 'Electronics',
            'place': 'Snell Library',
            'attributes': attributes,
            'photo': 'desk/13.jpg',
          },
        ],
        'reports': [
          {'id': 'owner', 'owner_of': 'item #13', 'photo': 'owner/13.jpg'},
        ],
      }).items.single;
      expect(
        stored.text,
        searchText((
          itemId: 0,
          category: 'Electronics',
          location: 'Snell Library',
          attributes: attributes,
        )),
      );
      expect(stored.text, allOf(contains('Compaq'), contains('Snell')));
      expect(
        stored.kinds,
        itemKinds(tap: 'Electronics', attributes: attributes),
      );
      expect(stored.kinds, isNotEmpty);
    });

    test('the example in eval/photos parses', () {
      final example = PhotoManifest.parse(
        File('eval/photos/manifest.example.json').readAsStringSync(),
      );
      expect(example.twinOf('teal bottle')?.id, 'teal bottle twin');
      expect(example.reports.where((r) => r.ownerOf == null), hasLength(1));
    });

    test('refuses a report for an item that is not listed', () {
      final json = jsonDecode(_manifest) as Map<String, dynamic>;
      (json['reports'] as List).add({
        'id': 'phone owner',
        'owner_of': 'phone',
        'photo': 'owner/phone.jpg',
      });
      expect(
        () => PhotoManifest.fromJson(json),
        throwsA(isA<FormatException>()),
      );
    });

    test('refuses an item listed twice', () {
      final json = jsonDecode(_manifest) as Map<String, dynamic>;
      final items = json['items'] as List;
      items.add(items.first);
      expect(
        () => PhotoManifest.fromJson(json),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('the comparison', () {
    late PhotoEvalResult r;
    setUpAll(() async {
      final e = HashingEmbedder();
      r = await runPhotoMatchEval(e, manifest, (p) => e.image(_bytes(p.path)));
    });

    test('searches every report three ways, again without the owner\'s '
        'item, and the never-handed-in report once per way', () {
      // 3 owners x 2 passes x 3 ways, plus 1 report x 3 ways.
      expect(r.rows, hasLength(21));
      expect(r.poolSize, 4);
      for (final m in SearchMode.values) {
        expect(r.held(m), hasLength(3));
        expect(r.notHeld(m), hasLength(4));
        // Only the bottle has a twin, and only once its owner's is gone
        // does it count as a wrong lead.
        expect(r.twinCases(m), hasLength(1));
      }
    });

    test('every owner\'s item is shown and ranked, in every way', () {
      for (final m in SearchMode.values) {
        expect(r.kept(m), 3, reason: m.label);
        expect(r.top(m, 3), 3, reason: m.label);
      }
    });

    test('a photo-only search keeps nothing out by kind', () {
      final umbrella = r.rows.where(
        (row) =>
            row.report == 'umbrella, never handed in' &&
            row.pass == PhotoPass.neverHandedIn,
      );
      final byMode = {for (final row in umbrella) row.mode: row.shown};
      // The words name an umbrella, and no umbrella is listed: the kind
      // check shows nothing. A photo names no kind, so the closest photos
      // can still show.
      expect(byMode[SearchMode.words], 0);
      expect(byMode[SearchMode.both], 0);
      expect(byMode[SearchMode.photo], greaterThan(0));
    });

    test('rows say which pass they come from, and the twin only where '
        'there is one', () {
      final held = r.rows.firstWhere(
        (row) => row.report == 'bottle owner' && row.pass == PhotoPass.held,
      );
      expect(held.toJson().keys, containsAll(['kept', 'rank', 'twin']));
      final keys = r.rows.firstWhere(
        (row) => row.report == 'keys owner' && row.pass == PhotoPass.ownRemoved,
      );
      expect(keys.toJson().keys, isNot(contains('kept')));
      expect(keys.toJson().keys, isNot(contains('twin')));
    });
  });

  test('a replay finds each photo by its sha256, without the photo', () async {
    final recording = Recording();
    final recorder = RecordingEmbedder(HashingEmbedder(), recording);
    final digests = <String, String>{};
    final live = await runPhotoMatchEval(recorder, manifest, (p) {
      final bytes = _bytes(p.path);
      digests[p.path] = sha256.convert(bytes).toString();
      return recorder.image(bytes);
    });

    final replayer = ReplayEmbedder(
      recording,
      model: 'hashing-test',
      dimensions: 256,
    );
    final replayed = await runPhotoMatchEval(
      replayer,
      manifest,
      (p) => replayer.imageOfDigest(digests[p.path]!),
    );
    expect(
      [for (final row in replayed.rows) row.toJson()],
      [for (final row in live.rows) row.toJson()],
    );
    expect(
      () => replayer.imageOfDigest('0' * 64),
      throwsA(isA<Exception>()),
    );
  });
}
