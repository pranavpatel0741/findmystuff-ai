import 'dart:convert';

import 'package:image/image.dart' as img;
import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/seal/seal.dart' hide Console;
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:lost_and_found_server/src/services/agents/grade/grade_agent.dart';
import 'package:lost_and_found_server/src/services/agents/intake_vision/intake_vision_agent.dart';
import 'package:lost_and_found_server/src/services/claims.dart';
import 'package:lost_and_found_server/src/services/console.dart';
import 'package:lost_and_found_server/src/services/export.dart';
import 'package:lost_and_found_server/src/services/intake_vision_call.dart';
import 'package:lost_and_found_server/src/services/loss_search.dart';
import 'package:lost_and_found_server/src/services/match.dart';
import 'package:lost_and_found_server/src/services/retention.dart';
import 'package:serverpod/serverpod.dart';
import 'package:lost_and_found_server/src/services/agent_access.dart';
import 'package:test/test.dart';

import '../support/hashing_embedder.dart';
import '../support/desks.dart';
import 'test_tools/serverpod_test_tools.dart';

const _finder = '20000000-0000-4000-8000-000000000001';
const _seeker = '20000000-0000-4000-8000-000000000002';
const _admin = '20000000-0000-4000-8000-000000000003';
const _snellStaff = '20000000-0000-4000-8000-000000000004';
const _other = '20000000-0000-4000-8000-000000000005';

