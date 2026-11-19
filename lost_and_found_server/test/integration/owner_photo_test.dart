import 'dart:convert';

import 'package:image/image.dart' as img;
import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/seal/seal.dart';
import 'package:lost_and_found_server/src/services/match_notes.dart';
import 'package:lost_and_found_server/src/services/agent_access.dart';
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:lost_and_found_server/src/services/agents/grade/grade_agent.dart';
import 'package:lost_and_found_server/src/services/agents/intake_vision/intake_vision_agent.dart';
import 'package:lost_and_found_server/src/services/agents/photo_check/photo_check_agent.dart';
import 'package:lost_and_found_server/src/services/claims.dart';
import 'package:lost_and_found_server/src/services/intake_vision_call.dart';
import 'package:lost_and_found_server/src/services/loss_search.dart';
import 'package:lost_and_found_server/src/services/photo_check_call.dart';
import 'package:lost_and_found_server/src/services/retention.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import '../support/hashing_embedder.dart';
import '../support/desks.dart';
import 'test_tools/serverpod_test_tools.dart';

const _finder = '30000000-0000-4000-8000-000000000001';
const _owner = '30000000-0000-4000-8000-000000000002';
const _other = '30000000-0000-4000-8000-000000000003';
const _admin = '30000000-0000-4000-8000-000000000004';

/// Answers every call with [reply], and counts the calls.
class _Json implements JsonModel {
  _Json(this.reply);
  final Map<String, dynamic> reply;
  var calls = 0;

  @override
  Future<Map<String, dynamic>> generateJson({
    required String model,
    required String system,
    required List<Map<String, dynamic>> parts,
    required Map<String, dynamic> schema,
    double temperature = 0.2,
    ThinkingLevel? thinking,
  }) async {
    calls++;
    return reply;
  }
}

final _vision = _Json({
  'category': ['backpack'],
  'colours': [
    {'name': 'navy', 'visibility': 'clear'},
  ],
  'brand': {
    'value': 'The North Face',
    'visible_where': 'strap',
    'visibility': 'clear',
  },
  'condition': {'wear': 'moderate', 'notes': ''},
  'distinguishing': [
    {
      'kind': 'marking',
      'feature': 'sticker',
      'detail': 'faded concert sticker, lower back panel',
      'visibility': 'clear',
    },
    {
      'kind': 'damage',
      'feature': 'strap',
      'detail': 'left strap frayed near the buckle',
      'visibility': 'clear',
    },
  ],
  'text_visible': [],
  'contents_visible': [],
  'uncertain': [],
  'pii_frames': [],
});

String _jpeg({String? takenAt}) {
  final image = img.fill(
    img.Image(width: 400, height: 300),
    color: img.ColorRgb8(20, 30, 70),
  );
  if (takenAt != null) image.exif.exifIfd['DateTimeOriginal'] = takenAt;
  return base64Encode(img.encodeJpg(image));
}

const _description = 'navy North Face backpack, concert sticker, Snell Library';

