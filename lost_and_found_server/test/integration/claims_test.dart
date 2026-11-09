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
          expect(mine.message, 'Approved. Collect it from $marino.');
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
          final view = await claims(_owner).open(await reportFor(_owner), item);

          Future<Set<int>> items(String user, {bool all = false}) async => {
            for (final i in await console(user).items('all', allDesks: all))
              i.id,
          };
          expect(await items(_admin), {item});
          expect(await items(_snellStaff), {atSnell});
          expect(await items(_admin, all: true), {item, atSnell});

          Future<Set<int>> queue(String user, {bool all = false}) async => {
            for (final c in await staffClaims(user).queue(allDesks: all))
              c.claimId,
          };
          expect(await queue(_admin), {view.claimId});
          expect(await queue(_snellStaff), isEmpty);
          expect(await queue(_snellStaff, all: true), {view.claimId});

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
    });
  });
}
