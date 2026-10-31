import 'dart:convert';

import 'package:image/image.dart' as img;
import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:lost_and_found_server/src/services/agents/grade/grade_agent.dart';
import 'package:lost_and_found_server/src/services/agents/intake_vision/intake_vision_agent.dart';
import 'package:lost_and_found_server/src/services/claims.dart';
import 'package:lost_and_found_server/src/services/intake_vision_call.dart';
import 'package:lost_and_found_server/src/services/loss_search.dart';
import 'package:lost_and_found_server/src/services/challenge.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import '../support/hashing_embedder.dart';
import 'test_tools/serverpod_test_tools.dart';

const _finder = '10000000-0000-4000-8000-000000000001';
const _owner = '10000000-0000-4000-8000-000000000002';
const _impostor = '10000000-0000-4000-8000-000000000003';
const _admin = '10000000-0000-4000-8000-000000000004';

/// Answers every vision call with the same reply, contents included.
class _Vision implements JsonModel {
  @override
  Future<Map<String, dynamic>> generateJson({
    required String model,
    required String system,
    required List<Map<String, dynamic>> parts,
    required Map<String, dynamic> schema,
    double temperature = 0.2,
  }) async => {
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
        'feature': 'keychain',
        'detail': 'brass bottle opener on the main zip',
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
    'contents': ['black phone charger', 'a student ID card'],
  };
}

/// Grades from a script, and remembers what it was sent.
class _Grader implements JsonModel {
  _Grader(this.script);
  final List<String> script;
  final sent = <Map<String, dynamic>>[];
  final systems = <String>[];

  @override
  Future<Map<String, dynamic>> generateJson({
    required String model,
    required String system,
    required List<Map<String, dynamic>> parts,
    required Map<String, dynamic> schema,
    double temperature = 0.2,
  }) async {
    systems.add(system);
    sent.add(jsonDecode(parts.single['text'] as String));
    return {'result': script[sent.length - 1]};
  }
}

final _photo = base64Encode(
  img.encodeJpg(
    img.fill(
      img.Image(width: 400, height: 300),
      color: img.ColorRgb8(20, 30, 70),
    ),
  ),
);

