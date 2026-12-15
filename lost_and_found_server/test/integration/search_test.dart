import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/seal/seal.dart';
import 'package:lost_and_found_server/src/services/agents/embedder.dart';
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:lost_and_found_server/src/services/agents/intake_vision/intake_vision_agent.dart';
import 'package:lost_and_found_server/src/services/claims.dart';
import 'package:lost_and_found_server/src/services/intake_vision_call.dart';
import 'package:lost_and_found_server/src/services/loss_search.dart';
import 'package:lost_and_found_server/src/services/match.dart';
import 'package:lost_and_found_server/src/services/reembed.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart' show AuthUsers;
import 'package:lost_and_found_server/src/services/agent_access.dart';
import 'package:test/test.dart';

import '../support/hashing_embedder.dart';
import '../support/desks.dart';
import 'test_tools/serverpod_test_tools.dart';

const _finder = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa';
const _seeker = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
const _other = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc';
const _admin = 'dddddddd-dddd-4ddd-8ddd-dddddddddddd';

/// Gemini down: every call fails, as GeminiClient does once its retries
/// run out.
class _DownEmbedder implements Embedder {
  @override
  String get model => 'gemini-embedding-2';

  @override
  int get dimensions => 256;

  @override
  Future<List<double>> text(String text, {bool query = false}) async =>
      throw GeminiException('unavailable', statusCode: 503);

  @override
  Future<List<double>> image(Uint8List photo) async =>
      throw GeminiException('unavailable', statusCode: 503);
}

class _Model implements JsonModel {
  _Model(this.reply);
  final Map<String, dynamic> reply;

  @override
  Future<Map<String, dynamic>> generateJson({
    required String model,
    required String system,
    required List<Map<String, dynamic>> parts,
    required Map<String, dynamic> schema,
    double temperature = 0.2,
    ThinkingLevel? thinking,
  }) async => reply;
}

final _photo = base64Encode(
  img.encodeJpg(
    img.fill(
      img.Image(width: 600, height: 400),
      color: img.ColorRgb8(30, 40, 80),
    ),
  ),
);

Map<String, dynamic> _seen(
  String category,
  String colour,
  String brand,
  List<String> marks,
) => {
  'category': [category],
  'colours': [
    {'name': colour, 'confidence': 0.9},
  ],
  'brand': {'value': brand, 'confidence': 0.7, 'visible_where': 'front'},
  'condition': {'wear': 'moderate', 'notes': ''},
  'distinguishing': [
    for (final m in marks) {'feature': 'mark', 'detail': m, 'confidence': 0.9},
  ],
  'text_visible': [],
  'contents_visible': [],
  'uncertain': [],
  'pii_detected': false,
  'pii_frames': [],
};

