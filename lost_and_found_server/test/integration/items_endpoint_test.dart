import 'dart:io';

import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/services/agents/matching_agent.dart';
import 'package:lost_and_found_server/src/services/agents/vision_agent.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_test/serverpod_test.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

const _alice = '11111111-1111-4111-8111-111111111111';
const _bob = '22222222-2222-4222-8222-222222222222';

void main() {
  withServerpod('ItemsEndpoint', (sessionBuilder, endpoints) {
    TestSessionBuilder as(String user) => sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(user, {}),
        );

    Future<Item> reportFound(String user) => endpoints.items.reportFound(
          as(user),
          title: 'Backpack',
          description: 'navy nylon',
          category: 'Bag/Backpack',
          location: 'Library',
          dateLostFound: DateTime.utc(2026, 10, 1),
        );

    group('requires login', () {
      test('for reading', () async {
        await expectLater(
          endpoints.items.getMyReports(sessionBuilder),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
        await expectLater(
          endpoints.items.getById(sessionBuilder, 1),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
      });

      test('for writing', () async {
        await expectLater(
          endpoints.items.deleteItem(sessionBuilder, 1),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
      });
    });

    test('a report belongs to the signed-in user', () async {
      final item = await reportFound(_alice);

      expect(item.reporterId, UuidValue.fromString(_alice));
      expect(
        (await endpoints.items.getMyReports(as(_alice))).map((i) => i.id),
        contains(item.id),
      );
      expect(
        (await endpoints.items.getMyReports(as(_bob))).map((i) => i.id),
        isNot(contains(item.id)),
      );
    });

    test('only the reporter can change or delete an item', () async {
      final item = await reportFound(_alice);

      await expectLater(
        endpoints.items.updateStatus(as(_bob), item.id!, ItemStatus.closed),
        throwsA(isA<Exception>()),
      );
      await expectLater(
        endpoints.items.deleteItem(as(_bob), item.id!),
        throwsA(isA<Exception>()),
      );

      final updated = await endpoints.items
          .updateStatus(as(_alice), item.id!, ItemStatus.closed);
      expect(updated.status, ItemStatus.closed);
      expect(await endpoints.items.deleteItem(as(_alice), item.id!), isTrue);
    });

    test('sealed fields never leave the server', () async {
      final session = sessionBuilder.build();
      final saved = await Item.db.insertRow(
        session,
        Item(
          type: ItemType.found,
          title: 'backpack',
          description: 'navy nylon',
          category: 'Bag/Backpack',
          location: 'Library',
          dateLostFound: DateTime.utc(2026, 10, 1),
          status: ItemStatus.active,
          reporterId: UuidValue.fromString(_alice),
          aiAnalysis: '{"hiddenDetails": {"serialNumbers": "SN-123"}}',
          embedding: List.filled(VisionAgent.embeddingDimensions, 0.1),
          embeddingModel: VisionAgent.embeddingModel,
        ),
      );

      final seen = await endpoints.items.getById(as(_bob), saved.id!);
      final wire = seen!.toJsonForProtocol();
      expect(wire.keys, isNot(contains('aiAnalysis')));
      expect(wire.keys, isNot(contains('embedding')));
      expect(wire.keys, isNot(contains('embeddingModel')));
      expect('$wire', isNot(contains('SN-123')));

      // The generated client model has no such fields at all.
      final client = File('../lost_and_found_client/lib/src/protocol/item.dart')
          .readAsStringSync();
      expect(client, isNot(contains('aiAnalysis')));
      expect(client, isNot(contains('embedding')));
    });

    test('the reporter index survives the reporterId migration', () async {
      final rows = await sessionBuilder.build().db.unsafeQuery(
            "SELECT indexname FROM pg_indexes WHERE tablename = 'items'",
          );
      expect(rows.map((r) => r[0]), contains('items_reporter_idx'));
    });

    test('mismatched embedding dimensions raise instead of scoring 0', () {
      final agent = MatchingAgent(
        session: sessionBuilder.build(),
        geminiApiKey: 'unused',
      );
      expect(() => agent.cosineSimilarity([1, 0], [1, 0, 0]),
          throwsA(isA<StateError>()));
      expect(agent.cosineSimilarity([1, 0], [1, 0]), closeTo(1, 1e-9));
    });
  });

  test('the vision agent refuses photo URLs instead of fetching them',
      () async {
    final agent = VisionAgent(apiKey: 'unused');
    await expectLater(
      agent.analyzePhotos(['http://169.254.169.254/latest/meta-data']),
      throwsA(predicate((e) => '$e'.contains('not URLs'))),
    );
    agent.dispose();
  });
}
