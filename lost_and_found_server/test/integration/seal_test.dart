import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/seal/seal.dart';
import 'package:serverpod/serverpod.dart';
import 'package:lost_and_found_server/src/services/agent_access.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

/// M1 acceptance: a claimant-scoped session raises on every sealed field.
///
/// The fields are not listed here. They come from the generated schema
/// ([Protocol.targetTableDefinitions]), and a live-database check below fails
/// if any table or column exists that the generated schema does not cover.
///
/// Which columns are claimant-readable is policy, so it is pinned here rather
/// than read from the code under test: widening the seal must fail this file
/// until someone edits it on purpose.
const _claimantReadableByPolicy = {
  // deskId and the desk's name: where a seeker collects an item.
  'items': {'id', 'type', 'category', 'status', 'dateLostFound', 'deskId'},
  'desk': {'id', 'name'},
  'item_public': {
    'id',
    'itemId',
    'blurredImageKey',
    'coarseAttrs',
    'intakeDate',
  },
};

const _alice = '11111111-1111-4111-8111-111111111111';
const _bob = '22222222-2222-4222-8222-222222222222';
const _admin = '33333333-3333-4333-8333-333333333333';

void main() {
  final tables = Protocol.targetTableDefinitions;

  withServerpod('Seal (I1)', (sessionBuilder, endpoints) {
    Session as(String user, [Set<Scope> scopes = const {}]) => sessionBuilder
        .copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            user,
            // Signed in to the app, as every account is.
            {...scopes, AgentAccess.person},
          ),
        )
        .build();
    ScopedSession claimant([String user = _bob]) =>
        ScopedSession(as(user), scope: SessionScope.claimant);
    ScopedSession admin() =>
        ScopedSession(as(_admin, {Scope.admin}), scope: SessionScope.admin);

    for (final table in tables) {
      for (final column in table.columns) {
        final field = '${table.name}.${column.name}';
        final readable =
            _claimantReadableByPolicy[table.name]?.contains(column.name) ??
            false;
        if (readable) {
          test('claimant reads $field', () async {
            await expectLater(
              claimant().select(table.name, [column.name]),
              completes,
            );
          });
        } else {
          test('claimant raises on $field', () async {
            await expectLater(
              claimant().select(table.name, [column.name]),
              throwsA(
                isA<SealViolation>()
                    .having((e) => e.table, 'table', table.name)
                    .having((e) => e.column, 'column', column.name),
              ),
            );
          });
          test('admin reads $field', () async {
            await expectLater(
              admin().select(table.name, [column.name]),
              completes,
            );
          });
        }
      }
    }

    test('every live table and column is covered above', () async {
      final rows = await sessionBuilder.build().db.unsafeQuery(
        "SELECT table_name, column_name FROM information_schema.columns "
        "WHERE table_schema = 'public'",
      );
      final live = {for (final r in rows) '${r[0]}.${r[1]}'};
      final declared = {
        for (final t in tables)
          for (final c in t.columns) '${t.name}.${c.name}',
      };
      expect(live, isNotEmpty);
      expect(live.difference(declared), isEmpty);
    });

    test('the code allows exactly what the policy allows', () {
      expect(claimantReadableColumns, _claimantReadableByPolicy);
    });

    test('every claimant-readable column exists', () {
      final declared = {
        for (final t in tables)
          for (final c in t.columns) '${t.name}.${c.name}',
      };
      final allowed = {
        for (final e in claimantReadableColumns.entries)
          for (final c in e.value) '${e.key}.$c',
      };
      expect(allowed.difference(declared), isEmpty);
    });

    test('ItemSummary carries only claimant-readable columns', () {
      final fields = ItemSummary(
        id: 1,
        type: ItemType.found,
        category: 'Bag',
        status: ItemStatus.active,
        dateLostFound: DateTime.utc(2026),
        imageUrl: 'u',
        heldAt: 'h',
      ).toJson().keys.where((k) => !k.startsWith('__'));
      // imageUrl is item_public.blurredImageKey turned into a URL, and
      // heldAt is the name of the desk items.deskId points at.
      expect(
        _claimantReadableByPolicy['item_public'],
        contains('blurredImageKey'),
      );
      expect(_claimantReadableByPolicy['desk'], contains('name'));
      expect(fields.toSet(), {
        ..._claimantReadableByPolicy['items']!.difference({'deskId'}),
        'imageUrl',
        'heldAt',
      });
    });

    test('a table nobody declared is sealed by default', () async {
      await expectLater(
        claimant().select('table_added_next_year', ['notes']),
        throwsA(isA<SealViolation>()),
      );
    });

    test('admin scope needs an admin', () {
      expect(
        () => ScopedSession(as(_bob), scope: SessionScope.admin),
        throwsStateError,
      );
      expect(
        () => ScopedSession(sessionBuilder.build(), scope: SessionScope.admin),
        throwsStateError,
      );
    });

    group('reports', () {
      late Item alices;

      setUp(() async {
        // As desk intake and the vision pipeline leave it.
        final session = as(_admin, {Scope.admin});
        final desk = await Desk.db.insertRow(
          session,
          Desk(name: 'Seal test desk', active: true),
        );
        alices = await Item.db.insertRow(
          session,
          Item(
            type: ItemType.found,
            title: 'North Face backpack',
            description: 'navy, concert sticker on the back',
            category: 'Bag/Backpack',
            location: 'Snell Library',
            dateLostFound: DateTime.utc(2026, 10, 1),
            status: ItemStatus.active,
            reporterId: UuidValue.fromString(_alice),
            deskId: desk.id,
          ),
        );
        await ItemSealed.db.insertRow(
          session,
          ItemSealed(
            itemId: alices.id!,
            attributes: '{"brand": "North Face", "serial": "SN-123"}',
            embedding: [0.1, 0.2],
            embeddingModel: 'm',
            finderEmail: 'finder@example.edu',
          ),
        );
      });

      test(
        'another user sees only the summary, and where to collect it',
        () async {
          final seen = await claimant(_bob).summary(alices.id!);
          expect(seen?.category, 'Bag/Backpack');
          expect(seen?.heldAt, 'Seal test desk');
          for (final sealed in ['North Face', 'SN-123', 'finder@', 'Snell']) {
            expect('${seen?.toJson()}', isNot(contains(sealed)));
          }
        },
      );

      test('another user cannot reach the full row', () async {
        await expectLater(
          claimant(_bob).item(alices.id!),
          throwsA(isA<SealViolation>()),
        );
        await expectLater(
          claimant(_bob).itemSealed(alices.id!),
          throwsA(isA<SealViolation>()),
        );
      });

      test('the Vision output is sealed apart from the report', () async {
        final sealed = await admin().itemSealed(alices.id!);
        expect(sealed?.attributes, contains('SN-123'));
        expect(sealed?.embeddingModel, 'm');
        expect(
          (await admin().item(alices.id!))?.reporterId,
          UuidValue.fromString(_alice),
        );
      });

      test('the published view is claimant-readable', () async {
        await expectLater(claimant().itemPublic(alices.id!), completes);
      });
    });
  });
}
