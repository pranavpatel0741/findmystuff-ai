import 'dart:convert';
import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:lost_and_found_server/src/endpoints/desks_endpoint.dart';
import 'package:lost_and_found_server/src/endpoints/admin_endpoint.dart';
import 'package:lost_and_found_server/src/endpoints/agent_access_endpoint.dart';
import 'package:lost_and_found_server/src/endpoints/claim_endpoint.dart';
import 'package:lost_and_found_server/src/endpoints/google_places_endpoint.dart';
import 'package:lost_and_found_server/src/endpoints/intake_endpoint.dart';
import 'package:lost_and_found_server/src/endpoints/items_endpoint.dart';
import 'package:lost_and_found_server/src/endpoints/notices_endpoint.dart';
import 'package:lost_and_found_server/src/endpoints/search_agent_endpoint.dart';
import 'package:lost_and_found_server/src/endpoints/search_endpoint.dart';
import 'package:lost_and_found_server/src/endpoints/staff_agent_endpoint.dart';
import 'package:lost_and_found_server/src/endpoints/user_profile_endpoint.dart';
import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/services/agent_access.dart';
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:lost_and_found_server/src/services/agents/grade/grade_agent.dart';
import 'package:lost_and_found_server/src/services/agents/intake_vision/intake_vision_agent.dart';
import 'package:lost_and_found_server/src/services/claims.dart';
import 'package:lost_and_found_server/src/services/intake_vision_call.dart';
import 'package:lost_and_found_server/src/services/loss_search.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:test/test.dart';

import '../support/hashing_embedder.dart';
import '../support/desks.dart';
import 'test_tools/serverpod_test_tools.dart';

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

/// Any 10 or more characters; tests only.
const _testPepper = 'test-pepper-0123456789'; // gitleaks:allow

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

/// The app endpoints a person uses: each must refuse agent tokens. The
/// structural test below keeps this list complete.
final _appEndpoints = <Endpoint>[
  AdminEndpoint(),
  AgentAccessEndpoint(),
  ClaimEndpoint(),
  GooglePlacesEndpoint(),
  IntakeEndpoint(),
  ItemsEndpoint(),
  NoticesEndpoint(),
  SearchEndpoint(),
  UserProfileEndpoint(),
];

