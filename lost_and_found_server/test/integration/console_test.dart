import 'dart:convert';

import 'package:image/image.dart' as img;
import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/seal/seal.dart';
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:lost_and_found_server/src/services/agents/grade/grade_agent.dart';
import 'package:lost_and_found_server/src/services/agents/intake_vision/intake_vision_agent.dart';
import 'package:lost_and_found_server/src/services/claims.dart';
import 'package:lost_and_found_server/src/services/export.dart';
import 'package:lost_and_found_server/src/services/intake_vision_call.dart';
import 'package:lost_and_found_server/src/services/loss_search.dart';
import 'package:lost_and_found_server/src/services/retention.dart';
import 'package:serverpod/serverpod.dart';
import 'package:lost_and_found_server/src/services/agent_access.dart';
import 'package:test/test.dart';

import '../support/hashing_embedder.dart';
import 'test_tools/serverpod_test_tools.dart';

const _finder = '20000000-0000-4000-8000-000000000001';
const _seeker = '20000000-0000-4000-8000-000000000002';
const _admin = '20000000-0000-4000-8000-000000000003';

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

    Future<int> handInAndPublish() async {
      final id = await endpoints.intake.submitFound(
        as(_finder),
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
        agent: IntakeVisionAgent(_vision),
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
              path: view.blurredImageKey,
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
          as(_finder),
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
  });
}