void main() {
  withServerpod('Search (M4)', (sessionBuilder, endpoints) {
    // Items are logged by staff at a desk, and decided at the same desk.
    setUp(() async {
      await joinDesk(sessionBuilder.build(), _finder);
      await joinDesk(sessionBuilder.build(), _admin);
    });

    TestSessionBuilder as(String user, [Set<Scope> scopes = const {}]) =>
        sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            user,
            // Signed in to the app, as every account is.
            {...scopes, AgentAccess.person},
          ),
        );
    final search = LossSearch(HashingEmbedder());
    Session seeker([String user = _seeker]) => as(user).build();
    ScopedSession admin() => ScopedSession(
      as(_admin, {Scope.admin}).build(),
      scope: SessionScope.admin,
    );

    Future<int> publish(
      String category,
      String place,
      Map<String, dynamic> seen,
    ) async {
      final id = await endpoints.intake.submitFound(
        as(_finder, {Scope.admin}),
        photos: [_photo, _photo, _photo],
        category: category,
        flags: [],
        location: place,
      );
      await IntakeVisionCall.process(
        as(_admin, {Scope.admin}).build(),
        IntakeJob(itemId: id, category: category, location: place, attempt: 0),
        agent: IntakeVisionAgent(_Model(seen)),
        embedder: HashingEmbedder(),
      );
      return id;
    }

    late int backpack, wallet;

    setUp(() async {
      backpack = await publish(
        'Bag/Backpack',
        'Snell Library 2nd floor',
        _seen('backpack', 'navy', 'The North Face', [
          'faded concert sticker on the lower back panel',
          'left strap frayed near the buckle',
        ]),
      );
      wallet = await publish(
        'Wallet/Purse',
        'Marino Recreation Center',
        _seen('wallet', 'brown', 'Fossil', ['corner peeling on the front']),
      );
    });

    Future<List<ResultSet>> resultSets(int reportId) => ResultSet.db.find(
      as(_admin, {Scope.admin}).build(),
      where: (t) => t.reportId.equals(reportId),
    );

    test('requires login', () async {
      await expectLater(
        endpoints.search.fileLossReport(
          sessionBuilder,
          text: 'bag',
          fields: [],
        ),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
      await expectLater(
        endpoints.search.myLossReports(sessionBuilder),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test('an empty report is refused', () async {
      await expectLater(
        search.file(seeker(), text: '  ', fields: []),
        throwsA(isA<LossReportRejected>()),
      );
    });

    test('a seeker finds their item, as a summary only', () async {
      final result = await search.file(
        seeker(),
        text: 'I lost my navy North Face backpack in Snell',
        fields: [
          LossField(
            field: LossFieldType.category,
            value: 'backpack',
            sure: true,
          ),
          LossField(field: LossFieldType.colour, value: 'navy', sure: true),
          LossField(
            field: LossFieldType.marks,
            value: 'concert sticker on the back',
            sure: false,
          ),
        ],
      );

      expect(result.items.map((i) => i.id), contains(backpack));
      final wire = '${result.toJsonForProtocol()}';
      for (final sealed in ['North Face', 'concert', 'Snell', 'frayed']) {
        expect(wire, isNot(contains(sealed)));
      }
      expect(result.items.first.imageUrl, isNotNull);
    });

    test('misremembering a detail does not lose the item', () async {
      final result = await search.file(
        seeker(),
        text: '',
        fields: [
          LossField(
            field: LossFieldType.category,
            value: 'backpack',
            sure: true,
          ),
          LossField(field: LossFieldType.colour, value: 'black', sure: true),
          LossField(
            field: LossFieldType.brand,
            value: 'North Face',
            sure: true,
          ),
          LossField(
            field: LossFieldType.marks,
            value: 'concert sticker on the back, frayed strap',
            sure: true,
          ),
          LossField(
            field: LossFieldType.place,
            value: 'Snell Library',
            sure: true,
          ),
        ],
      );
      expect(result.items.map((i) => i.id), contains(backpack));
    });

    test('a seeker sure of a kind is not shown another kind', () async {
      // The words fit the wallet; the seeker is sure they lost shoes.
      final result = await search.file(
        seeker(),
        text: 'brown Fossil, corner peeling on the front, Marino',
        fields: [
          LossField(field: LossFieldType.category, value: 'shoes', sure: true),
          LossField(field: LossFieldType.colour, value: 'brown', sure: false),
        ],
      );
      expect(result.items.map((i) => i.id), isNot(contains(wallet)));
      final recorded = (await resultSets(result.reportId)).single;
      expect(recorded.droppedByKind, contains(wallet));
      expect(recorded.itemIds, isNot(contains(wallet)));
      expect(recorded.matchRule, matchRule);

      // Not sure it was shoes: the wallet shows.
      final unsure = await search.file(
        seeker(_other),
        text: 'brown Fossil, corner peeling on the front, Marino',
        fields: [
          LossField(field: LossFieldType.category, value: 'shoes', sure: false),
        ],
      );
      expect(unsure.items.map((i) => i.id), contains(wallet));
    });

    test('staff looking through the inventory get no kind check', () async {
      // Staff judge every item: a desk searching "shoes" still sees the
      // wallet that fits the rest of the words.
      final closest = await search.closest(
        as(_admin, {Scope.admin}).build(),
        'brown leather shoes, Fossil, corner peeling on the front',
        null,
      );
      expect(closest, contains(wallet));
    });

    test('what the seeker claimed shows as their claim', () async {
      final report = await search.file(
        seeker(),
        text: 'brown Fossil wallet, corner peeling on the front',
        fields: [],
      );
      expect(report.yourClaims, isNull);
      await Claims(seeker()).open(report.reportId, wallet);

      final again = await search.searchAgain(seeker(), report.reportId);
      expect(again.yourClaims, [wallet]);
      expect(again.items.map((i) => i.id), contains(wallet));
      // Another seeker's search says nothing of it.
      final other = await search.file(
        seeker(_other),
        text: 'brown Fossil wallet, corner peeling on the front',
        fields: [],
      );
      expect(other.yourClaims, isNull);
    });

    test('every run is recorded, including when nothing is found', () async {
      final found = await search.file(
        seeker(),
        text: 'navy backpack',
        fields: [],
      );
      final nothing = await search.file(
        seeker(),
        text: 'purple ukulele with a broken string',
        fields: [],
      );

      expect(nothing.items, isEmpty);
      expect((await resultSets(nothing.reportId)).single.itemIds, isEmpty);
      expect(
        (await resultSets(found.reportId)).single.itemIds,
        [for (final i in found.items) i.id],
      );
    });

    test(
      'a Gemini outage says search is not available, never "nothing '
      'found", and saves nothing',
      () async {
        final lost = [
          LossField(
            field: LossFieldType.category,
            value: 'backpack',
            sure: true,
          ),
          LossField(field: LossFieldType.colour, value: 'navy', sure: true),
          LossField(
            field: LossFieldType.marks,
            value: 'concert sticker on the back',
            sure: false,
          ),
        ];
        await expectLater(
          LossSearch.unavailableWhenDown(
            seeker(),
            () =>
                LossSearch(
                  _DownEmbedder(),
                ).file(
                  seeker(),
                  text: 'I lost my navy North Face backpack in Snell',
                  fields: lost,
                ),
          ),
          throwsA(
            isA<LossReportRejected>().having(
              (e) => e.reason,
              'reason',
              'Search isn’t available right now. Try again in a while.',
            ),
          ),
        );
        expect(await endpoints.search.myLossReports(as(_seeker)), isEmpty);

        // The outage did not use up one of the day's reports, and the same
        // search finds the item once Gemini is back.
        for (var i = 1; i < LossSearch.maxReportsPerDay; i++) {
          await search.file(seeker(), text: 'blue mug $i', fields: []);
        }
        final back = await search.file(
          seeker(),
          text: 'I lost my navy North Face backpack in Snell',
          fields: lost,
        );
        expect(back.items.map((i) => i.id), contains(backpack));
      },
    );

    test('results are in intake-date order', () async {
      final result = await search.file(
        seeker(),
        text: 'lost a navy backpack or maybe a brown wallet',
        fields: [],
      );
      final ids = [for (final i in result.items) i.id];
      final dates = [for (final i in result.items) i.dateLostFound];
      expect(dates, [...dates]..sort((a, b) => b.compareTo(a)));
      if (ids.contains(backpack) && ids.contains(wallet)) {
        expect(ids.indexOf(wallet), lessThan(ids.indexOf(backpack)));
      }
    });

    group('with many items listed', () {
      late List<int> others;

      setUp(() async {
        others = [
          await publish(
            'Keys',
            'West Village H laundry room',
            _seen('keys', 'silver', 'Toyota', ['red car remote fob']),
          ),
          await publish(
            'Other',
            'Ruggles station entrance',
            _seen('umbrella', 'black', 'Totes', ['bent spoke']),
          ),
          await publish(
            'Other',
            'Cabot Center gym',
            _seen('water bottle', 'teal', 'Hydro Flask', ['dent at the base']),
          ),
          await publish(
            'Electronics',
            'Richards Hall',
            _seen('laptop', 'silver', 'Dell', ['Python logo sticker on lid']),
          ),
        ];
      });

      LossField sure(LossFieldType field, String value) =>
          LossField(field: field, value: value, sure: true);
      final backpackReport = [
        sure(LossFieldType.category, 'backpack'),
        sure(LossFieldType.colour, 'navy'),
        sure(LossFieldType.brand, 'North Face'),
        sure(LossFieldType.marks, 'concert sticker, frayed strap'),
        sure(LossFieldType.place, 'Snell Library'),
      ];

      test('a seeker sees their item, not every listed item', () async {
        final result = await search.file(
          seeker(),
          text: '',
          fields: backpackReport,
        );
        final ids = [for (final i in result.items) i.id];
        expect(ids, contains(backpack));
        expect(ids, isNot(containsAll(others)));
        expect(ids.length, lessThan(2 + others.length));
      });

      test('the scores and cut-off are recorded, never shown', () async {
        final result = await search.file(
          seeker(),
          text: '',
          fields: backpackReport,
        );
        final set = (await resultSets(result.reportId)).single;
        expect(set.matchRule, matchRule);
        expect(set.scores, hasLength(set.itemIds.length));
        expect(set.scores!.every((s) => s >= set.cutoff!), isTrue);
        expect(set.cutoff, greaterThanOrEqualTo(relevanceFloor));

        final wire = '${result.toJsonForProtocol()}';
        for (final hidden in ['score', 'cutoff', '${set.cutoff}']) {
          expect(wire, isNot(contains(hidden)));
        }
      });

      test(
        'staff see the latest search closest first, then the rest',
        () async {
          final result = await search.file(
            seeker(),
            text: '',
            fields: backpackReport,
          );
          final first = (await resultSets(result.reportId)).single;
          // A later search, newest item first as a seeker sees it, whose
          // closest item is the oldest.
          final later = [others.last, wallet, backpack];
          await recordResultSet(
            as(_admin, {Scope.admin}).build(),
            result.reportId,
            later,
            scores: [0.6, 0.7, 0.9],
            cutoff: 0.55,
            rule: 'relative/1',
          );

          final matches = await endpoints.admin.reportMatches(
            as(_admin, {Scope.admin}),
            result.reportId,
          );
          expect(
            [for (final m in matches.items) m.itemId],
            [
              backpack,
              wallet,
              others.last,
              for (final id in first.itemIds)
                if (!later.contains(id)) id,
            ],
          );
        },
      );
    });

    test('searching again is recorded too, and only for the owner', () async {
      final first = await search.file(
        seeker(),
        text: 'navy backpack',
        fields: [],
      );
      await search.searchAgain(seeker(), first.reportId);

      expect(await resultSets(first.reportId), hasLength(2));
      await expectLater(
        search.searchAgain(seeker(_other), first.reportId),
        throwsA(isA<LossReportRejected>()),
      );
    });

    test('a seeker sees their own reports, without the vectors', () async {
      final filed = await search.file(
        seeker(),
        text: 'navy backpack',
        fields: [],
        photo: base64Decode(_photo),
      );
      final mine = await endpoints.search.myLossReports(as(_seeker));
      final report = mine.singleWhere((r) => r.id == filed.reportId);
      expect(report.text, 'navy backpack');

      final wire = report.toJsonForProtocol();
      for (final sealed in ['textVector', 'imageVector', 'photoKey']) {
        expect(wire.keys, isNot(contains(sealed)));
      }
      expect(
        (await endpoints.search.myLossReports(as(_other))).map((r) => r.id),
        isNot(contains(filed.reportId)),
      );

      final stored = await LossReport.db.findById(
        as(_admin, {Scope.admin}).build(),
        filed.reportId,
      );
      expect(stored!.photoKey, isNotNull);
      expect(stored.textVector, isNotNull);
      expect(stored.imageVector, isNotNull);
    });

    test(
      'an item search cannot compare yet is recorded, then re-embedded',
      () async {
        // As after the embedding model changes, or for an item listed before
        // vectors were kept.
        await ItemSealed.db.updateWhere(
          as(_admin, {Scope.admin}).build(),
          columnValues: (t) => [
            t.embedding(null),
            t.imageEmbedding(null),
            t.embeddingModel(null),
          ],
          where: (t) => t.itemId.equals(backpack),
        );
        final text = 'navy North Face backpack with a concert sticker';
        final missed = await search.file(seeker(), text: text, fields: []);
        expect(missed.items.map((i) => i.id), isNot(contains(backpack)));
        expect(
          (await resultSets(missed.reportId)).single.skippedItemIds,
          [backpack],
          reason: 'a miss is never silent',
        );

        final done = await reembedListed(
          as(_admin, {Scope.admin}).build(),
          HashingEmbedder(),
        );
        expect(done, 1);
        final found = await search.searchAgain(seeker(), missed.reportId);
        expect(found.items.map((i) => i.id), contains(backpack));
        expect((await resultSets(missed.reportId)).last.skippedItemIds, isNull);
      },
    );

    test('reports per day are capped; searching again is not', () async {
      final first = await search.file(seeker(), text: 'navy bag', fields: []);
      for (var i = 1; i < LossSearch.maxReportsPerDay; i++) {
        await search.file(seeker(), text: 'navy bag $i', fields: []);
      }
      await expectLater(
        search.file(seeker(), text: 'one more', fields: []),
        throwsA(isA<LossReportRejected>()),
      );
      await search.searchAgain(seeker(), first.reportId);
      // Someone else is not held to this seeker's count.
      await search.file(seeker(_other), text: 'navy bag', fields: []);
    });

    test('a report with too many details is refused', () async {
      await expectLater(
        search.file(
          seeker(),
          text: 'bag',
          fields: [
            for (var i = 0; i <= LossSearch.maxFields; i++)
              LossField(
                field: LossFieldType.colour,
                value: 'navy $i',
                sure: true,
              ),
          ],
        ),
        throwsA(isA<LossReportRejected>()),
      );
    });

    test('found items are indexed with an image vector too', () async {
      expect((await admin().itemSealed(backpack))!.imageEmbedding, isNotNull);
    });
  });

  // Requests at the same moment, as on a real server: the default rollback
  // runs every test in one shared transaction, which allows no such thing.
  withServerpod(
    'Search, reports sent at once',
    rollbackDatabase: RollbackDatabase.disabled,
    (sessionBuilder, endpoints) {
      const users = AuthUsers();

      test('still stop at the daily cap', () async {
        final session = sessionBuilder.build();
        final seeker = (await users.create(session)).id;
        addTearDown(() async {
          final reports = await LossReport.db.find(
            session,
            where: (t) => t.userId.equals(seeker),
          );
          await ResultSet.db.deleteWhere(
            session,
            where: (t) => t.reportId.inSet({for (final r in reports) r.id!}),
          );
          await LossReport.db.delete(session, reports);
          await users.delete(session, authUserId: seeker);
        });

        final asSeeker = sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            seeker.uuid,
            {AgentAccess.person},
          ),
        );
        final search = LossSearch(HashingEmbedder());
        final filed = await Future.wait([
          for (var i = 0; i < LossSearch.maxReportsPerDay + 3; i++)
            search
                .file(asSeeker.build(), text: 'navy bag $i', fields: [])
                .then(
                  (_) => true,
                  onError: (Object e) =>
                      e is LossReportRejected ? false : throw e,
                ),
        ]);
        expect(
          filed.where((ok) => ok),
          hasLength(LossSearch.maxReportsPerDay),
        );
      });
    },
  );
}