void main() {
  test('every app endpoint requires a person, not an agent', () {
    for (final e in _appEndpoints) {
      expect(
        e.requiredScopes,
        contains(AgentAccess.person),
        reason: '${e.runtimeType}',
      );
    }
    // A new endpoint must be added to the list (and so require a person),
    // be an agent endpoint on purpose, or be open to anyone on purpose.
    final declared = [
      for (final f in Directory('lib/src/endpoints').listSync())
        if (f is File)
          for (final m in RegExp(
            r'class (\w+) extends Endpoint',
          ).allMatches(f.readAsStringSync()))
            m.group(1)!,
    ]..sort();
    expect(
      declared,
      [
        ...[for (final e in _appEndpoints) '${e.runtimeType}'],
        'SearchAgentEndpoint',
        'StaffAgentEndpoint',
        // The desk list: names, places and hours, like a sign on the wall.
        'DesksEndpoint',
      ]..sort(),
    );
    expect(SearchAgentEndpoint().requiredScopes, {AgentAccess.search});
    expect(DesksEndpoint().requireLogin, isFalse);
    expect(DesksEndpoint().requiredScopes, isEmpty);
  });

  test('an assistant sees sealed detail only when the server shares it', () {
    final view = AdminItemView(
      id: 1,
      category: 'Bag/Backpack',
      status: ItemStatus.active,
      location: 'Snell Library',
      atMyDesk: true,
      seesDetails: true,
      flags: [],
      intakeDate: DateTime.utc(2026, 11, 1),
      features: ['sticker: faded concert sticker'],
      contentsInside: ['black charger'],
      privateDetails: [],
      checks: [],
      personalDetailsInFrames: [],
      unverifiable: false,
      dueForDisposal: false,
      purged: false,
    );
    expect(
      StaffAgentEndpoint.itemView(view, share: false).sealedDetail,
      isNull,
    );
    expect(
      StaffAgentEndpoint.itemView(view, share: true).sealedDetail,
      ['sticker: faded concert sticker', 'inside: black charger'],
    );
    final wire = jsonEncode(
      StaffAgentEndpoint.itemView(view, share: false).toJson(),
    );
    expect(wire, isNot(contains('concert')));
    expect(wire, isNot(contains('charger')));
  });

  withServerpod('Agent access (M7b)', (sessionBuilder, endpoints) {
    const users = AuthUsers();
    late UuidValue staff, finder, student;

    TestSessionBuilder as(UuidValue user, Set<Scope> scopes) =>
        sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            user.uuid,
            scopes,
          ),
        );
    // People in the app.
    TestSessionBuilder staffPerson() =>
        as(staff, {Scope.admin, AgentAccess.person});
    TestSessionBuilder person(UuidValue user) => as(user, {AgentAccess.person});
    // Their assistants, with the scopes an agent token carries.
    TestSessionBuilder staffAgent() =>
        as(staff, {Scope.admin, AgentAccess.staff});
    TestSessionBuilder studentAgent() => as(student, {AgentAccess.search});

    setUp(() async {
      final s = sessionBuilder.build();
      staff = (await users.create(s)).id;
      finder = (await users.create(s)).id;
      student = (await users.create(s)).id;
      AgentTokens.sessions = ServerSideSessions(
        config: ServerSideSessionsConfig(
          sessionKeyHashPepper: _testPepper,
        ),
      );
    });

    Future<int> handIn() async {
      await joinDesk(sessionBuilder.build(), '$finder');
      await joinDesk(sessionBuilder.build(), '$staff');
      return endpoints.intake.submitFound(
        as(finder, {Scope.admin, AgentAccess.person}),
        photos: [_photo, _photo, _photo],
        category: 'Bag/Backpack',
        flags: [],
        location: 'Snell Library',
      );
    }

    Future<int> handInAndPublish() async {
      final id = await handIn();
      await IntakeVisionCall.process(
        staffPerson().build(),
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

    group('agents cannot use the app', () {
      test('a student\'s agent cannot reach app endpoints', () async {
        await expectLater(
          endpoints.search.myLossReports(studentAgent()),
          throwsA(isA<ServerpodInsufficientAccessException>()),
        );
        await expectLater(
          endpoints.agentAccess.createToken(
            studentAgent(),
            AgentKind.search,
            'another',
            7,
          ),
          throwsA(isA<ServerpodInsufficientAccessException>()),
          reason: 'an agent never makes its own tokens',
        );
      });

      test('a staff agent cannot release, dispose or export', () async {
        await expectLater(
          endpoints.admin.release(staffAgent(), 1, possessionProof: true),
          throwsA(isA<ServerpodInsufficientAccessException>()),
        );
        await expectLater(
          endpoints.admin.disposeItem(staffAgent(), 1),
          throwsA(isA<ServerpodInsufficientAccessException>()),
        );
        await expectLater(
          endpoints.admin.exportItemsCsv(staffAgent()),
          throwsA(isA<ServerpodInsufficientAccessException>()),
        );
      });

      test('and the staff agent endpoint is for agents only', () async {
        await expectLater(
          endpoints.staffAgent.overview(staffPerson()),
          throwsA(isA<ServerpodInsufficientAccessException>()),
        );
        await expectLater(
          endpoints.staffAgent.overview(studentAgent()),
          throwsA(isA<ServerpodInsufficientAccessException>()),
        );
        expect(
          (await endpoints.staffAgent.overview(staffAgent())).openReports,
          isA<int>(),
        );
      });
    });

    group('what a staff agent can do', () {
      test('read items without sealed detail by default', () async {
        final id = await handInAndPublish();
        final items = await endpoints.staffAgent.items(staffAgent(), 'all');
        final item = items.singleWhere((i) => i.id == id);
        expect(item.status, ItemStatus.active);
        expect(item.sealedDetail, isNull);
        expect(jsonEncode(item.toJson()), isNot(contains('concert')));
      });

      test('set a bin, audited as the staff member', () async {
        final id = await handIn();
        final view = await endpoints.staffAgent.setBin(staffAgent(), id, 'B-7');
        expect(view.bin, 'B-7');
        final log = await AuditLog.db.find(
          sessionBuilder.build(),
          where: (t) => t.entity.equals('item') & t.entityId.equals(id),
        );
        final entry = log.singleWhere((e) => e.reason == 'bin B-7');
        expect(entry.actor, staff);
        expect(
          (await endpoints.staffAgent.item(staffAgent(), id)).heldAt,
          marino,
        );
      });

      test(
        'only at the desk holding the item, like its staff member',
        () async {
          final id = await handIn();
          await joinDesk(sessionBuilder.build(), '$staff', snell);
          await expectLater(
            endpoints.staffAgent.setBin(staffAgent(), id, 'B-8'),
            throwsA(
              isA<ClaimRejected>().having(
                (e) => e.reason,
                'reason',
                'This item is at $marino. Staff there handle it.',
              ),
            ),
          );
        },
      );

      test('close a claim nobody answered, and only that', () async {
        final item = await handInAndPublish();
        final search = LossSearch(HashingEmbedder());
        Future<int> claimBy(UuidValue user) async {
          final report = await search.file(
            person(user).build(),
            text: 'navy North Face backpack, concert sticker, Snell Library',
            fields: [],
          );
          return (await Claims(
            person(user).build(),
          ).open(report.reportId, item)).claimId;
        }

        // Not the finder: nobody claims an item they handed in.
        final owner = (await users.create(sessionBuilder.build())).id;
        final unanswered = await claimBy(student);
        final answered = await claimBy(owner);
        await Claims(person(owner).build()).answer(
          answered,
          ['a band sticker', 'frayed strap', 'North Face'],
          GradeAgent(_Json({'result': 'consistent'})),
        );

        await endpoints.staffAgent.closeUnansweredClaim(
          staffAgent(),
          unanswered,
          'left without answering',
        );
        expect(
          (await endpoints.staffAgent.claimStatus(
            staffAgent(),
            unanswered,
          )).status,
          ClaimStatus.rejected,
        );
        await expectLater(
          endpoints.staffAgent.closeUnansweredClaim(
            staffAgent(),
            answered,
            null,
          ),
          throwsA(isA<ClaimRejected>()),
          reason: 'an answered claim is a person\'s decision',
        );
        final status = await endpoints.staffAgent.claimStatus(
          staffAgent(),
          answered,
        );
        expect(status.status, ClaimStatus.inReview);
        expect(status.answers, isNull, reason: 'not shared by default');
      });

      test('see the claim queue, never who is claiming', () async {
        final item = await handInAndPublish();
        await EmailAccount.db.insertRow(
          sessionBuilder.build(),
          EmailAccount(
            authUserId: student,
            email: 'claimant@uni.edu',
            passwordHash: 'unused',
          ),
        );
        final report = await LossSearch(HashingEmbedder()).file(
          person(student).build(),
          text: 'navy North Face backpack, concert sticker, Snell Library',
          fields: [],
        );
        await Claims(person(student).build()).open(report.reportId, item);

        // Staff in the console see who it is; their assistant never does.
        final console = await endpoints.admin.claimQueue(staffPerson());
        expect(console.single.claimant, 'claimant@uni.edu');
        final queue = await endpoints.staffAgent.claimQueue(staffAgent());
        expect(queue.single.itemId, item);
        expect(queue.single.claimant, isNull);
        expect(
          jsonEncode([for (final c in queue) c.toJson()]),
          isNot(contains('claimant@uni.edu')),
        );
      });
    });

    group('what a student\'s agent can do (A2A)', () {
      Future<LossReportResult> find(String text) =>
          SearchAgentEndpointCaller(studentAgent()).find(text);

      test('search as the student: recorded, public summaries only', () async {
        final item = await handInAndPublish();
        final result = await find(
          'navy North Face backpack, concert sticker, Snell Library',
        );
        expect(result.items.map((i) => i.id), contains(item));
        final wire = jsonEncode(result.toJson());
        for (final sealed in ['concert', 'frayed', 'North Face', 'Snell']) {
          expect(wire, isNot(contains(sealed)));
        }

        // The report is the student's own, as if filed in the app.
        final s = sessionBuilder.build();
        final report = await LossReport.db.findById(s, result.reportId);
        expect(report!.userId, student);
        expect(
          await ResultSet.db.count(
            s,
            where: (t) => t.reportId.equals(result.reportId),
          ),
          1,
          reason: 'every run is recorded (I6)',
        );

        final reports = await SearchAgentEndpointCaller(
          studentAgent(),
        ).myReports();
        expect(reports.single.reportId, result.reportId);
        final again = await SearchAgentEndpointCaller(
          studentAgent(),
        ).again(result.reportId);
        expect(again.items.map((i) => i.id), contains(item));
      });

      test('shares the student\'s daily report limit with the app', () async {
        for (var i = 0; i < LossSearch.maxReportsPerDay - 1; i++) {
          await LossSearch(
            HashingEmbedder(),
          ).file(person(student).build(), text: 'navy bag $i', fields: []);
        }
        await find('one through the agent');
        await expectLater(
          find('one too many'),
          throwsA(isA<LossReportRejected>()),
        );
      });

      test('cannot search someone else\'s report', () async {
        final theirs = await LossSearch(
          HashingEmbedder(),
        ).file(person(finder).build(), text: 'navy bag', fields: []);
        await expectLater(
          SearchAgentEndpointCaller(studentAgent()).again(theirs.reportId),
          throwsA(isA<LossReportRejected>()),
        );
      });

      test('only a search token reaches it', () async {
        await expectLater(
          endpoints.searchAgent.myReports(person(student)),
          throwsA(isA<ServerpodInsufficientAccessException>()),
        );
        await expectLater(
          endpoints.searchAgent.myReports(staffAgent()),
          throwsA(isA<ServerpodInsufficientAccessException>()),
        );
      });
    });

    group('agent tokens', () {
      test('created, used, listed and revoked by their owner', () async {
        final created = await endpoints.agentAccess.createToken(
          staffPerson(),
          AgentKind.staff,
          'Claude Desktop',
          7,
        );
        expect(created.info.label, 'Claude Desktop');

        final s = sessionBuilder.build();
        final auth = await AgentTokens.sessions!.authenticationHandler(
          s,
          created.token,
        );
        expect(auth!.authUserId, staff);
        expect(auth.scopes, {Scope.admin, AgentAccess.staff});
        expect(auth.scopes, isNot(contains(AgentAccess.person)));

        final mine = await endpoints.agentAccess.myTokens(staffPerson());
        expect(mine.single.kind, AgentKind.staff);

        await endpoints.agentAccess.revokeToken(staffPerson(), mine.single.id);
        expect(
          await AgentTokens.sessions!.authenticationHandler(s, created.token),
          isNull,
          reason: 'a revoked token stops working',
        );
        final log = await AuditLog.db.find(
          s,
          where: (t) => t.entity.equals('agent_token'),
        );
        expect(
          log.map((e) => e.reason),
          containsAll([
            'created staff token "Claude Desktop"',
            'revoked staff token "Claude Desktop"',
          ]),
        );
      });

      test('a student gets a search token, never a staff one', () async {
        final created = await endpoints.agentAccess.createToken(
          person(student),
          AgentKind.search,
          'Campus assistant',
          30,
        );
        final auth = await AgentTokens.sessions!.authenticationHandler(
          sessionBuilder.build(),
          created.token,
        );
        expect(auth!.scopes, {AgentAccess.search});
        await expectLater(
          endpoints.agentAccess.createToken(
            person(student),
            AgentKind.staff,
            'sneaky',
            7,
          ),
          throwsA(isA<AgentNotAllowed>()),
        );
      });

      test('limits: 1 to 30 days, 5 per person, own tokens only', () async {
        for (final days in [0, 31]) {
          await expectLater(
            endpoints.agentAccess.createToken(
              person(student),
              AgentKind.search,
              'x',
              days,
            ),
            throwsA(isA<AgentNotAllowed>()),
          );
        }
        for (var i = 0; i < AgentTokens.maxPerPerson; i++) {
          await endpoints.agentAccess.createToken(
            person(student),
            AgentKind.search,
            'agent $i',
            7,
          );
        }
        await expectLater(
          endpoints.agentAccess.createToken(
            person(student),
            AgentKind.search,
            'one more',
            7,
          ),
          throwsA(isA<AgentNotAllowed>()),
        );
        final theirs = (await endpoints.agentAccess.myTokens(
          person(student),
        )).first;
        await expectLater(
          endpoints.agentAccess.revokeToken(person(finder), theirs.id),
          throwsA(isA<AgentNotAllowed>()),
        );
      });
    });
  });
}

/// Drives the student agent endpoint's logic with an offline embedder: the
/// endpoint itself needs a Gemini key, so tests call [LossSearch] the way it
/// does, with the same signed-in session.
class SearchAgentEndpointCaller {
  SearchAgentEndpointCaller(this._builder);
  final TestSessionBuilder _builder;

  Future<LossReportResult> find(String text) => LossSearch(
    HashingEmbedder(),
  ).file(_builder.build(), text: text, fields: []);

  Future<LossReportResult> again(int reportId) =>
      LossSearch(HashingEmbedder()).searchAgain(_builder.build(), reportId);

  Future<List<AgentReportView>> myReports() =>
      SearchAgentEndpoint().myReports(_builder.build());
}