void main() {
  withServerpod('Owner photos and match notes (M10b)', (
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

    late int item;

    setUp(() async {
      item = await endpoints.intake.submitFound(
        as(_finder, {Scope.admin}),
        photos: [_jpeg(), _jpeg(), _jpeg()],
        category: 'Bag/Backpack',
        flags: [],
        location: 'Snell Library',
      );
      await IntakeVisionCall.process(
        server(),
        IntakeJob(
          itemId: item,
          category: 'Bag/Backpack',
          location: 'Snell Library',
          attempt: 0,
        ),
        agent: IntakeVisionAgent(_vision),
        embedder: HashingEmbedder(),
      );
    });

    /// [user]'s report, which was shown the item.
    Future<int> reportBy(
      String user, {
      List<LossField> fields = const [],
      DateTime? lostAt,
    }) async {
      final filed = await search.file(
        as(user).build(),
        text: _description,
        fields: fields,
        lostAt: lostAt,
      );
      expect(filed.items.map((i) => i.id), contains(item));
      return filed.reportId;
    }

    /// [user] claims the item and passes the questions.
    Future<int> claimBy(
      String user, {
      List<LossField> fields = const [],
    }) async {
      final claims = Claims(as(user).build());
      final view = await claims.open(
        await reportBy(user, fields: fields),
        item,
      );
      await claims.answer(
        view.claimId,
        ['a concert sticker', 'frayed strap', 'North Face'],
        GradeAgent(_Json({'result': 'consistent'})),
      );
      return view.claimId;
    }

    Future<PhotoCheck?> checkOf(int claimId) => PhotoCheck.db.findFirstRow(
      server(),
      where: (t) => t.claimId.equals(claimId),
    );

    Future<void> runCheck(int claimId, JsonModel model) =>
        PhotoCheckCall.process(
          server(),
          PhotoCheckJob(claimId: claimId, attempt: 0),
          agent: PhotoCheckAgent(model),
        );

    late _Json checker;
    setUp(
      () => checker = _Json({
        'checks': [
          {'detail': 0, 'result': 'matches'},
          {'detail': 1, 'result': 'matches'},
          {'detail': 2, 'result': 'cant_tell'},
          {'detail': 3, 'result': 'differs'},
        ],
      }),
    );

    group("the owner's own photo", () {
      test('is stored privately, checked in the background and shown to '
          'staff only', () async {
        final claimId = await claimBy(_owner);
        final before = await endpoints.admin.evidencePacket(admin(), claimId);
        expect(before.photoCheck, isNull);

        await endpoints.claim.addOwnerPhoto(
          as(_owner),
          claimId,
          _jpeg(takenAt: '2025:03:14 10:22:01'),
        );
        final stored = (await checkOf(claimId))!;
        expect(stored.status, PhotoCheckStatus.pending);
        expect(stored.takenAt, DateTime.utc(2025, 3, 14, 10, 22, 1));
        expect(stored.photoKey, startsWith('claims/'));
        expect(
          await server().storage.fileExists(
            storageId: 'private',
            path: stored.photoKey!,
          ),
          isTrue,
        );
        final waiting = await endpoints.admin.evidencePacket(admin(), claimId);
        expect(waiting.photoCheck!.status, PhotoCheckStatus.pending);
        expect(waiting.photoCheck!.rows, isEmpty);

        await runCheck(claimId, checker);
        expect(checker.calls, 1);

        final packet = await endpoints.admin.evidencePacket(admin(), claimId);
        final check = packet.photoCheck!;
        expect(check.status, PhotoCheckStatus.done);
        expect(
          [for (final r in check.rows) '${r.detail} = ${r.result.name}'],
          [
            'main colour: navy = matches',
            'sticker: faded concert sticker, lower back panel = matches',
            'strap: left strap frayed near the buckle = cantTell',
            'brand: The North Face (strap) = differs',
          ],
        );
        expect(check.takenNote, contains('anyone can edit'));
        expect(packet.tier, before.tier, reason: 'the tier never moves');
        expect(packet.tierReason, before.tierReason);
        expect(
          '${packet.toJsonForProtocol()}',
          isNot(contains('claims/')),
          reason: 'the photo itself never leaves the server',
        );
        final row = (await checkOf(claimId))!;
        expect(row.model, isNotEmpty);
        expect(row.prompt, PhotoCheckAgent.promptVersion);

        final mine = await endpoints.claim.myClaims(as(_owner));
        final seen = jsonEncode([for (final c in mine) c.toJson()]);
        for (final word in ['navy', 'matches', 'differs', 'photo']) {
          expect(
            seen,
            isNot(contains(word)),
            reason: 'nothing for the claimant',
          );
        }

        final log = await AuditLog.db.find(
          server(),
          where: (t) => t.entity.equals('claim') & t.entityId.equals(claimId),
        );
        expect(log.map((e) => e.reason), contains('owner photo added'));
      });

      test('one per claim, only your own, only before a decision', () async {
        final claimId = await claimBy(_owner);
        await expectLater(
          endpoints.claim.addOwnerPhoto(as(_other), claimId, _jpeg()),
          throwsA(
            isA<ClaimRejected>().having(
              (e) => e.reason,
              'reason',
              contains('isn’t yours'),
            ),
          ),
        );
        await expectLater(
          endpoints.claim.addOwnerPhoto(
            as(_owner),
            claimId,
            base64Encode(utf8.encode('not a photo')),
          ),
          throwsA(isA<ClaimRejected>()),
        );
        await endpoints.claim.addOwnerPhoto(as(_owner), claimId, _jpeg());
        await expectLater(
          endpoints.claim.addOwnerPhoto(as(_owner), claimId, _jpeg()),
          throwsA(
            isA<ClaimRejected>().having(
              (e) => e.reason,
              'reason',
              contains('already has a photo'),
            ),
          ),
        );

        final turnedDown = await claimBy(_other);
        await endpoints.admin.reject(admin(), turnedDown, reason: 'no');
        await expectLater(
          endpoints.claim.addOwnerPhoto(as(_other), turnedDown, _jpeg()),
          throwsA(
            isA<ClaimRejected>().having(
              (e) => e.reason,
              'reason',
              contains('already been decided'),
            ),
          ),
        );
        expect(await checkOf(turnedDown), isNull);
      });

      test('can be added while the claim waits for answers, or when there '
          'were no questions to answer', () async {
        final claims = Claims(as(_owner).build());
        final view = await claims.open(await reportBy(_owner), item);
        await endpoints.claim.addOwnerPhoto(as(_owner), view.claimId, _jpeg());
        expect((await checkOf(view.claimId))!.status, PhotoCheckStatus.pending);
      });

      test('a check that cannot run leaves the decision to staff', () async {
        final claimId = await claimBy(_owner);
        await endpoints.claim.addOwnerPhoto(as(_owner), claimId, _jpeg());
        await failPhotoCheck(server(), claimId);
        final packet = await endpoints.admin.evidencePacket(admin(), claimId);
        expect(packet.photoCheck!.status, PhotoCheckStatus.failed);
        expect(packet.photoCheck!.rows, isEmpty);
        expect(packet.photoCheck!.takenNote, 'The photo carries no date.');

        // A late retry finds nothing pending: no call, nothing changed.
        await runCheck(claimId, checker);
        expect(checker.calls, 0);
        expect((await checkOf(claimId))!.status, PhotoCheckStatus.failed);
      });

      test('the decision records what the check showed', () async {
        final claimId = await claimBy(_owner);
        await endpoints.claim.addOwnerPhoto(as(_owner), claimId, _jpeg());
        await runCheck(claimId, checker);
        await endpoints.admin.release(admin(), claimId, possessionProof: false);
        final decision = (await ClaimDecision.db.findFirstRow(
          server(),
          where: (t) => t.claimId.equals(claimId),
        ))!;
        final transcript = jsonDecode(decision.transcript) as Map;
        expect(transcript['answers'], hasLength(3));
        expect(transcript['photo_check']['status'], 'done');
        expect(
          transcript['photo_check']['rows'][0],
          {'detail': 'main colour: navy', 'result': 'matches'},
        );
        expect(transcript['match_notes']['rules'], matchNotesVersion);
      });

      test('goes 30 days after the release; what it showed stays', () async {
        final claimId = await claimBy(_owner);
        await endpoints.claim.addOwnerPhoto(as(_owner), claimId, _jpeg());
        await runCheck(claimId, checker);
        final key = (await checkOf(claimId))!.photoKey!;
        await endpoints.admin.release(admin(), claimId, possessionProof: false);

        await runRetention(
          server(),
          now: DateTime.now().add(const Duration(days: 31)),
        );
        final purged = (await checkOf(claimId))!;
        expect(purged.photoKey, isNull);
        expect(purged.purgedAt, isNotNull);
        expect(purged.results, hasLength(4), reason: 'the record stays (I6)');
        expect(
          await server().storage.fileExists(storageId: 'private', path: key),
          isFalse,
        );
        final packet = await endpoints.admin.evidencePacket(admin(), claimId);
        expect(packet.photoCheck!.purged, isTrue);
        expect(packet.photoCheck!.rows, hasLength(4));
      });

      test('goes when the item is disposed of, while the claimant\'s report '
          'stays', () async {
        final claimId = await claimBy(_owner);
        await endpoints.claim.addOwnerPhoto(as(_owner), claimId, _jpeg());
        final key = (await checkOf(claimId))!.photoKey!;
        await endpoints.admin.disposeItem(admin(), item, note: 'donated');

        expect((await checkOf(claimId))!.photoKey, isNull);
        expect(
          await server().storage.fileExists(storageId: 'private', path: key),
          isFalse,
        );
        final claim = (await Claim.db.findById(server(), claimId))!;
        final report = (await LossReport.db.findById(
          server(),
          claim.reportId,
        ))!;
        expect(report.purgedAt, isNull, reason: 'only the item was purged');
      });

      test("goes with the claimant's report when that is purged", () async {
        final claimId = await claimBy(_owner);
        await endpoints.claim.addOwnerPhoto(as(_owner), claimId, _jpeg());
        final key = (await checkOf(claimId))!.photoKey!;
        await runRetention(
          server(),
          now: DateTime.now().add(const Duration(days: 181)),
        );
        expect((await checkOf(claimId))!.photoKey, isNull);
        expect(
          await server().storage.fileExists(storageId: 'private', path: key),
          isFalse,
        );
        // Purged before it was checked: nothing left to check.
        await runCheck(claimId, checker);
        expect((await checkOf(claimId))!.status, PhotoCheckStatus.pending);
        expect(checker.calls, 0);
      });
    });

    test('the finder cannot claim the item they handed in', () async {
      final report = await reportBy(_finder);
      await expectLater(
        Claims(as(_finder).build()).open(report, item),
        throwsA(
          isA<ClaimRejected>().having(
            (e) => e.reason,
            'reason',
            contains('handed this item in'),
          ),
        ),
      );
      expect(
        await Claim.db.count(
          server(),
          where: (t) => t.itemId.equals(item),
        ),
        0,
      );
    });

    group('match notes', () {
      final fields = [
        LossField(field: LossFieldType.colour, value: 'dark blue', sure: true),
        LossField(field: LossFieldType.brand, value: 'JanSport', sure: false),
        LossField(
          field: LossFieldType.marks,
          value: 'concert sticker, a keyring',
          sure: true,
        ),
      ];

      test('are in the evidence packet and never move the tier', () async {
        final plain = await claimBy(_other);
        final withFields = await claimBy(_owner, fields: fields);
        final packet = await endpoints.admin.evidencePacket(
          admin(),
          withFields,
        );
        // The details they filled in first, then what their own words add.
        expect(
          [
            for (final n in packet.matchNotes.take(4))
              '${n.field} "${n.said}" ${n.outcome.name}'
                  '${n.sure ? '' : ' (not sure)'}',
          ],
          [
            'colour "dark blue" agrees',
            'brand "JanSport" differs (not sure)',
            'marks "concert sticker" agrees',
            'marks "a keyring" notOnRecord',
          ],
        );
        expect(
          packet.matchNotes.where((n) => n.field == 'colour'),
          hasLength(1),
          reason: 'a detail they filled in is not compared again',
        );
        // Words alone are compared too.
        final other = await endpoints.admin.evidencePacket(admin(), plain);
        expect(
          {for (final n in other.matchNotes) n.field: n.outcome},
          containsPair('category', MatchOutcome.agrees),
        );
        expect(packet.tier, other.tier);
      });

      test('the Reports view: open reports, what each was shown, notes and '
          'claims', () async {
        final report = await reportBy(_owner, fields: fields);
        final open = await endpoints.admin.openReports(admin());
        final view = open.singleWhere((r) => r.reportId == report);
        expect(view.text, _description);
        expect(view.shown, greaterThanOrEqualTo(1));
        expect(view.fields, hasLength(3));

        var matches = await endpoints.admin.reportMatches(admin(), report);
        final match = matches.items.singleWhere((m) => m.itemId == item);
        expect(match.claimId, isNull);
        expect(match.location, 'Snell Library');
        expect(match.blurredImageUrl, isNotNull);
        expect(
          match.notes.take(4).map((n) => n.outcome.name),
          ['agrees', 'differs', 'agrees', 'notOnRecord'],
        );

        final claim = await Claims(as(_owner).build()).open(report, item);
        matches = await endpoints.admin.reportMatches(admin(), report);
        expect(
          matches.items.singleWhere((m) => m.itemId == item).claimId,
          claim.claimId,
        );
        await expectLater(
          endpoints.admin.reportMatches(admin(), 999999),
          throwsA(isA<ClaimRejected>()),
        );
      });

      test('are staff-only, and the seeker sees nothing new', () async {
        final report = await reportBy(_owner, fields: fields);
        await expectLater(
          endpoints.admin.openReports(as(_owner)),
          throwsA(isA<ServerpodInsufficientAccessException>()),
        );
        await expectLater(
          endpoints.admin.reportMatches(as(_owner), report),
          throwsA(isA<ServerpodInsufficientAccessException>()),
        );
        final again = await search.searchAgain(as(_owner).build(), report);
        expect(again.items.map((i) => i.id), contains(item));
        final seen = jsonEncode(again.toJson());
        for (final word in ['agrees', 'differs', 'notOnRecord', 'concert']) {
          expect(seen, isNot(contains(word)));
        }
      });
    });
  });
}
