import 'dart:convert';

import 'package:image/image.dart' as img;
import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/seal/seal.dart';
import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:lost_and_found_server/src/services/agents/intake_vision/intake_vision_agent.dart';
import 'package:lost_and_found_server/src/services/intake_vision_call.dart';
import 'package:lost_and_found_server/src/services/loss_search.dart';
import 'package:serverpod/serverpod.dart';
import 'package:lost_and_found_server/src/services/agent_access.dart';
import 'package:test/test.dart';

import '../support/hashing_embedder.dart';
import 'test_tools/serverpod_test_tools.dart';

const _finder = '77777777-7777-4777-8777-777777777777';
const _seeker = '88888888-8888-4888-8888-888888888888';
const _admin = '99999999-9999-4999-8999-999999999999';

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

/// A real, decodable photo filled with one colour, so tests can tell which
/// frame ended up as the public image.
String _photo(int r, int g, int b) => base64Encode(
  img.encodeJpg(
    img.fill(
      img.Image(width: 1200, height: 900),
      color: img.ColorRgb8(r, g, b),
    ),
  ),
);

final _red = _photo(220, 20, 20), _blue = _photo(20, 20, 220);

Map<String, dynamic> _backpack({List<int> piiFrames = const []}) => {
  'category': ['backpack'],
  'colours': [
    {'name': 'navy', 'confidence': 0.9},
  ],
  'brand': {
    'value': 'The North Face',
    'confidence': 0.6,
    'visible_where': 'zip pull',
  },
  'condition': {'wear': 'moderate', 'notes': ''},
  'distinguishing': [
    {
      'feature': 'sticker',
      'detail': 'faded concert sticker, lower back panel',
      'confidence': 0.9,
    },
  ],
  'text_visible': [],
  'contents_visible': [],
  'uncertain': [],
  'pii_detected': piiFrames.isNotEmpty,
  'pii_frames': piiFrames,
};

void main() {
  withServerpod('Publication (M3)', (sessionBuilder, endpoints) {
    TestSessionBuilder as(String user, [Set<Scope> scopes = const {}]) =>
        sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            user,
            // Signed in to the app, as every account is.
            {...scopes, AgentAccess.person},
          ),
        );
    Session adminSession() => as(_admin, {Scope.admin}).build();
    ScopedSession admin() =>
        ScopedSession(adminSession(), scope: SessionScope.admin);

    Future<int> handIn(List<String> photos) => endpoints.intake.submitFound(
      as(_finder),
      photos: photos,
      category: 'Bag/Backpack',
      flags: [],
      location: 'Snell Library',
    );

    Future<void> run(int itemId, Map<String, dynamic> reply) =>
        IntakeVisionCall.process(
          adminSession(),
          IntakeJob(
            itemId: itemId,
            category: 'Bag/Backpack',
            location: 'Snell Library',
            attempt: 0,
          ),
          agent: IntakeVisionAgent(_Model(reply)),
          embedder: HashingEmbedder(),
        );

    test('a received item is invisible to others until published', () async {
      final id = await handIn([_red, _red, _red]);

      expect((await admin().item(id))?.status, ItemStatus.received);
      expect((await admin().item(id))?.firstPublicVisibility, isNull);
      expect(await endpoints.items.getById(as(_seeker), id), isNull);
      final search = await LossSearch(HashingEmbedder()).file(
        as(_seeker).build(),
        text: 'navy backpack',
        fields: [],
      );
      expect(search.items.map((s) => s.id), isNot(contains(id)));
    });

    test('publication lists the item with a blurred public image', () async {
      final id = await handIn([_red, _red, _red]);
      final before = DateTime.now().toUtc();
      await run(id, _backpack());

      final item = (await admin().item(id))!;
      expect(item.status, ItemStatus.active);
      expect(
        item.firstPublicVisibility!.isAfter(
          before.subtract(const Duration(seconds: 1)),
        ),
        isTrue,
      );

      final view = (await admin().itemPublic(id))!;
      expect(view.coarseAttrs, {'category': 'Bag/Backpack', 'colour': 'navy'});
      final session = adminSession();
      expect(
        await session.storage.fileExists(
          storageId: 'public',
          path: view.blurredImageKey,
        ),
        isTrue,
      );
      final blurred = img.decodeJpg(
        (await session.storage.retrieveFile(
          storageId: 'public',
          path: view.blurredImageKey,
        ))!.buffer.asUint8List(),
      )!;
      expect(blurred.width, lessThanOrEqualTo(800));

      final sealed = (await admin().itemSealed(id))!;
      expect(sealed.visionModel, GeminiModels.defaultVision);
      expect(sealed.visionPrompt, IntakeVisionAgent.promptVersion);
      expect(sealed.visionSkill, startsWith('intake-vision-bags@'));
      expect(sealed.unverifiable, isFalse);
      expect(sealed.attributes, contains('concert sticker'));

      final seen = (await endpoints.items.getById(as(_seeker), id))!;
      expect(
        Uri.parse(seen.imageUrl!).queryParameters['path'],
        view.blurredImageKey,
      );
      expect('${seen.toJsonForProtocol()}', isNot(contains('North Face')));
    });

    test(
      'a frame with personal details never becomes the public image',
      () async {
        final id = await handIn([_red, _blue, _blue]);
        await run(id, _backpack(piiFrames: [0]));

        final view = (await admin().itemPublic(id))!;
        final data = await adminSession().storage.retrieveFile(
          storageId: 'public',
          path: view.blurredImageKey,
        );
        final centre = img
            .decodeJpg(data!.buffer.asUint8List())!
            .getPixel(400, 300);
        expect(centre.b, greaterThan(centre.r), reason: 'built from frame 1');
        expect((await admin().itemSealed(id))!.piiFrames, [0]);
      },
    );

    test('personal details in every frame keep it unpublished', () async {
      final id = await handIn([_red, _red, _red]);
      await run(id, _backpack(piiFrames: [0, 1, 2]));

      expect((await admin().item(id))?.status, ItemStatus.received);
      expect(await admin().itemPublic(id), isNull);
    });

    test('a plain item is published but marked unverifiable', () async {
      final id = await handIn([_red, _red, _red]);
      await run(id, {
        ..._backpack(),
        'distinguishing': [],
      });

      expect((await admin().item(id))?.status, ItemStatus.active);
      expect((await admin().itemSealed(id))?.unverifiable, isTrue);
    });

    test('running the pipeline twice publishes once', () async {
      final id = await handIn([_red, _red, _red]);
      await run(id, _backpack());
      final first = (await admin().item(id))!.firstPublicVisibility;
      await run(id, _backpack());

      final views = await adminSession().db.unsafeQuery(
        'SELECT count(*) FROM item_public WHERE "itemId" = $id',
      );
      expect(views.first.first, 1);
      expect((await admin().item(id))!.firstPublicVisibility, first);
    });
  });
}