void main() {
  withServerpod('Claims (M5)', (sessionBuilder, endpoints) {
    TestSessionBuilder as(String user, [Set<Scope> scopes = const {}]) =>
        sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            user,
            scopes,
          ),
        );
    TestSessionBuilder admin() => as(_admin, {Scope.admin});
    Claims claims(String user) => Claims(as(user).build());

    late int item;

    Future<int> handIn() async {
      final id = await endpoints.intake.submitFound(
        as(_finder),
        photos: [_photo, _photo, _photo],
        category: 'Bag/Backpack',
        flags: [IntakeFlag.closedWithContents],
        location: 'Snell Library',
        contentsPhoto: _photo,
      );
      return id;
    }

    Future<void> publish(int id) => IntakeVisionCall.process(
      admin().build(),
      IntakeJob(
        itemId: id,
        category: 'Bag/Backpack',
        location: 'Snell Library',
        attempt: 0,
      ),
      agent: IntakeVisionAgent(_Vision()),
      embedder: HashingEmbedder(),
    );

    /// A report from [user] whose results include [item].
    Future<int> reportFor(String user) async {
      final result = await LossSearch(HashingEmbedder()).file(
        as(user).build(),
        text: 'navy North Face backpack, concert sticker, Snell Library',
        fields: [],
      );
      expect(result.items.map((i) => i.id), contains(item));
      return result.reportId;
    }

    Future<ClaimView> answer(String user, int claimId, List<String> script) =>
        claims(user).answer(
          claimId,
          ['my answer one', 'my answer two', 'my answer three'],
          GradeAgent(_Grader(script)),
        );

    setUp(() async {
      item = await handIn();
      await publish(item);
    });

    test('requires login', () async {
      await expectLater(
        endpoints.claim.openClaim(sessionBuilder, 1, item),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    test('only an item shown to your own report can be claimed', () async {
      final ownersReport = await reportFor(_owner);
      final unrelated = (await LossSearch(HashingEmbedder()).file(
        as(_impostor).build(),
        text: 'purple ukulele',
        fields: [],
      )).reportId;

      await expectLater(
        claims(_impostor).open(unrelated, item),
        throwsA(isA<ClaimRejected>()),
        reason: 'the item was never shown to this report',
      );
      await expectLater(
        claims(_impostor).open(ownersReport, item),
        throwsA(isA<ClaimRejected>()),
        reason: 'someone else\'s report',
      );
    });

    test('questions are open-ended and come from the fixed set', () async {
      final view = await claims(_owner).open(await reportFor(_owner), item);
      expect(view.questions, hasLength(3));
      expect(view.questions.first, questionTemplates[QuestionKind.contents]);
      final wire = '${view.toJsonForProtocol()}';
      for (final sealed in ['concert', 'charger', 'brass', 'North Face']) {
        expect(wire, isNot(contains(sealed)));
      }
    });

    test('grading: one answer and one feature per call, quoted', () async {
      final view = await claims(_owner).open(await reportFor(_owner), item);
      final grader = _Grader(['consistent', 'consistent', 'inconsistent']);
      await claims(_owner).answer(view.claimId, [
        'a charger and my ID',
        'band sticker at the bottom',
        'nothing attached',
      ], GradeAgent(grader));

      expect(grader.sent, hasLength(3));
      expect(grader.sent[0]['sealed_feature'], contains('charger'));
      expect(grader.sent[0]['claimant_answer'], 'a charger and my ID');
      for (final system in grader.systems) {
        expect(system, isNot(contains('band sticker at the bottom')));
      }
    });

    test(
      'a passed challenge goes to a person; the claimant learns no more',
      () async {
        final view = await claims(_owner).open(await reportFor(_owner), item);
        final result = await answer(_owner, view.claimId, [
          'consistent',
          'consistent',
          'inconsistent',
        ]);
        expect(result.status, ClaimStatus.inReview);
        expect(result.message, contains('Submitted'));
        final wire = '${result.toJsonForProtocol()}';
        expect(wire, isNot(contains('inconsistent')));
      },
    );

    test('a failed challenge says only "could not be verified"', () async {
      final view = await claims(
        _impostor,
      ).open(await reportFor(_impostor), item);
      final result = await answer(_impostor, view.claimId, [
        'consistent',
        'unclear',
        'inconsistent',
      ]);
      expect(result.status, ClaimStatus.notVerified);
      expect(result.message, 'Could not be verified.');
    });

    test(
      'one attempt per person per item, unless an admin allows another',
      () async {
        final report = await reportFor(_impostor);
        final first = await claims(_impostor).open(report, item);
        await answer(_impostor, first.claimId, [
          'unclear',
          'unclear',
          'unclear',
        ]);

        await expectLater(
          claims(_impostor).open(report, item),
          throwsA(isA<ClaimRejected>()),
        );
        await expectLater(
          answer(_impostor, first.claimId, [
            'consistent',
            'consistent',
            'consistent',
          ]),
          throwsA(isA<ClaimRejected>()),
          reason: 'answers are graded once',
        );

        await Claims(admin().build()).allowRetry(first.claimId);
        final second = await claims(_impostor).open(report, item);
        expect(second.claimId, isNot(first.claimId));
      },
    );

    test('two claimants get different questions', () async {
      final a = await claims(_owner).open(await reportFor(_owner), item);
      final b = await claims(_impostor).open(await reportFor(_impostor), item);
      expect(b.questions.toSet(), isNot(a.questions.toSet()));
    });

    group('admin', () {
      test('only admins can review', () async {
        await expectLater(
          endpoints.admin.claimQueue(as(_owner)),
          throwsA(isA<ServerpodInsufficientAccessException>()),
        );
        expect(await endpoints.admin.claimQueue(admin()), isA<List>());
      });

      test('the evidence packet is itemised, computed by rule', () async {
        final view = await claims(_owner).open(await reportFor(_owner), item);
        await answer(_owner, view.claimId, [
          'consistent',
          'consistent',
          'unclear',
        ]);

        final packet = await endpoints.admin.evidencePacket(
          admin(),
          view.claimId,
        );
        expect(packet.answers, hasLength(3));
        expect(packet.answers.first.sealedDetail, contains('charger'));
        expect(packet.answers.first.source, contains('finder'));
        expect(packet.answers.first.result, GradeResult.consistent);
        expect(packet.consistent, 2);
        expect(packet.passed, isTrue);
        expect(packet.contentsMatched, isTrue);
        expect(packet.tier, 3);
        expect(packet.identity, contains('proves nothing'));
      });

      test('a report filed before listing is tier 1 evidence', () async {
        // The owner reports it lost, then the finder hands it in.
        final early = await LossSearch(HashingEmbedder()).file(
          as(_owner).build(),
          text: 'navy North Face backpack, concert sticker, Snell Library',
          fields: [],
        );
        final later = await handIn();
        await publish(later);
        final rerun = await LossSearch(
          HashingEmbedder(),
        ).searchAgain(as(_owner).build(), early.reportId);
        expect(rerun.items.map((i) => i.id), contains(later));

        final view = await claims(_owner).open(early.reportId, later);
        await answer(_owner, view.claimId, ['unclear', 'unclear', 'unclear']);
        final packet = await endpoints.admin.evidencePacket(
          admin(),
          view.claimId,
        );
        expect(packet.reportPredatesListing, isTrue);
        expect(packet.tier, 1);
      });

      test('a person signs the release; the item leaves search', () async {
        final report = await reportFor(_owner);
        final view = await claims(_owner).open(report, item);
        await answer(_owner, view.claimId, [
          'consistent',
          'consistent',
          'unclear',
        ]);

        await endpoints.admin.release(
          admin(),
          view.claimId,
          possessionProof: false,
        );

        final decision = await ClaimDecision.db.findFirstRow(
          admin().build(),
          where: (t) => t.claimId.equals(view.claimId),
        );
        expect(decision!.released, isTrue);
        expect(decision.signerId, UuidValue.fromString(_admin));
        expect(decision.tier, 3);
        expect(decision.transcript, contains('charger'));

        expect(
          (await claims(_owner).mine()).single.message,
          contains('Approved'),
        );
        final again = await LossSearch(
          HashingEmbedder(),
        ).searchAgain(as(_owner).build(), report);
        expect(again.items.map((i) => i.id), isNot(contains(item)));

        final log = await AuditLog.db.find(
          admin().build(),
          where: (t) =>
              t.entityId.equals(view.claimId) & t.entity.equals('claim'),
          orderBy: (t) => t.id,
        );
        expect(
          [for (final e in log) e.toState],
          [
            'challenged',
            'inReview',
            'released',
          ],
        );
      });

      test('releasing on weak evidence needs a written reason', () async {
        final view = await claims(_impostor).open(
          await reportFor(_impostor),
          item,
        );
        await answer(_impostor, view.claimId, [
          'unclear',
          'unclear',
          'unclear',
        ]);

        await expectLater(
          endpoints.admin.release(
            admin(),
            view.claimId,
            possessionProof: false,
          ),
          throwsA(isA<ClaimRejected>()),
        );
        await endpoints.admin.reject(admin(), view.claimId, reason: 'no match');
        expect(
          (await claims(_impostor).mine()).single.message,
          'Could not be verified.',
        );
      });

      test('nothing is released without a person', () async {
        final view = await claims(_owner).open(await reportFor(_owner), item);
        await answer(_owner, view.claimId, [
          'consistent',
          'consistent',
          'consistent',
        ]);
        final row = await Item.db.findById(admin().build(), item);
        expect(row!.status, ItemStatus.active);
        expect(
          await ClaimDecision.db.count(
            admin().build(),
            where: (t) => t.claimId.equals(view.claimId),
          ),
          0,
        );
      });
    });
  });
}
