import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:lost_and_found_server/src/services/agent_access.dart';
import 'package:test/test.dart';

import '../support/desks.dart';
import 'test_tools/serverpod_test_tools.dart';

const _alice = '11111111-1111-4111-8111-111111111111';
const _bob = '22222222-2222-4222-8222-222222222222';

void main() {
  withServerpod('ItemsEndpoint', (sessionBuilder, endpoints) {
    TestSessionBuilder as(String user, [Set<Scope> scopes = const {}]) =>
        sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(user, {
            ...scopes,
            AgentAccess.person,
          }),
        );

    /// Logged by [user] as staff at their desk.
    Future<Item> report(String user) async {
      await joinDesk(sessionBuilder.build(), user);
      final photo = base64Encode(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0]));
      final id = await endpoints.intake.submitFound(
        as(user, {Scope.admin}),
        photos: [photo, photo, photo],
        category: 'Bag/Backpack',
        flags: [],
        location: 'Library',
      );
      return (await Item.db.findById(sessionBuilder.build(), id))!;
    }

    group('requires login', () {
      test('for reading', () async {
        await expectLater(
          endpoints.items.getById(sessionBuilder, 1),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
      });
    });

    test('an item records the desk that logged it, and who', () async {
      final item = await report(_alice);
      expect(item.reporterId, UuidValue.fromString(_alice));
      final desk = await Desk.db.findById(sessionBuilder.build(), item.deskId!);
      expect(desk?.name, marino);
      expect(
        (await endpoints.items.getById(as(_bob), item.id!)),
        isNull,
        reason: 'not listed until the pipeline publishes it',
      );
    });

    test('the app cannot change or delete an item', () {
      // Anyone who could set a status could relist a released item, hide
      // one from search or skip review; one who could delete it would take
      // the claims and signed decisions with it. State changes go through
      // desk intake, the pipeline and the staff console, all audited.
      final api = File('lib/src/generated/protocol.yaml').readAsLinesSync();
      final start = api.indexOf('items:');
      final methods = [
        for (final line
            in api.skip(start + 1).takeWhile((l) => l.startsWith('  ')))
          line.trim().replaceAll(RegExp(r'^- |:$'), ''),
      ];
      expect(methods, ['getById']);
    });

    test('an item with a claim on it cannot be deleted', () async {
      final session = sessionBuilder.build();
      final item = await report(_alice);
      final filed = await LossReport.db.insertRow(
        session,
        LossReport(
          userId: UuidValue.fromString(_bob),
          text: 'navy backpack',
          fields: [],
          filedAt: DateTime.now().toUtc(),
          state: LossReportState.open,
          embeddingModel: 'm',
        ),
      );
      await Claim.db.insertRow(
        session,
        Claim(
          itemId: item.id!,
          reportId: filed.id!,
          claimantId: UuidValue.fromString(_bob),
          openedAt: DateTime.now().toUtc(),
          status: ClaimStatus.inReview,
          reportPredatesListing: false,
          retryAllowed: false,
        ),
      );
      await expectLater(
        session.db.transaction(
          (t) => Item.db.deleteRow(session, item, transaction: t),
        ),
        throwsA(isA<DatabaseException>()),
      );
      await expectLater(
        session.db.transaction(
          (t) => LossReport.db.deleteRow(session, filed, transaction: t),
        ),
        throwsA(isA<DatabaseException>()),
      );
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
