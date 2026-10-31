import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

const _alice = '11111111-1111-4111-8111-111111111111';
const _bob = '22222222-2222-4222-8222-222222222222';

void main() {
  withServerpod('ItemsEndpoint', (sessionBuilder, endpoints) {
    TestSessionBuilder as(String user) => sessionBuilder.copyWith(
      authentication: AuthenticationOverride.authenticationInfo(user, {}),
    );

    Future<Item> report(String user) async {
      final photo = base64Encode(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0]));
      final id = await endpoints.intake.submitFound(
        as(user),
        photos: [photo, photo, photo],
        category: 'Bag/Backpack',
        flags: [],
        location: 'Library',
      );
      return (await endpoints.items.getMyReports(
        as(user),
      )).singleWhere((i) => i.id == id);
    }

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
      final item = await report(_alice);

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
      final item = await report(_alice);

      await expectLater(
        endpoints.items.updateStatus(as(_bob), item.id!, ItemStatus.closed),
        throwsA(isA<Exception>()),
      );
      await expectLater(
        endpoints.items.deleteItem(as(_bob), item.id!),
        throwsA(isA<Exception>()),
      );

      final updated = await endpoints.items.updateStatus(
        as(_alice),
        item.id!,
        ItemStatus.closed,
      );
      expect(updated.status, ItemStatus.closed);
      expect(await endpoints.items.deleteItem(as(_alice), item.id!), isTrue);
    });

    test('another user gets a summary, never the sealed detail', () async {
      final session = sessionBuilder.build();
      final saved = await Item.db.insertRow(
        session,
        Item(
          type: ItemType.found,
          title: 'North Face backpack',
          description: 'navy nylon',
          category: 'Bag/Backpack',
          location: 'Snell Library',
          dateLostFound: DateTime.utc(2026, 10, 1),
          status: ItemStatus.active,
          reporterId: UuidValue.fromString(_alice),
        ),
      );
      await ItemSealed.db.insertRow(
        session,
        ItemSealed(
          itemId: saved.id!,
          attributes: '{"hiddenDetails": {"serialNumbers": "SN-123"}}',
          embedding: List.filled(8, 0.1),
          embeddingModel: 'm',
        ),
      );

      final seen = await endpoints.items.getById(as(_bob), saved.id!);
      final wire = '${seen!.toJsonForProtocol()}';
      expect(seen.category, 'Bag/Backpack');
      for (final secret in ['SN-123', 'North Face', 'Snell', _alice]) {
        expect(wire, isNot(contains(secret)));
      }

      // The client package has no sealed model at all.
      final protocol = Directory(
        '../lost_and_found_client/lib/src/protocol',
      ).listSync().map((f) => f.path.split('/').last);
      expect(protocol, isNot(contains('item_sealed.dart')));
    });

    test('the reporter index survives the reporterId migration', () async {
      final rows = await sessionBuilder.build().db.unsafeQuery(
        "SELECT indexname FROM pg_indexes WHERE tablename = 'items'",
      );
      expect(rows.map((r) => r[0]), contains('items_reporter_idx'));
    });
  });
}
