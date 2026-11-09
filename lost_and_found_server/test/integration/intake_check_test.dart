import 'dart:convert';

import 'package:image/image.dart' as img;
import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/seal/seal.dart' hide Console;
import 'package:lost_and_found_server/src/services/agent_access.dart';
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:lost_and_found_server/src/services/agents/intake_check/intake_check_agent.dart';
import 'package:lost_and_found_server/src/services/agents/intake_vision/intake_vision_agent.dart';
import 'package:lost_and_found_server/src/services/claims.dart';
import 'package:lost_and_found_server/src/services/console.dart';
import 'package:lost_and_found_server/src/services/intake_check_call.dart';
import 'package:lost_and_found_server/src/services/intake_vision_call.dart';
import 'package:lost_and_found_server/src/services/loss_search.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import '../support/desks.dart';
import '../support/hashing_embedder.dart';
import 'test_tools/serverpod_test_tools.dart';

const _staff = '40000000-0000-4000-8000-000000000001';
const _owner = '40000000-0000-4000-8000-000000000002';
const _snellStaff = '40000000-0000-4000-8000-000000000003';

class _Json implements JsonModel {
  _Json(this.reply);
  final Map<String, dynamic> Function(List<Map<String, dynamic>> parts) reply;

  @override
  Future<Map<String, dynamic>> generateJson({
    required String model,
    required String system,
    required List<Map<String, dynamic>> parts,
    required Map<String, dynamic> schema,
    double temperature = 0.2,
    ThinkingLevel? thinking,
  }) async => reply(parts);
}

final _vision = _Json(
  (_) => {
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
        'kind': 'marking',
        'feature': 'sticker',
        'detail': 'faded concert sticker, lower back panel',
        'confidence': 0.9,
      },
      {
        'kind': 'attachment',
        'feature': 'keychain',
        'detail': 'brass bottle opener on the main zip',
        'confidence': 0.9,
      },
      {
        'kind': 'damage',
        'feature': 'dent',
        'detail': 'dent on the upper front shoulder',
        'confidence': 0.9,
      },
    ],
    'text_visible': [],
    'contents_visible': [],
    'uncertain': [],
    'pii_detected': false,
    'pii_frames': [],
  },
);

/// Confirms every detail except those containing one of [doubtful].
IntakeCheckAgent _checker(Set<String> doubtful) => IntakeCheckAgent(
  _Json((parts) {
    final details =
        (jsonDecode(parts.last['text'] as String)
                as Map<String, dynamic>)['details_to_check']
            as List;
    return {
      'checks': [
        for (final d in details)
          {
            'detail': d['number'],
            'verdict': doubtful.any((w) => '${d['detail']}'.contains(w))
                ? 'doubtful'
                : 'confirmed',
          },
      ],
    };
  }),
);

final _photo = base64Encode(
  img.encodeJpg(
    img.fill(
      img.Image(width: 400, height: 300),
      color: img.ColorRgb8(20, 30, 70),
    ),
  ),
);