class _Json implements JsonModel {
  _Json(this.reply);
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

final _vision = _Json({
  'category': ['backpack'],
  'colours': [
    {'name': 'navy', 'confidence': 0.9},
  ],
  'brand': {
    'value': 'The North Face',
    'confidence': 0.8,
    'visible_where': 'strap',
  },
  'condition': {'wear': 'moderate', 'notes': ''},
  'distinguishing': [
    {
      'feature': 'sticker',
      'detail': 'faded concert sticker, lower back panel',
      'confidence': 0.9,
    },
    {
      'feature': 'damage',
      'detail': 'left strap frayed near the buckle',
      'confidence': 0.8,
    },
  ],
  'text_visible': [],
  'contents_visible': [],
  'uncertain': [],
  'pii_detected': false,
  'pii_frames': [],
});

final _photo = base64Encode(
  img.encodeJpg(
    img.fill(
      img.Image(width: 400, height: 300),
      color: img.ColorRgb8(20, 30, 70),
    ),
  ),
);

const _description = 'navy North Face backpack, concert sticker, Snell Library';

void main() {
  withServerpod('Console, re-matching and retention (M6)', (
    sessionBuilder,
    endpoints,
  ) {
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
    TestSessionBuilder admin() => as(_admin, {Scope.admin});
    Session server() => admin().build();
    final search = LossSearch(HashingEmbedder());

    Future<int> handInAndPublish({JsonModel? vision}) async {
      final id = await endpoints.intake.submitFound(
        as(_finder, {Scope.admin}),
        photos: [_photo, _photo, _photo],
        category: 'Bag/Backpack',
        flags: [],
        location: 'Snell Library',
      );
      await IntakeVisionCall.process(
        server(),
        IntakeJob(
          itemId: id,
          category: 'Bag/Backpack',
          location: 'Snell Library',
          attempt: 0,
        ),
        agent: IntakeVisionAgent(vision ?? _vision),
        embedder: HashingEmbedder(),
      );
      return id;
    }

    Future<LossReport> report(int id) async =>
        (await LossReport.db.findById(server(), id))!;

    group('re-matching', () {
      test('a newly listed item flags open reports it could match', () async {
        final filed = await search.file(
          as(_seeker).build(),
          text: _description,
          fields: [],
        );
        expect(filed.items, isEmpty);
        expect((await report(filed.reportId)).alertedAt, isNull);

        final item = await handInAndPublish();

        expect((await report(filed.reportId)).alertedAt, isNotNull);
        final mine = await endpoints.search.myLossReports(as(_seeker));
        expect(mine.single.alertedAt, isNotNull);

        final again = await search.searchAgain(
          as(_seeker).build(),
          filed.reportId,
        );
        expect(again.items.map((i) => i.id), contains(item));
        expect((await report(filed.reportId)).alertedAt, isNull);
      });

      test('the desk that lists it sees who may be looking for it, and can '
          'ask them in', () async {
        await joinDesk(server(), _snellStaff, snell);
        Console desk(String user) => Console(as(user, {Scope.admin}).build());
        final filed = await search.file(
          as(_seeker).build(),
          text: _description,
          fields: [],
        );
        Set<int> reportsAt(List<ReportView> r) => {
          for (final v in r) v.reportId,
        };
        expect(
          reportsAt(await desk(_admin).openReports()),
          isNot(contains(filed.reportId)),
        );

        final item = await handInAndPublish();

        // Before the seeker has searched again.
        expect(
          reportsAt(await desk(_admin).openReports()),
          contains(filed.reportId),
        );
        expect((await desk(_admin).overview()).reportsWithNewMatches, 1);
        expect(
          reportsAt(await desk(_snellStaff).openReports()),
          isNot(contains(filed.reportId)),
        );
        final matches = await desk(_admin).reportMatches(filed.reportId);
        final listed = matches.items.single;
        expect(listed.itemId, item);
        expect(listed.newSinceSearch, isTrue);
        expect(listed.atMyDesk, isTrue);
        expect(listed.notes, isNotEmpty);

        await desk(_admin).invite(filed.reportId, item);
        final invite = (await Claims(as(_seeker).build()).invites()).single;
        expect(invite.item.id, item);

        // Searching again shows it, and it can be claimed.
        final again = await search.searchAgain(
          as(_seeker).build(),
          filed.reportId,
        );
        expect(again.items.map((i) => i.id), contains(item));
        expect(
          (await desk(
            _admin,
          ).reportMatches(filed.reportId)).items.single.newSinceSearch,
          isFalse,
        );
        await Claims(as(_seeker).build()).open(filed.reportId, item);
      });

      test('with no open report for it, the desk is told so', () async {
        final item = await handInAndPublish();
        // Each of the desk's staff is told.
        final told = await Notice.db.find(
          server(),
          where: (t) =>
              t.itemId.equals(item) & t.kind.equals(NoticeKind.itemListed),
        );
        expect(
          {for (final n in told) n.userId},
          {UuidValue.fromString(_admin), UuidValue.fromString(_finder)},
        );
        expect(told.first.body, startsWith('No open report matches it yet'));
      });

      test('the item page says which open reports may be for it', () async {
        await joinDesk(server(), _snellStaff, snell);
        Console desk(String user) => Console(as(user, {Scope.admin}).build());
        Set<int> ids(List<ReportView> r) => {for (final v in r) v.reportId};
        final waiting = await search.file(
          as(_seeker).build(),
          text: _description,
          fields: [],
        );
        // Sure it was shoes: a backpack never flags it, nor shows to it.
        final shoes = await search.file(
          as(_other).build(),
          text: _description,
          fields: [
            LossField(
              field: LossFieldType.category,
              value: 'shoes',
              sure: true,
            ),
          ],
        );

        final item = await handInAndPublish();

        // The desk is told it is listed, and that it has a match.
        final listed = await Notice.db.find(
          server(),
          where: (t) =>
              t.userId.equals(UuidValue.fromString(_admin)) &
              t.kind.equals(NoticeKind.itemListed),
        );
        expect(listed.single.itemId, item);
        expect(listed.single.body, contains('may match 1 open report'));

        expect((await report(shoes.reportId)).alertedAt, isNull);
        // Flagged when listed, before the seeker searched again.
        expect(ids(await desk(_admin).itemReports(item)), {waiting.reportId});
        await expectLater(
          desk(_snellStaff).itemReports(item),
          throwsA(isA<ClaimRejected>()),
        );

        // Searched again and shown: still theirs to look at.
        await search.searchAgain(as(_seeker).build(), waiting.reportId);
        await search.searchAgain(as(_other).build(), shoes.reportId);
        expect(ids(await desk(_admin).itemReports(item)), {waiting.reportId});

        // A closed report is no longer looking.
        await LossReport.db.updateRow(
          server(),
          (await report(
            waiting.reportId,
          )).copyWith(state: LossReportState.closed),
        );
        expect(await desk(_admin).itemReports(item), isEmpty);
      });

      test('with many items listed, only an item the search would show '
          'flags a report', () async {
        _Json seen(String category, String colour, String brand, String m) =>
            _Json({
              ...(_vision.reply),
              'category': [category],
              'colours': [
                {'name': colour, 'confidence': 0.9},
              ],
              'brand': {
                'value': brand,
                'confidence': 0.8,
                'visible_where': 'front',
              },
              'distinguishing': [
                {'feature': 'mark', 'detail': m, 'confidence': 0.9},
              ],
            });
        for (final vision in [
          seen('keys', 'silver', 'Toyota', 'red car remote fob'),
          seen('umbrella', 'black', 'Totes', 'bent spoke'),
          seen('water bottle', 'teal', 'Hydro Flask', 'dent at the base'),
          seen('laptop', 'silver', 'Dell', 'Python logo sticker'),
        ]) {
          await handInAndPublish(vision: vision);
        }
        await handInAndPublish();
        LossField sure(LossFieldType field, String value) =>
            LossField(field: field, value: value, sure: true);
        final filed = await search.file(
          as(_seeker).build(),
          text: '',
          fields: [
            sure(LossFieldType.category, 'backpack'),
            sure(LossFieldType.colour, 'navy'),
            sure(LossFieldType.brand, 'North Face'),
            sure(LossFieldType.marks, 'concert sticker'),
            sure(LossFieldType.place, 'Snell Library'),
          ],
        );
        expect(filed.items, isNotEmpty);

        // Another bag: close enough to clear the floor, not enough to stand
        // out from what is listed.
        final other = await handInAndPublish(
          vision: seen('duffel bag', 'black', 'JanSport', 'keychain on zip'),
        );
        final r = await report(filed.reportId);
        final (pool, _) = await matchCandidates(
          server(),
          model: HashingEmbedder().model,
        );
        expect(
          relevance(
            MatchQuery(text: r.textVector, image: r.imageVector),
            pool.singleWhere((c) => c.itemId == other),
          ),
          greaterThanOrEqualTo(relevanceFloor),
          reason: 'the floor alone would have alerted',
        );
        expect(r.alertedAt, isNull);

        await handInAndPublish();
        expect((await report(filed.reportId)).alertedAt, isNotNull);
      });

      test('a closed report is not re-matched', () async {
        final filed = await search.file(
          as(_seeker).build(),
          text: _description,
          fields: [],
        );
        await endpoints.search.closeLossReport(as(_seeker), filed.reportId);
        await handInAndPublish();
        expect((await report(filed.reportId)).alertedAt, isNull);
        expect((await report(filed.reportId)).state, LossReportState.closed);
      });

      test('an alert never reopens a report closed meanwhile', () async {
        final filed = await search.file(
          as(_seeker).build(),
          text: _description,
          fields: [],
        );
        final readEarlier = await report(filed.reportId);
        await endpoints.search.closeLossReport(as(_seeker), filed.reportId);

        expect(await markAlerted(server(), [readEarlier]), isEmpty);
        final r = await report(filed.reportId);
        expect(r.state, LossReportState.closed);
        expect(r.alertedAt, isNull);
      });

      test('only the seeker can close their report', () async {
        final filed = await search.file(
          as(_seeker).build(),
          text: _description,
          fields: [],
        );
        await expectLater(
          endpoints.search.closeLossReport(as(_finder), filed.reportId),
          throwsA(isA<LossReportRejected>()),
        );
      });
    });

    /// Hands in, claims and releases an item; returns (item, report).
    Future<(int, int)> released() async {
      final item = await handInAndPublish();
      final filed = await search.file(
        as(_seeker).build(),
        text: _description,
        fields: [],
      );
      final claims = Claims(as(_seeker).build());
      final view = await claims.open(filed.reportId, item);
      await claims.answer(
        view.claimId,
        ['a band sticker', 'frayed strap', 'North Face'],
        GradeAgent(_Json({'result': 'consistent'})),
      );
      await endpoints.admin.release(
        admin(),
        view.claimId,
        possessionProof: false,
      );
      return (item, filed.reportId);
    }

    test('a release closes the owner\'s report', () async {
      final (_, reportId) = await released();
      final r = await report(reportId);
      expect(r.state, LossReportState.closed);
      expect(r.closedAt, isNotNull);
    });

    group('retention', () {
      test('servers starting at once queue one run, not one each', () async {
        final pod = Serverpod.instance;
        await Future.wait([
          for (var i = 0; i < 4; i++)
            RetentionCall.schedule(pod, after: const Duration(hours: 1)),
        ]);
        final queued = await server().db.unsafeQuery(
          'SELECT count(*) FROM serverpod_future_call WHERE name = @name',
          parameters: QueryParameters.named({'name': RetentionCall.callName}),
        );
        expect(queued.first.first, 1);
      });

      test(
        'photos and sealed detail go 30 days after release; records stay',
        () async {
          final (item, reportId) = await released();
          final s = server();
          final sealed = await ScopedSession(
            s,
            scope: SessionScope.admin,
          ).itemSealed(item);
          final photoKeys = sealed!.sharpImageKeys!;
          final view = (await ScopedSession(
            s,
            scope: SessionScope.admin,
          ).itemPublic(item))!;

          final early = await runRetention(
            s,
            now: DateTime.now().add(const Duration(days: 10)),
          );
          expect(early.itemsPurged, 0);

          final late = await runRetention(
            s,
            now: DateTime.now().add(const Duration(days: 31)),
          );
          expect(late.itemsPurged, 1);
          expect(late.reportsPurged, 1, reason: 'the closed owner\'s report');

          for (final key in photoKeys) {
            expect(
              await s.storage.fileExists(storageId: 'private', path: key),
              isFalse,
            );
          }
          expect(
            await s.storage.fileExists(
              storageId: 'public',
              path: view.blurredImageKey!,
            ),
            isFalse,
          );
          final admin = ScopedSession(s, scope: SessionScope.admin);
          expect(await admin.itemSealed(item), isNull);
          expect(await admin.itemPublic(item), isNull);
          expect((await admin.item(item))!.purgedAt, isNotNull);
          expect(
            await ClaimDecision.db.count(s),
            1,
            reason: 'the record stays',
          );
          final itemLog = await AuditLog.db.find(
            s,
            where: (t) => t.entity.equals('item') & t.entityId.equals(item),
          );
          expect(
            itemLog.map((e) => e.reason),
            contains(startsWith('photos and sealed detail deleted')),
          );

          final r = await report(reportId);
          expect(r.purgedAt, isNotNull);
          expect(r.textVector, isNull);
        },
      );

      test('an open report is closed and purged after 180 days', () async {
        final filed = await search.file(
          as(_seeker).build(),
          text: _description,
          fields: [],
          photo: base64Decode(_photo),
        );
        final key = (await report(filed.reportId)).photoKey!;
        await runRetention(
          server(),
          now: DateTime.now().add(const Duration(days: 181)),
        );
        final r = await report(filed.reportId);
        expect(r.state, LossReportState.closed);
        expect(r.photoKey, isNull);
        expect(
          await server().storage.fileExists(storageId: 'private', path: key),
          isFalse,
        );
      });

      test(
        'items past 90 days are due for disposal; staff confirm it',
        () async {
          final item = await handInAndPublish();
          final row = (await Item.db.findById(server(), item))!;
          expect(dueForDisposal(row, DateTime.now()), isFalse);
          expect(
            dueForDisposal(row, DateTime.now().add(const Duration(days: 91))),
            isTrue,
          );

          await endpoints.admin.disposeItem(admin(), item, note: 'donated');
          final after = (await Item.db.findById(server(), item))!;
          expect(after.status, ItemStatus.disposed);
          expect(after.purgedAt, isNotNull);
          final log = await AuditLog.db.find(
            server(),
            where: (t) => t.entity.equals('item') & t.entityId.equals(item),
          );
          expect(log.map((e) => e.toState), contains('disposed'));
        },
      );

      test('a released item cannot be disposed of', () async {
        final (item, _) = await released();
        await expectLater(
          endpoints.admin.disposeItem(admin(), item),
          throwsA(isA<ClaimRejected>()),
        );
      });
    });

    group('export', () {
      test(
        'only the allowed columns, never sealed text, no formulas',
        () async {
          final item = await handInAndPublish();
          await endpoints.admin.setBin(admin(), item, '=HYPERLINK("x")');

          final csv = await endpoints.admin.exportItemsCsv(admin());
          final lines = const LineSplitter().convert(csv);
          expect(lines.first, exportColumns.join(','));
          for (final sealed in ['North Face', 'concert', 'frayed', 'Snell']) {
            expect(csv, isNot(contains(sealed)));
          }
          expect(csv, contains('"\'=HYPERLINK(""x"")"'));
        },
      );
    });

    group('console', () {
      test('is staff-only', () async {
        await expectLater(
          endpoints.admin.overview(as(_seeker)),
          throwsA(isA<ServerpodInsufficientAccessException>()),
        );
        await expectLater(
          endpoints.admin.exportItemsCsv(as(_seeker)),
          throwsA(isA<ServerpodInsufficientAccessException>()),
        );
      });

      test('shows sealed text and counts, but no sharp photos', () async {
        final item = await handInAndPublish();
        final stuck = await endpoints.intake.submitFound(
          as(_finder, {Scope.admin}),
          photos: [_photo, _photo, _photo],
          category: 'Keys',
          flags: [],
          location: 'Cafe',
        );

        final overview = await endpoints.admin.overview(admin());
        expect(overview.receivedNotListed, greaterThanOrEqualTo(1));

        final received = await endpoints.admin.items(admin(), 'received');
        expect(received.map((v) => v.id), contains(stuck));
        expect(received.map((v) => v.id), isNot(contains(item)));

        final view = await endpoints.admin.item(admin(), item);
        expect(view.features.join(' '), contains('concert sticker'));
        expect(view.blurredImageUrl, isNotNull);
        expect(
          (await endpoints.admin.item(admin(), stuck)).analysis,
          isNull,
          reason: 'not read yet',
        );

        // How the AI read it, and what it is searched by.
        final read = view.analysis!;
        expect(read.photos, 3);
        expect(read.model, isNotNull);
        expect(read.skill, startsWith('intake-vision-bags@'));
        expect(read.brand, 'The North Face');
        expect(read.colours, ['navy']);
        expect(
          read.seen.map((d) => d.detail),
          contains('sticker: faded concert sticker, lower back panel'),
        );
        expect(read.searchText, contains('place: Snell Library'));
        expect(read.searchText, contains('brand: The North Face'));
        expect(read.searchModel, 'hashing-test');
        expect(read.photoSearch, isTrue);
        expect(
          '${view.toJsonForProtocol()}',
          isNot(contains('items/')),
          reason: 'storage paths of sharp photos never leave the server',
        );
      });

      test('listing an item is audited', () async {
        final item = await handInAndPublish();
        final log = await AuditLog.db.find(
          server(),
          where: (t) => t.entity.equals('item') & t.entityId.equals(item),
        );
        expect(
          [for (final e in log) (e.fromState, e.toState)],
          contains(('received', 'active')),
        );
      });

      test('a listed item is not sent through vision again', () async {
        // That would rewrite the sealed detail its claims are graded on.
        final item = await handInAndPublish();
        await expectLater(
          endpoints.admin.retryPipeline(admin(), item),
          throwsA(isA<ClaimRejected>()),
        );
      });

      test('setting a bin is audited', () async {
        final item = await handInAndPublish();
        final view = await endpoints.admin.setBin(admin(), item, ' B-12 ');
        expect(view.bin, 'B-12');
        final log = await AuditLog.db.find(
          server(),
          where: (t) => t.entity.equals('item') & t.entityId.equals(item),
        );
        expect(log.map((e) => e.reason), contains('bin B-12'));
      });
    });

    group('lookalike questions', () {
      test('a detail another listed item shares is left out, and why is '
          'recorded', () async {
        // Listed first: the same sticker, nothing else in common.
        await handInAndPublish(
          vision: _Json({
            for (final e in _vision.reply.entries)
              if (e.key != 'brand') e.key: e.value,
            'distinguishing': [_vision.reply['distinguishing'][0]],
          }),
        );
        final item = await handInAndPublish(
          vision: _Json({
            ..._vision.reply,
            'distinguishing': [
              ..._vision.reply['distinguishing'],
              {
                'kind': 'attachment',
                'feature': 'keychain',
                'detail': 'brass bottle opener on the main zip',
                'visibility': 'clear',
              },
            ],
          }),
        );
        final filed = await search.file(
          as(_seeker).build(),
          text: _description,
          fields: [],
        );
        final opened = await Claims(as(_seeker).build()).open(
          filed.reportId,
          item,
        );
        final challenge = (await Challenge.db.findFirstRow(
          server(),
          where: (t) => t.claimId.equals(opened.claimId),
        ))!;
        expect(challenge.featureKeys, isNot(contains('marking')));
        expect(challenge.featureKeys, hasLength(3));
        expect(challenge.selection, 'lookalike/1, 1 similar items');
      });
    });

    group('private details staff add', () {
      // Nothing to see: no distinguishing feature, no brand.
      final plain = _Json({
        for (final e in _vision.reply.entries)
          if (e.key != 'brand') e.key: e.value,
        'distinguishing': [],
      });

      test('are sealed, audited and shown with who added them', () async {
        final item = await handInAndPublish();
        final view = await endpoints.admin.addPrivateDetail(
          admin(),
          item,
          'damage',
          '  scratch across the base  ',
        );
        final added = view.privateDetails.single;
        expect(added.detail, 'scratch across the base');
        expect(added.kind, 'damage');
        expect(added.question, startsWith('Describe any damage'));
        expect(added.addedBy, isNotEmpty);

        final log = await AuditLog.db.find(
          server(),
          where: (t) => t.entity.equals('item') & t.entityId.equals(item),
        );
        expect(
          log.map((e) => e.reason),
          contains('private detail ${added.id} added (damage)'),
        );
        expect(
          log.map((e) => e.reason).join(' '),
          isNot(contains('scratch')),
          reason: 'the log says a detail was added, never what it is',
        );
        final seen = (await endpoints.items.getById(as(_seeker), item))!;
        expect('${seen.toJsonForProtocol()}', isNot(contains('scratch')));

        final removed = await endpoints.admin.removePrivateDetail(
          admin(),
          item,
          added.id,
        );
        expect(removed.privateDetails, isEmpty);
      });

      test('are staff-only and checked', () async {
        final item = await handInAndPublish();
        await expectLater(
          endpoints.admin.addPrivateDetail(
            as(_seeker),
            item,
            'damage',
            'x y z',
          ),
          throwsA(isA<ServerpodInsufficientAccessException>()),
        );
        await expectLater(
          endpoints.admin.addPrivateDetail(admin(), item, 'colour', 'navy'),
          throwsA(isA<ClaimRejected>()),
        );
        await expectLater(
          endpoints.admin.addPrivateDetail(admin(), item, 'damage', ' a '),
          throwsA(isA<ClaimRejected>()),
        );
      });

      test('make an item the photos said little about checkable', () async {
        final item = await handInAndPublish(vision: plain);
        expect(
          (await endpoints.admin.item(admin(), item)).unverifiable,
          isTrue,
        );

        await endpoints.admin.addPrivateDetail(
          admin(),
          item,
          'damage',
          'dent near the bottom zip',
        );
        final view = await endpoints.admin.addPrivateDetail(
          admin(),
          item,
          'writing',
          'initials K.L. inside the flap',
        );
        expect(view.unverifiable, isFalse);

        final filed = await search.file(
          as(_seeker).build(),
          text: _description,
          fields: [],
        );
        final challenge = await Claims(
          as(_seeker).build(),
        ).open(filed.reportId, item);
        expect(challenge.unverifiable, isFalse);
        expect(challenge.questions, hasLength(2));

        final fewer = await endpoints.admin.removePrivateDetail(
          admin(),
          item,
          view.privateDetails.first.id,
        );
        expect(fewer.unverifiable, isTrue);
      });

      test("never change what an earlier claim was asked", () async {
        final item = await handInAndPublish();
        final filed = await search.file(
          as(_seeker).build(),
          text: _description,
          fields: [],
        );
        final claims = Claims(as(_seeker).build());
        final opened = await claims.open(filed.reportId, item);

        // Added after the claim opened, to a kind it asks about.
        await endpoints.admin.addPrivateDetail(
          admin(),
          item,
          'marking',
          'a second sticker under the flap',
        );
        await claims.answer(
          opened.claimId,
          ['a band sticker', 'frayed strap', 'North Face'],
          GradeAgent(_Json({'result': 'consistent'})),
        );

        final packet = await endpoints.admin.evidencePacket(
          admin(),
          opened.claimId,
        );
        expect(
          packet.answers.map((a) => a.sealedDetail).join(' '),
          isNot(contains('second sticker')),
        );
        expect(packet.answers.map((a) => a.source).toSet(), {
          'intake-vision',
        });
      });

      test('a claim built on them is graded on them', () async {
        final item = await handInAndPublish(vision: plain);
        for (final (kind, detail) in [
          ('damage', 'dent near the bottom zip'),
          ('writing', 'initials K.L. inside the flap'),
        ]) {
          await endpoints.admin.addPrivateDetail(admin(), item, kind, detail);
        }
        final filed = await search.file(
          as(_seeker).build(),
          text: _description,
          fields: [],
        );
        final claims = Claims(as(_seeker).build());
        final opened = await claims.open(filed.reportId, item);
        // Staff remove one after the claim opened: its question stands.
        final view = await endpoints.admin.item(admin(), item);
        await endpoints.admin.removePrivateDetail(
          admin(),
          item,
          view.privateDetails.first.id,
        );

        final answered = await claims.answer(
          opened.claimId,
          ['a dent by the zip', 'K.L. written inside'],
          GradeAgent(_Json({'result': 'consistent'})),
        );
        expect(answered.status, ClaimStatus.inReview);
        final packet = await endpoints.admin.evidencePacket(
          admin(),
          opened.claimId,
        );
        expect(packet.passed, isTrue);
        expect(
          packet.answers.map((a) => a.sealedDetail),
          containsAll([
            'dent near the bottom zip',
            'initials K.L. inside the flap',
          ]),
        );
        expect(
          packet.answers.map((a) => a.source),
          everyElement(startsWith('staff, ')),
        );
      });

      test('are deleted with the rest of the sealed detail', () async {
        final (item, _) = await released();
        await endpoints.admin.addPrivateDetail(
          admin(),
          item,
          'damage',
          'scratch across the base',
        );
        await runRetention(
          server(),
          now: DateTime.now().add(const Duration(days: 31)),
        );
        expect(
          await StaffDetail.db.count(
            server(),
            where: (t) => t.itemId.equals(item),
          ),
          0,
        );
      });
    });

    group('inventory search', () {
      Console desk(String user) => Console(as(user, {Scope.admin}).build());
      Set<int> ids(InventorySearch r) => {for (final v in r.items) v.id};
      Set<int> byWords(InventorySearch r) => {
        for (final v in r.items)
          if (!r.byAi.contains(v.id)) v.id,
      };
      final ai = LossSearch(HashingEmbedder());

      test('finds what is written down, at every desk, without AI', () async {
        await joinDesk(server(), _snellStaff, snell);
        final item = await handInAndPublish();
        final keys = await endpoints.intake.submitFound(
          as(_finder, {Scope.admin}),
          photos: [_photo, _photo, _photo],
          category: 'Keys',
          flags: [],
          location: 'Cafe',
        );

        // No Gemini in tests: the words still search, and staff are told.
        final found = await desk(_admin).inventory('Backpacks');
        expect(ids(found), {item});
        expect(found.note, contains('word matches only'));
        expect(ids(await desk(_admin).inventory('keys')), {keys});
        expect(ids(await desk(_admin).inventory('#$item')), {item});
        expect(ids(await desk(_admin).inventory('wallet')), isEmpty);

        // The desk holding it searches its whole record.
        final mine = await desk(_admin).inventory('north face sticker');
        expect(ids(mine), {item});
        expect(mine.items.single.seesDetails, isTrue);

        // Another desk finds it by what any desk sees, and learns only
        // where it is.
        final theirs = (await desk(
          _snellStaff,
        ).inventory('navy backpack')).items.single;
        expect(theirs.id, item);
        expect(theirs.heldAt, marino);
        expect(theirs.colour, 'navy');
        expect(theirs.seesDetails, isFalse);
        expect(theirs.features, isEmpty);
        expect(
          ids(await desk(_snellStaff).inventory('north face sticker')),
          isEmpty,
          reason: 'its brand and sticker are sealed at Marino',
        );
      });

      test('the AI finds what the words miss, from words or a photo', () async {
        final item = await handInAndPublish();
        final words =
            await desk(
              _admin,
            ).inventory(
              'navy North Face rucksack, faded concert sticker',
              search: ai,
            );
        expect(byWords(words), isEmpty, reason: 'nothing says rucksack');
        expect(words.byAi, [item]);
        expect(words.note, isNull);

        final photo = await desk(
          _admin,
        ).inventory('', photo: base64Decode(_photo), search: ai);
        expect(photo.byAi, [item]);

        // Found by both: listed once, as a word match.
        final both = await desk(_admin).inventory('navy backpack', search: ai);
        expect(both.items.map((v) => v.id), [item]);
        expect(both.byAi, isEmpty);
      });

      test('only holds what is still at a desk', () async {
        final item = await handInAndPublish();
        final row = (await Item.db.findById(server(), item))!;
        await Item.db.updateRow(
          server(),
          row.copyWith(status: ItemStatus.disposed),
        );
        expect(ids(await desk(_admin).inventory('backpack')), isEmpty);
      });

      test('is staff-only', () async {
        await expectLater(
          endpoints.admin.searchInventory(as(_seeker), 'backpack'),
          throwsA(isA<ServerpodInsufficientAccessException>()),
        );
      });
    });
  });
}
