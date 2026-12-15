import 'dart:convert';

import 'package:image/image.dart' as img;
import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/seal/seal.dart' hide Console;
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:lost_and_found_server/src/services/agents/grade/grade_agent.dart';
import 'package:lost_and_found_server/src/services/agents/intake_vision/intake_vision_agent.dart';
import 'package:lost_and_found_server/src/services/claims.dart';
import 'package:lost_and_found_server/src/services/console.dart';
import 'package:lost_and_found_server/src/services/intake_vision_call.dart';
import 'package:lost_and_found_server/src/services/loss_search.dart';
import 'package:lost_and_found_server/src/services/notify.dart';
import 'package:lost_and_found_server/src/services/retention.dart';
import 'package:lost_and_found_server/src/endpoints/search_agent_endpoint.dart';
import 'package:lost_and_found_server/src/services/challenge.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart' show AuthUsers;
import 'package:serverpod_auth_idp_server/providers/email.dart'
    show EmailAccount;
import 'package:lost_and_found_server/src/services/agent_access.dart';
import 'package:test/test.dart';

import '../support/hashing_embedder.dart';
import '../support/desks.dart';
import 'test_tools/serverpod_test_tools.dart';

const _finder = '10000000-0000-4000-8000-000000000001';
const _owner = '10000000-0000-4000-8000-000000000002';
const _impostor = '10000000-0000-4000-8000-000000000003';
const _admin = '10000000-0000-4000-8000-000000000004';
const _snellStaff = '10000000-0000-4000-8000-000000000005';
const _noDesk = '10000000-0000-4000-8000-000000000006';

/// Answers every vision call with the same reply, contents included.
/// [seen] is what shows of the contents from outside.
class _Vision implements JsonModel {
  _Vision([this.seen = const []]);
  final List<String> seen;

  @override
  Future<Map<String, dynamic>> generateJson({
    required String model,
    required String system,
    required List<Map<String, dynamic>> parts,
    required Map<String, dynamic> schema,
    double temperature = 0.2,
    ThinkingLevel? thinking,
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
    'contents_visible': seen,
    'uncertain': [],
    'pii_detected': false,
    'pii_frames': [],
    'contents': ['black phone charger', 'a student ID card'],
  };
}

/// Grades from a script, and remembers what it was sent.
/// Gemini down while grading: every call fails, as GeminiClient does once
/// its retries run out.
class _DownGrader implements JsonModel {
  @override
  Future<Map<String, dynamic>> generateJson({
    required String model,
    required String system,
    required List<Map<String, dynamic>> parts,
    required Map<String, dynamic> schema,
    double temperature = 0.2,
    ThinkingLevel? thinking,
  }) async => throw GeminiException('unavailable', statusCode: 503);
}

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
    ThinkingLevel? thinking,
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
    Claims claims(String user) => Claims(as(user).build());

    late int item;

    Future<int> handIn() async {
      final id = await endpoints.intake.submitFound(
        as(_finder, {Scope.admin}),
        photos: [_photo, _photo, _photo],
        category: 'Bag/Backpack',
        flags: [IntakeFlag.closedWithContents],
        location: 'Snell Library',
        contentsPhoto: _photo,
      );
      return id;
    }