void main() {
  withServerpod('Intake check', (sessionBuilder, endpoints) {
    TestSessionBuilder as(String user, [Set<Scope> scopes = const {}]) =>
        sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(user, {
            ...scopes,
            AgentAccess.person,
          }),
        );
    Session server() => as(_staff, {Scope.admin}).build();
    Console console([String user = _staff]) =>
        Console(as(user, {Scope.admin}).build());

    late int item;

    setUp(() async {
      await joinDesk(sessionBuilder.build(), _staff);
      await joinDesk(sessionBuilder.build(), _snellStaff, snell);
      item = await endpoints.intake.submitFound(
        as(_staff, {Scope.admin}),
        photos: [_photo, _photo, _photo],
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
        checker: _checker({'dent'}),
      );
    });

    /// The details a fresh claim by [user] is graded on.
    Future<List<String>> askedAbout(String user) async {
      final report = await LossSearch(HashingEmbedder()).file(
        as(user).build(),
        text: 'navy North Face backpack, concert sticker, Snell Library',
        fields: [],
      );
      final view = await Claims(as(user).build()).open(report.reportId, item);
      final challenge = await Challenge.db.findFirstRow(
        server(),
        where: (t) => t.claimId.equals(view.claimId),
      );
      return challenge!.sealedDetails ?? const [];
    }

    test('a detail the check could not confirm waits for staff', () async {
      final view = await console().item(item);
      expect(view.status, ItemStatus.active, reason: 'listed all the same');
      final dent = view.checks.singleWhere((c) => c.detail.contains('dent'));
      expect(dent.verdict, DetailVerdict.doubtful);
      expect(dent.staff, isNull);
      expect(
        view.checks.where((c) => c.verdict == DetailVerdict.confirmed),
        hasLength(3),
        reason: 'the sticker, the keychain and the brand',
      );
      expect(view.features.join(' '), isNot(contains('dent')));
      expect(
        view.analysis!.seen
            .singleWhere((d) => d.detail.contains('dent'))
            .checked,
        'not confirmed: staff to check',
      );
      expect((await console().overview()).detailsToCheck, 1);
      expect((await console().items('check')).map((i) => i.id), [item]);

      final sealed = await ScopedSession(
        server(),
        scope: SessionScope.admin,
      ).itemSealed(item);
      expect(sealed!.checkPrompt, 'intake-check/2');
    });

    test('it is never asked about until staff confirm it', () async {
      expect((await askedAbout(_owner)).join(' '), isNot(contains('dent')));

      await console().decideDetail(item, 'mark', 2, true);
      final view = await console().item(item);
      expect(view.checks.singleWhere((c) => c.index == 2).staff, 'confirmed');
      expect(view.features.join(' '), contains('dent'));
      expect((await console().overview()).detailsToCheck, 0);

      final audit = await AuditLog.db.find(
        server(),
        where: (t) => t.entity.equals('item') & t.entityId.equals(item),
      );
      expect(
        audit.map((a) => a.reason),
        contains('confirmed mark detail 3 after the intake check'),
      );
    });

    test('staff can remove it, and only the desk holding the item', () async {
      await expectLater(
        console(_snellStaff).decideDetail(item, 'mark', 2, false),
        throwsA(isA<ClaimRejected>()),
      );
      await console().decideDetail(item, 'mark', 2, false);
      final view = await console().item(item);
      expect(view.checks.singleWhere((c) => c.index == 2).staff, 'removed');
      expect(view.features.join(' '), isNot(contains('dent')));
      expect((await askedAbout(_owner)).join(' '), isNot(contains('dent')));
    });

    test('checking again keeps what staff decided', () async {
      await console().decideDetail(item, 'mark', 2, true);
      await IntakeCheckCall.run(server(), item, checker: _checker({'dent'}));
      final view = await console().item(item);
      expect(view.checks.singleWhere((c) => c.index == 2).staff, 'confirmed');
      expect(view.features.join(' '), contains('dent'));
    });

    test('nothing confirmed leaves nothing to ask', () async {
      await IntakeCheckCall.run(
        server(),
        item,
        checker: _checker({'sticker', 'keychain', 'dent', 'North Face'}),
      );
      final view = await console().item(item);
      expect(view.features, isEmpty);
      expect(view.unverifiable, isTrue);

      await console().decideDetail(item, 'mark', 0, true);
      await console().decideDetail(item, 'mark', 1, true);
      expect((await console().item(item)).unverifiable, isFalse);
    });

    test('staff can run the check again, at their desk only', () async {
      await console().recheckDetails(item);
      final rows = await sessionBuilder.build().db.unsafeQuery(
        'SELECT "serializedObject" FROM serverpod_future_call '
        "WHERE name = 'intakeCheck'",
      );
      expect(
        rows.map((r) => jsonDecode(r[0] as String)['itemId']),
        contains(item),
      );
      await expectLater(
        console(_snellStaff).recheckDetails(item),
        throwsA(isA<ClaimRejected>()),
      );
    });

    test('a failed check does not hold up the listing', () async {
      final broken = await endpoints.intake.submitFound(
        as(_staff, {Scope.admin}),
        photos: [_photo, _photo, _photo],
        category: 'Bag/Backpack',
        flags: [],
        location: 'Snell Library',
      );
      await IntakeVisionCall.process(
        server(),
        IntakeJob(
          itemId: broken,
          category: 'Bag/Backpack',
          location: 'Snell Library',
          attempt: 0,
        ),
        agent: IntakeVisionAgent(_vision),
        embedder: HashingEmbedder(),
        checker: IntakeCheckAgent(
          _Json((_) => throw GeminiException('down', statusCode: 503)),
        ),
      );
      final view = await console().item(broken);
      expect(view.status, ItemStatus.active);
      expect(view.checks, isEmpty);
    });
  });
}