    Future<void> publish(int id, [JsonModel? vision]) =>
        IntakeVisionCall.process(
          admin().build(),
          IntakeJob(
            itemId: id,
            category: 'Bag/Backpack',
            location: 'Snell Library',
            attempt: 0,
          ),
          agent: IntakeVisionAgent(vision ?? _Vision()),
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

    test('the skill each answer was graded with is recorded', () async {
      final view = await claims(_owner).open(await reportFor(_owner), item);
      await answer(_owner, view.claimId, ['consistent', 'unclear', 'unclear']);

      final s = admin().build();
      final challenge = (await Challenge.db.findFirstRow(
        s,
        where: (t) => t.claimId.equals(view.claimId),
      ))!;
      expect(challenge.gradeSkills, hasLength(3));
      expect(challenge.gradeSkills!.first, 'grade-contents@1');
      expect(challenge.gradeModel, GeminiModels.defaultGrade);

      final sealed = await ScopedSession(
        s,
        scope: SessionScope.admin,
      ).itemSealed(item);
      expect(sealed!.contentsPrompt, IntakeVisionAgent.contentsPromptVersion);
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
          'unclear',
        ]);
        expect(result.status, ClaimStatus.inReview);
        expect(
          result.message,
          'Sent to $marino. Staff there will check it and get back to you.',
        );
        final wire = '${result.toJsonForProtocol()}';
        expect(wire, isNot(contains('unclear')));
      },
    );

    test(
      'a grading outage records nothing: the claim keeps its one try',
      () async {
        final view = await claims(_owner).open(await reportFor(_owner), item);
        await expectLater(
          claims(_owner).answer(view.claimId, [
            'my answer one',
            'my answer two',
            'my answer three',
          ], GradeAgent(_DownGrader())),
          throwsA(isA<GeminiException>()),
        );

        // Nothing was recorded, so the claimant can answer the same claim
        // once Gemini is back, and it is graded as usual.
        final result = await answer(_owner, view.claimId, [
          'consistent',
          'consistent',
          'unclear',
        ]);
        expect(result.status, ClaimStatus.inReview);
      },
    );

    test(
      'an answer that contradicts the record fails the challenge, even with '
      'two that agree',
      () async {
        final view = await claims(
          _impostor,
        ).open(await reportFor(_impostor), item);
        final result = await answer(_impostor, view.claimId, [
          'consistent',
          'consistent',
          'inconsistent',
        ]);
        expect(result.status, ClaimStatus.notVerified);
        expect(result.message, 'Could not be verified.');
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

    test('answers sent twice at once are graded once', () async {
      final view = await claims(
        _impostor,
      ).open(await reportFor(_impostor), item);
      final claimant = ScopedSession(
        as(_impostor).build(),
        scope: SessionScope.claimant,
      );
      // Both requests read the claim before either records its grades.
      final first = (await claimant.ownClaim(view.claimId))!;
      final second = (await claimant.ownClaim(view.claimId))!;
      Future<void> record(OwnClaim own, ClaimStatus status) =>
          claimant.recordGrades(
            own,
            answers: ['a', 'b', 'c'],
            results: List.filled(3, GradeResult.unclear),
            gradeModel: 'm',
            gradePrompt: 'p',
            gradeSkills: List.filled(3, 's'),
            status: status,
          );

      await record(first, ClaimStatus.notVerified);
      await expectLater(
        record(second, ClaimStatus.inReview),
        throwsA(isA<ClaimRejected>()),
      );
      expect(
        (await claims(_impostor).mine()).single.status,
        ClaimStatus.notVerified,
      );
    });

    test('two opens at once make one claim', () async {
      final report = await reportFor(_impostor);
      final claimant = ScopedSession(
        as(_impostor).build(),
        scope: SessionScope.claimant,
      );
      // Both requests pass the first check before either has a claim.
      final a = (await claimant.claimContext(report, item))!;
      final b = (await claimant.claimContext(report, item))!;
      Future<OwnClaim> insert(ClaimContext c) => claimant.insertClaim(
        c,
        featureKeys: ['contents'],
        questions: [questionTemplates[QuestionKind.contents]!],
        required: 2,
        unverifiable: false,
      );

      await insert(a);
      await expectLater(insert(b), throwsA(isA<ClaimRejected>()));
      expect(await claims(_impostor).mine(), hasLength(1));
    });

    test('an unanswered claim can be picked up again', () async {
      final view = await claims(_owner).open(await reportFor(_owner), item);
      final again = await endpoints.claim.myChallenge(
        as(_owner),
        view.claimId,
      );
      expect(again.questions, view.questions);
      await expectLater(
        endpoints.claim.myChallenge(as(_impostor), view.claimId),
        throwsA(isA<ClaimRejected>()),
      );

      await answer(_owner, view.claimId, [
        'consistent',
        'consistent',
        'unclear',
      ]);
      await expectLater(
        endpoints.claim.myChallenge(as(_owner), view.claimId),
        throwsA(isA<ClaimRejected>()),
      );
    });

    test(
      'staff can close an unanswered claim, not release or retry it',
      () async {
        final view = await claims(
          _impostor,
        ).open(await reportFor(_impostor), item);
        await expectLater(
          endpoints.admin.release(admin(), view.claimId, possessionProof: true),
          throwsA(isA<ClaimRejected>()),
        );
        await expectLater(
          endpoints.admin.allowRetry(admin(), view.claimId),
          throwsA(isA<ClaimRejected>()),
          reason: 'a live attempt cannot get a second one alongside it',
        );
        await endpoints.admin.reject(admin(), view.claimId, reason: 'left');
        expect(
          (await claims(_impostor).mine()).single.status,
          ClaimStatus.rejected,
        );
      },
    );

    test('overlong answers are turned away before grading', () async {
      final view = await claims(_owner).open(await reportFor(_owner), item);
      final grader = _Grader(['consistent', 'consistent', 'consistent']);
      await expectLater(
        claims(_owner).answer(view.claimId, [
          'x' * (Claims.maxAnswerLength + 1),
          'b',
          'c',
        ], GradeAgent(grader)),
        throwsA(isA<ClaimRejected>()),
      );
      expect(grader.sent, isEmpty);
    });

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
        // No longer listed: their own search shows it only as their claim.
        expect(again.yourClaims, [item]);
        final latest = await ResultSet.db.find(
          admin().build(),
          where: (t) => t.reportId.equals(report),
          orderBy: (t) => t.id,
          orderDescending: true,
          limit: 1,
        );
        expect(latest.single.itemIds, isNot(contains(item)));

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

      test('one item goes to one person; the other claims end', () async {
        final owner = await claims(_owner).open(await reportFor(_owner), item);
        final other = await claims(
          _impostor,
        ).open(await reportFor(_impostor), item);
        await answer(_owner, owner.claimId, [
          'consistent',
          'consistent',
          'unclear',
        ]);
        await answer(_impostor, other.claimId, [
          'consistent',
          'consistent',
          'consistent',
        ]);

        await endpoints.admin.release(
          admin(),
          owner.claimId,
          possessionProof: false,
        );
        await expectLater(
          endpoints.admin.release(
            admin(),
            other.claimId,
            possessionProof: true,
          ),
          throwsA(isA<ClaimRejected>()),
        );
        expect(
          await ClaimDecision.db.count(
            admin().build(),
            where: (t) => t.released.equals(true),
          ),
          1,
        );
        final log = await AuditLog.db.find(
          admin().build(),
          where: (t) =>
              t.entity.equals('claim') & t.entityId.equals(other.claimId),
          orderBy: (t) => t.id,
        );
        expect(log.last.toState, 'rejected');
        expect(log.last.reason, 'item released on claim ${owner.claimId}');
      });

      test('an item no longer listed cannot be released', () async {
        final view = await claims(_owner).open(await reportFor(_owner), item);
        await answer(_owner, view.claimId, [
          'consistent',
          'consistent',
          'consistent',
        ]);
        await Item.db.updateById(
          admin().build(),
          item,
          columnValues: (t) => [t.status(ItemStatus.disposed)],
        );
        await expectLater(
          endpoints.admin.release(admin(), view.claimId, possessionProof: true),
          throwsA(isA<ClaimRejected>()),
        );
        expect(
          (await claims(_owner).mine()).single.status,
          ClaimStatus.inReview,
        );
      });

      test('disposing of an item ends the claims on it', () async {
        final view = await claims(_owner).open(await reportFor(_owner), item);
        await answer(_owner, view.claimId, [
          'consistent',
          'consistent',
          'consistent',
        ]);
        await endpoints.admin.disposeItem(admin(), item, note: 'donated');
        expect(
          (await claims(_owner).mine()).single.status,
          ClaimStatus.rejected,
        );
      });

      test('contents seen from outside are not tier 3', () async {
        final open = await endpoints.intake.submitFound(
          as(_finder, {Scope.admin}),
          photos: [_photo, _photo, _photo],
          category: 'Bag/Backpack',
          flags: [],
          location: 'Snell Library',
        );
        await publish(open, _Vision(['black phone charger']));
        final result = await LossSearch(HashingEmbedder()).file(
          as(_owner).build(),
          text: 'navy North Face backpack, concert sticker, Snell Library',
          fields: [],
        );
        final view = await claims(_owner).open(result.reportId, open);
        expect(view.questions.first, questionTemplates[QuestionKind.contents]);
        await answer(_owner, view.claimId, [
          'consistent',
          'consistent',
          'consistent',
        ]);

        final packet = await endpoints.admin.evidencePacket(
          admin(),
          view.claimId,
        );
        expect(packet.answers.first.source, 'intake-vision');
        expect(packet.contentsMatched, isFalse);
        expect(packet.tier, 2);
      });

      test(
        'naming the contents without passing still needs a reason',
        () async {
          final view = await claims(
            _impostor,
          ).open(await reportFor(_impostor), item);
          await answer(_impostor, view.claimId, [
            'consistent',
            'unclear',
            'unclear',
          ]);
          final packet = await endpoints.admin.evidencePacket(
            admin(),
            view.claimId,
          );
          expect((packet.passed, packet.tier), (false, 3));

          await expectLater(
            endpoints.admin.release(
              admin(),
              view.claimId,
              possessionProof: false,
            ),
            throwsA(isA<ClaimRejected>()),
          );
          await endpoints.admin.release(
            admin(),
            view.claimId,
            possessionProof: false,
            reason: 'described the ID card photo in detail at the desk',
          );
        },
      );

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
    group('desks', () {
      late int snellDesk;
      setUp(() async {
        snellDesk = await joinDesk(sessionBuilder.build(), _snellStaff, snell);
      });
      Console console(String user) => Console(as(user, {Scope.admin}).build());
      Claims staffClaims(String user) =>
          Claims(as(user, {Scope.admin}).build());
      final atMarino = throwsA(
        isA<ClaimRejected>().having(
          (e) => e.reason,
          'reason',
          'This item is at $marino. Staff there handle it.',
        ),
      );

      test(
        'a seeker sees which desk holds an item, and collects it there',
        () async {
          final result = await LossSearch(HashingEmbedder()).file(
            as(_owner).build(),
            text: 'navy North Face backpack, concert sticker, Snell Library',
            fields: [],
          );
          expect(result.items.singleWhere((i) => i.id == item).heldAt, marino);

          final view = await claims(_owner).open(result.reportId, item);
          await answer(_owner, view.claimId, [
            'consistent',
            'consistent',
            'consistent',
          ]);
          await staffClaims(_admin).decide(view.claimId, release: true);
          final mine = (await claims(_owner).mine()).single;
          expect(mine.heldAt, marino);
          expect(
            mine.message,
            'Approved. Collect it from $marino: show your pickup code and '
            'your student ID.',
          );
        },
      );

      test(
        'only the desk holding an item can decide on it or change it',
        () async {
          final view = await claims(_owner).open(await reportFor(_owner), item);
          await answer(_owner, view.claimId, [
            'consistent',
            'consistent',
            'consistent',
          ]);
          final snellStaff = console(_snellStaff);
          await expectLater(
            staffClaims(_snellStaff).decide(view.claimId, release: true),
            atMarino,
          );
          await expectLater(
            staffClaims(_snellStaff).decide(view.claimId, release: false),
            atMarino,
          );
          await expectLater(snellStaff.setBin(item, 'S-1'), atMarino);
          await expectLater(
            snellStaff.addPrivateDetail(item, 'marking', 'initials M.O.'),
            atMarino,
          );
          await expectLater(snellStaff.dispose(item), atMarino);
          await expectLater(snellStaff.retryPipeline(item), atMarino);
          await expectLater(snellStaff.moveItem(item, snellDesk), atMarino);
          // Staff at every desk can still look.
          expect((await snellStaff.item(item)).atMyDesk, isFalse);
          expect((await console(_admin).item(item)).atMyDesk, isTrue);

          await staffClaims(_admin).decide(view.claimId, release: true);
          final row = await Item.db.findById(admin().build(), item);
          expect(row!.status, ItemStatus.claimed);
        },
      );

      test('a move is recorded, and the new desk takes over', () async {
        final moved = await console(_admin).moveItem(item, snellDesk);
        expect(moved.heldAt, snell);
        final audit = await AuditLog.db.find(
          admin().build(),
          where: (t) => t.entity.equals('item') & t.entityId.equals(item),
        );
        expect(
          audit.map((a) => a.reason),
          contains('moved from $marino to $snell'),
        );
        await expectLater(
          console(_admin).setBin(item, 'M-1'),
          throwsA(
            isA<ClaimRejected>().having(
              (e) => e.reason,
              'reason',
              'This item is at $snell. Staff there handle it.',
            ),
          ),
        );
        expect((await console(_snellStaff).setBin(item, 'S-1')).bin, 'S-1');
        await expectLater(
          console(_snellStaff).moveItem(item, snellDesk),
          throwsA(isA<ClaimRejected>()),
          reason: 'already there',
        );
      });

      test('staff at no desk can look but not change anything', () async {
        final staff = console(_noDesk);
        expect(
          (await staff.items('all')).map((i) => i.id),
          contains(item),
          reason: 'no desk of their own: every desk',
        );
        await expectLater(staff.setBin(item, 'X'), atMarino);
      });

      test('an item from before desks can be taken in by any desk', () async {
        await Item.db.updateById(
          admin().build(),
          item,
          columnValues: (t) => [t.deskId(null)],
        );
        final snellStaff = console(_snellStaff);
        expect((await snellStaff.item(item)).atMyDesk, isTrue);
        await snellStaff.moveItem(item, snellDesk);
        final audit = await AuditLog.db.find(
          admin().build(),
          where: (t) => t.entity.equals('item') & t.entityId.equals(item),
        );
        expect(
          audit.map((a) => a.reason),
          contains('moved from no desk to $snell'),
        );
        await expectLater(
          console(_admin).setBin(item, 'M-1'),
          throwsA(isA<ClaimRejected>()),
        );
      });

      test(
        "the console shows the caller's desk unless asked for all",
        () async {
          final atSnell = await endpoints.intake.submitFound(
            as(_snellStaff, {Scope.admin}),
            photos: [_photo, _photo, _photo],
            category: 'Bag/Backpack',
            flags: [],
            location: 'Snell Library',
          );
          await publish(atSnell);
          // A claimant with an email, which staff see only at the desk
          // holding the item.
          final session = sessionBuilder.build();
          final owner = (await const AuthUsers().create(session)).id;
          await EmailAccount.db.insertRow(
            session,
            EmailAccount(
              authUserId: owner,
              email: 'navy.backpack@uni.edu',
              passwordHash: 'unused',
            ),
          );
          final view = await claims(
            owner.uuid,
          ).open(await reportFor(owner.uuid), item);

          Future<Set<int>> items(String user, {bool all = false}) async => {
            for (final i in await console(user).items('all', allDesks: all))
              i.id,
          };
          expect(await items(_admin), {item});
          expect(await items(_snellStaff), {atSnell});
          expect(await items(_admin, all: true), {item, atSnell});

          // Every desk's items, but another desk's only as any desk sees
          // them: nothing sealed, so nothing to answer its questions with.
          final everyDesk = {
            for (final i in await console(
              _snellStaff,
            ).items('all', allDesks: true))
              i.id: i,
          };
          expect(everyDesk[atSnell]?.seesDetails, isTrue);
          final elsewhere = everyDesk[item]!;
          expect(elsewhere.seesDetails, isFalse);
          expect(elsewhere.features, isEmpty);
          expect(elsewhere.privateDetails, isEmpty);
          expect(elsewhere.contentsInside, isEmpty);
          expect(elsewhere.finderNote, isNull);
          expect(elsewhere.finderEmail, isNull);
          expect(elsewhere.checks, isEmpty);

          Future<Set<int>> queue(String user, {bool all = false}) async => {
            for (final c in await staffClaims(user).queue(allDesks: all))
              c.claimId,
          };
          expect(await queue(_admin), {view.claimId});
          final entry = (await staffClaims(_admin).queue()).single;
          expect(entry.heldAt, marino);
          expect(entry.itemId, item);
          expect(await queue(_snellStaff), isEmpty);
          expect(await queue(_snellStaff, all: true), {view.claimId});
          expect(entry.claimant, 'navy.backpack@uni.edu');
          expect(
            (await staffClaims(
              _snellStaff,
            ).queue(allDesks: true)).single.claimant,
            isNull,
            reason: 'who claimed it stays with the desk holding it',
          );

          final desks = await console(_snellStaff).desks();
          expect(desks.mine?.name, snell);
          expect(
            desks.desks.map((d) => d.name),
            containsAll([marino, snell]),
            reason: 'other test files may have desks of their own',
          );
          expect((await console(_snellStaff).overview()).claimsChallenged, 0);
          expect(
            (await console(
              _snellStaff,
            ).overview(allDesks: true)).claimsChallenged,
            1,
          );
        },
      );

      test('the finder whose email the desk took cannot claim', () async {
        final session = admin().build();
        final finder = (await const AuthUsers().create(session)).id;
        await EmailAccount.db.insertRow(
          session,
          EmailAccount(
            authUserId: finder,
            email: 'walked.it.in@uni.edu',
            passwordHash: 'unused',
          ),
        );
        final logged = await endpoints.intake.submitFound(
          as(_finder, {Scope.admin}),
          photos: [_photo, _photo, _photo],
          category: 'Bag/Backpack',
          flags: [],
          location: 'Snell Library',
          finderEmail: 'Walked.It.In@uni.edu',
        );
        await publish(logged);
        final report = await LossSearch(HashingEmbedder()).file(
          as(finder.uuid).build(),
          text: 'navy North Face backpack, concert sticker, Snell Library',
          fields: [],
        );
        expect(report.items.map((i) => i.id), contains(logged));
        await expectLater(
          claims(finder.uuid).open(report.reportId, logged),
          throwsA(
            isA<ClaimRejected>().having(
              (e) => e.reason,
              'reason',
              'You handed this item in, so you can’t claim it.',
            ),
          ),
        );
        // Someone else still can.
        await claims(_owner).open(await reportFor(_owner), logged);
      });

      test('a desk sees its own items in full, others only where', () async {
        final mine = await console(_admin).item(item);
        expect(mine.seesDetails, isTrue);
        expect(mine.features, isNotEmpty);
        expect(mine.analysis, isNotNull);
        final photos = await console(_admin).photos(item);
        expect(photos.photos, hasLength(3), reason: 'the ones the desk took');
        expect(photos.contents, isNotNull);

        final theirs = await console(_snellStaff).item(item);
        expect(theirs.heldAt, marino);
        expect(theirs.seesDetails, isFalse);
        expect(theirs.features, isEmpty);
        expect(theirs.contentsInside, isEmpty);
        expect(theirs.analysis, isNull);
        expect(theirs.finderEmail, isNull);
        await expectLater(console(_snellStaff).photos(item), atMarino);

        // Staff at no desk look over every desk.
        expect((await console(_noDesk).item(item)).seesDetails, isTrue);
        expect((await console(_noDesk).photos(item)).photos, hasLength(3));
      });

      test(
        'a claim reaches the desk holding the item with all it sent',
        () async {
          final report = await reportFor(_owner);
          final view = await claims(_owner).open(report, item);
          await answer(_owner, view.claimId, [
            'consistent',
            'consistent',
            'consistent',
          ]);
          await claims(
            _owner,
          ).addOwnerPhoto(view.claimId, base64Decode(_photo));

          final packet = await staffClaims(_admin).packet(view.claimId);
          expect(
            packet.reportText,
            'navy North Face backpack, concert sticker, Snell Library',
          );
          expect(packet.reportHasPhoto, isFalse);
          expect(packet.answers, hasLength(3));
          final sent = await staffClaims(_admin).photos(view.claimId);
          expect(sent.claimant, isNotNull);
          expect(sent.report, isNull);

          // Another desk gets none of it.
          await expectLater(
            staffClaims(_snellStaff).packet(view.claimId),
            atMarino,
          );
          await expectLater(
            staffClaims(_snellStaff).photos(view.claimId),
            atMarino,
          );
        },
      );

      test(
        'a loss report is the work of the desks it was shown items from',
        () async {
          final report = await reportFor(_owner);
          Future<Set<int>> reportsOf(String user) async => {
            for (final r in await console(user).openReports()) r.reportId,
          };
          expect(await reportsOf(_admin), contains(report));
          expect(await reportsOf(_snellStaff), isNot(contains(report)));
          expect(await reportsOf(_noDesk), contains(report));
          expect(
            [
              for (final m in (await console(
                _admin,
              ).reportMatches(report)).items)
                m.itemId,
            ],
            contains(item),
          );
          await expectLater(
            console(_snellStaff).reportMatches(report),
            throwsA(
              isA<ClaimRejected>().having(
                (e) => e.reason,
                'reason',
                'That report has no match at your desk.',
              ),
            ),
          );
          expect(
            (await console(_snellStaff).overview()).openReports,
            lessThan((await console(_admin).overview()).openReports),
          );
        },
      );

      test(
        'the desk holding an item its report was shown can ask the owner in',
        () async {
          final report = await reportFor(_owner);
          expect(await claims(_owner).invites(), isEmpty);

          final matches = await console(_admin).invite(report, item);
          final ours = matches.items.singleWhere((m) => m.itemId == item);
          expect(ours.atMyDesk, isTrue);
          expect(ours.invitedAt, isNotNull);
          // Twice is once.
          await console(_admin).invite(report, item);

          final invite = (await claims(_owner).invites()).single;
          expect(invite.reportId, report);
          expect(invite.item.id, item);
          expect(invite.desk.name, marino);
          expect(await claims(_impostor).invites(), isEmpty);
          expect(
            await AuditLog.db.count(
              admin().build(),
              where: (t) =>
                  t.entityId.equals(item) &
                  t.reason.equals(
                    'asked the owner of report $report to come in',
                  ),
            ),
            1,
          );

          // Only the desk holding it, and only about what the report was
          // shown.
          await expectLater(
            console(_snellStaff).invite(report, item),
            throwsA(
              isA<ClaimRejected>().having(
                (e) => e.reason,
                'reason',
                'That report has no match at your desk.',
              ),
            ),
          );
          final other = await LossSearch(HashingEmbedder()).file(
            as(_impostor).build(),
            text: 'pink umbrella with polka dots',
            fields: [],
          );
          await expectLater(
            console(_admin).invite(other.reportId, item),
            throwsA(isA<ClaimRejected>()),
          );

          // Once it is released, there is nothing left to come in about.
          final view = await claims(_owner).open(report, item);
          await answer(_owner, view.claimId, [
            'consistent',
            'consistent',
            'consistent',
          ]);
          await staffClaims(_admin).decide(view.claimId, release: true);
          expect(await claims(_owner).invites(), isEmpty);
        },
      );

      test('a claim compares what the seeker wrote with the record', () async {
        final report = await reportFor(_owner);
        final view = await claims(_owner).open(report, item);
        final packet = await staffClaims(_admin).packet(view.claimId);
        final notes = {for (final n in packet.matchNotes) n.field: n.outcome};
        expect(notes['category'], MatchOutcome.agrees);
        expect(notes['colour'], MatchOutcome.agrees);
        expect(notes['brand'], MatchOutcome.agrees);
        expect(notes.values, isNot(contains(MatchOutcome.differs)));

        final matches = await console(_admin).reportMatches(report);
        expect(
          matches.items.singleWhere((m) => m.itemId == item).notes,
          isNotEmpty,
        );
      });

      group('pickup', () {
        final noPickup = throwsA(
          isA<ClaimRejected>().having(
            (e) => e.reason,
            'reason',
            'No item is waiting for that code.',
          ),
        );

        // Notices staff actions send, by email when the server has it on.
        final sent = <(String, String, String)>[];
        final realMail = sendMail;
        final realSetting = emailNotices;
        setUp(() {
          sent.clear();
          emailNotices = (_) => true;
          sendMail =
              (session, {required to, required subject, required text}) async =>
                  sent.add((to, subject, text));
        });
        tearDown(() {
          sendMail = realMail;
          emailNotices = realSetting;
        });

        /// A signed-in student with an email address, as their user id.
        Future<String> student(String email) async {
          final session = admin().build();
          final id = (await const AuthUsers().create(session)).id;
          await EmailAccount.db.insertRow(
            session,
            EmailAccount(authUserId: id, email: email, passwordHash: 'unused'),
          );
          return id.uuid;
        }

        /// Releases [item] to the owner and returns their claim.
        Future<ClaimView> released() async {
          final view = await claims(_owner).open(await reportFor(_owner), item);
          await answer(_owner, view.claimId, [
            'consistent',
            'consistent',
            'consistent',
          ]);
          final before = (await claims(_owner).mine()).single;
          expect(before.pickupCode, isNull, reason: 'not approved yet');
          expect(before.collectBy, isNull);
          await staffClaims(_admin).decide(view.claimId, release: true);
          return (await claims(_owner).mine()).single;
        }

        test(
          'an item nobody collects goes back on the shelf, and its owner may '
          'claim again',
          () async {
            final mine = await released();
            await expectLater(
              staffClaims(_admin).putBack(mine.claimId),
              throwsA(
                isA<ClaimRejected>().having(
                  (e) => e.reason,
                  'reason',
                  startsWith('They have until'),
                ),
              ),
            );
            await expectLater(
              console(_admin).returnInPerson(
                item,
                ownerName: 'Someone',
                described: 'a bag',
                idChecked: true,
              ),
              throwsA(
                isA<ClaimRejected>().having(
                  (e) => e.reason,
                  'reason',
                  startsWith('This item is waiting for someone'),
                ),
              ),
            );
            final row = (await Claim.db.findById(
              admin().build(),
              mine.claimId,
            ))!;
            await Claim.db.updateRow(
              admin().build(),
              row.copyWith(
                collectBy: DateTime.now().toUtc().subtract(
                  const Duration(days: 1),
                ),
              ),
            );
            await expectLater(
              staffClaims(_snellStaff).putBack(mine.claimId),
              atMarino,
            );
            await staffClaims(_admin).putBack(mine.claimId);

            final after = (await claims(_owner).mine()).single;
            expect(after.status, ClaimStatus.rejected);
            expect(after.message, startsWith('Not collected in time'));
            expect(after.pickupCode, isNull);
            expect(
              (await Item.db.findById(admin().build(), item))!.status,
              ItemStatus.active,
            );
            expect(await staffClaims(_admin).pickup(mine.pickupCode!), isNull);
            // Listed again, and theirs to claim again.
            await claims(_owner).open(await reportFor(_owner), item);
          },
        );

        test(
          'someone at the counter gets it once they describe it and show ID',
          () async {
            await claims(_impostor).open(await reportFor(_impostor), item);
            final notes = await console(_admin).checkDescription(
              item,
              'navy North Face backpack with a concert sticker',
            );
            expect(
              {for (final n in notes) n.field: n.outcome},
              containsPair('category', MatchOutcome.agrees),
            );
            Future<AdminItemView> handOver(String user, {bool id = true}) =>
                console(user).returnInPerson(
                  item,
                  ownerName: 'Sam Lee',
                  ownerContact: 'sam@uni.edu',
                  described: 'navy North Face backpack, concert sticker',
                  idChecked: id,
                );
            await expectLater(handOver(_snellStaff), atMarino);
            await expectLater(
              handOver(_admin, id: false),
              throwsA(
                isA<ClaimRejected>().having(
                  (e) => e.reason,
                  'reason',
                  'Check their photo ID first.',
                ),
              ),
            );

            final view = await handOver(_admin);
            expect(view.status, ItemStatus.closed);
            expect(
              view.handedOverInPerson,
              allOf(contains('Sam Lee'), contains('concert sticker')),
            );
            final ended = (await claims(_impostor).mine()).single;
            expect(ended.status, ClaimStatus.rejected);
            expect(ended.message, startsWith('Someone else showed the desk'));
            expect(
              await AuditLog.db.count(
                admin().build(),
                where: (t) =>
                    t.entityId.equals(item) &
                    t.reason.equals('handed to its owner in person'),
              ),
              1,
            );
            await expectLater(
              handOver(_admin),
              throwsA(
                isA<ClaimRejected>().having(
                  (e) => e.reason,
                  'reason',
                  'That item has already left the desk.',
                ),
              ),
            );

            // Like a release: the photos and sealed detail go after 30 days.
            final s = admin().build();
            expect(
              (await runRetention(
                s,
                now: DateTime.now().add(const Duration(days: 10)),
              )).itemsPurged,
              0,
            );
            expect(
              (await runRetention(
                s,
                now: DateTime.now().add(const Duration(days: 31)),
              )).itemsPurged,
              1,
            );
            expect((await Item.db.findById(s, item))!.purgedAt, isNotNull);
            expect(
              await AuditLog.db.count(
                s,
                where: (t) =>
                    t.entityId.equals(item) &
                    t.reason.equals(
                      'photos and sealed detail deleted: retention after a '
                      'hand-over at the counter',
                    ),
              ),
              1,
            );
          },
        );

        test('an owner who hasn’t collected is reminded once, before the '
            'date', () async {
          final owner = await student('late@uni.edu');
          final view = await claims(owner).open(await reportFor(owner), item);
          await answer(owner, view.claimId, [
            'consistent',
            'consistent',
            'consistent',
          ]);
          await staffClaims(_admin).decide(view.claimId, release: true);
          sent.clear();
          expect((await runRetention(admin().build())).pickupReminders, 0);

          final row = (await Claim.db.findById(admin().build(), view.claimId))!;
          await Claim.db.updateRow(
            admin().build(),
            row.copyWith(
              collectBy: DateTime.now().toUtc().add(const Duration(days: 1)),
            ),
          );
          expect((await runRetention(admin().build())).pickupReminders, 1);
          final (to, subject, _) = sent.single;
          expect(to, 'late@uni.edu');
          expect(subject, startsWith('Reminder: collect your item by'));
          expect((await runRetention(admin().build())).pickupReminders, 0);
        });

        test('a claim on an item disposed of says so', () async {
          await claims(_owner).open(await reportFor(_owner), item);
          await console(_admin).dispose(item, note: 'held too long');
          expect(
            (await claims(_owner).mine()).single.message,
            startsWith('The desk no longer has this item'),
          );
        });

        test(
          'students are told what happened, never what the record says',
          () async {
            final owner = await student('owner@uni.edu');
            final other = await student('other@uni.edu');
            final report = await reportFor(owner);
            await console(_admin).invite(report, item);
            expect(
              (await SearchAgentEndpoint().myReports(
                as(owner).build(),
              )).singleWhere((r) => r.reportId == report).askedInBy,
              marino,
              reason: 'their assistant knows a desk asked them in',
            );
            await claims(other).open(await reportFor(other), item);
            final view = await claims(owner).open(report, item);
            await answer(owner, view.claimId, [
              'consistent',
              'consistent',
              'consistent',
            ]);
            await staffClaims(_admin).decide(view.claimId, release: true);

            expect(
              [for (final (to, subject, _) in sent) (to, subject)],
              [
                ('owner@uni.edu', '$marino may have your item'),
                ('owner@uni.edu', 'Approved: collect your item at $marino'),
                ('other@uni.edu', 'Your claim has ended'),
              ],
            );
            final code = (await claims(owner).mine()).single.pickupCode!;
            for (final (_, _, text) in sent) {
              expect(text, isNot(contains(code)));
              expect(text, isNot(contains('concert')));
            }

            // The same in their inboxes, and the desk hears of each claim.
            Future<List<Notice>> inbox(String user) => Notice.db.find(
              admin().build(),
              where: (t) => t.userId.equals(UuidValue.fromString(user)),
              orderBy: (t) => t.id,
            );
            expect(
              [for (final n in await inbox(owner)) n.kind],
              [
                NoticeKind.deskInvite,
                NoticeKind.claimApproved,
              ],
            );
            expect(
              [for (final n in await inbox(other)) n.kind],
              [
                NoticeKind.claimEnded,
              ],
            );
            final desk = await inbox(_admin);
            expect(
              [for (final n in desk) n.kind],
              containsAll([
                NoticeKind.claimOpened,
                NoticeKind.claimAnswered,
              ]),
            );
            for (final n in [
              ...await inbox(owner),
              ...await inbox(other),
              ...desk,
            ]) {
              expect('${n.title} ${n.body}', isNot(contains(code)));
              expect('${n.title} ${n.body}', isNot(contains('concert')));
            }
          },
        );

        test('the desk hears once of a pickup nobody came for', () async {
          final mine = await released();
          await Claim.db.updateById(
            admin().build(),
            mine.claimId,
            columnValues: (t) => [
              t.collectBy(DateTime.now().toUtc().subtract(Duration(hours: 1))),
            ],
          );
          await runRetention(admin().build());
          await runRetention(admin().build());
          final overdue = await Notice.db.find(
            admin().build(),
            where: (t) =>
                t.userId.equals(UuidValue.fromString(_admin)) &
                t.kind.equals(NoticeKind.pickupOverdue),
          );
          expect(overdue.single.claimId, mine.claimId);
        });

        test(
          'a release gives the owner a code and a date to collect by',
          () async {
            final mine = await released();
            expect(mine.pickupCode, matches(RegExp(r'^[A-HJ-NP-Z2-9]{6}$')));
            expect(
              mine.collectBy!.difference(DateTime.now().toUtc()).inHours,
              inInclusiveRange(7 * 24 - 1, 7 * 24),
            );
            expect(mine.collectedAt, isNull);

            final entry = (await staffClaims(_admin).queue()).single;
            expect(entry.collectBy, mine.collectBy);
            final overview = await console(_admin).overview();
            expect(overview.readyForPickup, 1);
            expect(overview.pickupOverdue, 0);

            // Past the date it shows as overdue, and can still be collected.
            await Claim.db.updateById(
              admin().build(),
              mine.claimId,
              columnValues: (t) => [
                t.collectBy(
                  DateTime.now().toUtc().subtract(Duration(hours: 1)),
                ),
              ],
            );
            expect((await console(_admin).overview()).pickupOverdue, 1);
            await staffClaims(_admin).handOver(mine.pickupCode!);
          },
        );

        test('the desk holding it hands it over to the code, once', () async {
          final mine = await released();
          final code = mine.pickupCode!;
          await expectLater(staffClaims(_admin).handOver('AAAAAA'), noPickup);
          expect(await staffClaims(_admin).pickup('AAAAAA'), isNull);

          // Any desk can look the code up; only the holding desk hands over.
          final found = await staffClaims(_snellStaff).pickup(code);
          expect(found?.claimId, mine.claimId);
          expect(found?.heldAt, marino);
          await expectLater(staffClaims(_snellStaff).handOver(code), atMarino);

          // Typed as it reads on the phone: any case, with a dash.
          final typed =
              '${code.substring(0, 3).toLowerCase()}-${code.substring(3)}';
          final handed = await staffClaims(_admin).handOver(typed);
          expect(handed.collectedAt, isNotNull);
          expect(
            (await Item.db.findById(admin().build(), item))!.status,
            ItemStatus.closed,
          );
          final audit = await AuditLog.db.find(
            admin().build(),
            where: (t) => t.entity.equals('item') & t.entityId.equals(item),
            orderBy: (t) => t.id,
          );
          expect(audit.last.toState, ItemStatus.closed.name);
          expect(audit.last.actor, UuidValue.fromString(_admin));

          final after = (await claims(_owner).mine()).single;
          expect(after.collectedAt, isNotNull);
          expect(after.pickupCode, isNull, reason: 'used up');
          expect(after.message, startsWith('Collected'));

          await expectLater(staffClaims(_admin).handOver(code), noPickup);
          expect(await staffClaims(_admin).pickup(code), isNull);
          expect((await console(_admin).overview()).readyForPickup, 0);
          await expectLater(
            console(_admin).dispose(item),
            throwsA(
              isA<ClaimRejected>().having(
                (e) => e.reason,
                'reason',
                'That item has already left the desk.',
              ),
            ),
          );
        });

        test(
          'a claim released before pickup codes waits for nothing',
          () async {
            final mine = await released();
            await Claim.db.updateById(
              admin().build(),
              mine.claimId,
              columnValues: (t) => [t.pickupCode(null), t.collectBy(null)],
            );
            final legacy = (await claims(_owner).mine()).single;
            expect(legacy.pickupCode, isNull);
            expect(legacy.message, 'Approved. Collect it from $marino.');
            expect((await console(_admin).overview()).readyForPickup, 0);
          },
        );

        test('an item waiting for its owner is not disposed of', () async {
          await released();
          await expectLater(
            console(_admin).dispose(item),
            throwsA(
              isA<ClaimRejected>().having(
                (e) => e.reason,
                'reason',
                'This item is waiting for its owner to collect it.',
              ),
            ),
          );
        });

        test(
          'only staff hand over, and only the claimant sees the code',
          () async {
            final mine = await released();
            await expectLater(
              endpoints.admin.handOver(as(_owner), mine.pickupCode!),
              throwsA(isA<ServerpodInsufficientAccessException>()),
            );
            expect(await claims(_impostor).mine(), isEmpty);
            final packet = await staffClaims(_admin).packet(mine.claimId);
            expect(packet.collectBy, mine.collectBy);
            expect(packet.toJson().values, isNot(contains(mine.pickupCode)));
          },
        );
      });
    });
  });
}
