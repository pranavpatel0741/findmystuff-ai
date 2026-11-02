import 'dart:convert';
import 'dart:typed_data';

import 'package:lost_and_found_server/src/generated/protocol.dart';
import 'package:lost_and_found_server/src/seal/seal.dart';
import 'package:serverpod/serverpod.dart';
import 'package:lost_and_found_server/src/services/agent_access.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

const _finder = '44444444-4444-4444-8444-444444444444';
const _seeker = '55555555-5555-4555-8555-555555555555';
const _admin = '66666666-6666-4666-8666-666666666666';

/// A tiny byte string that starts like a JPEG; the endpoint checks the
/// signature, the vision step reads the content.
String _photo(int n) =>
    base64Encode(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, n]));

void main() {
  withServerpod('IntakeEndpoint (M2)', (sessionBuilder, endpoints) {
    TestSessionBuilder as(String user, [Set<Scope> scopes = const {}]) =>
        sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            user,
            // Signed in to the app, as every account is.
            {...scopes, AgentAccess.person},
          ),
        );

    Future<int> submit({
      List<String>? photos,
      String category = 'Bag/Backpack',
      List<IntakeFlag> flags = const [IntakeFlag.closedWithContents],
      String location = 'Snell Library, 2nd floor',
      String user = _finder,
    }) => endpoints.intake.submitFound(
      as(user),
      photos: photos ?? [_photo(1), _photo(2), _photo(3)],
      category: category,
      flags: flags,
      location: location,
      intakeMillis: 21000,
    );

    Matcher rejected(String reason) => throwsA(
      isA<IntakeRejected>().having((e) => e.reason, 'reason', reason),
    );

    test('requires login', () async {
      await expectLater(
        endpoints.intake.submitFound(
          sessionBuilder,
          photos: [_photo(1), _photo(2), _photo(3)],
          category: 'Keys',
          flags: [],
          location: 'Cafe',
        ),
        throwsA(isA<ServerpodUnauthenticatedException>()),
      );
    });

    group('refuses', () {
      test('fewer than 3 or more than 5 photos', () async {
        await expectLater(
          submit(photos: [_photo(1), _photo(2)]),
          rejected('Add 3 to 5 photos.'),
        );
        await expectLater(
          submit(photos: [for (var i = 0; i < 6; i++) _photo(i)]),
          rejected('Add 3 to 5 photos.'),
        );
      });

      test('something that is not an image', () async {
        final notImage = base64Encode(utf8.encode('hello, not a photo'));
        await expectLater(
          submit(photos: [_photo(1), _photo(2), notImage]),
          rejected('One of the photos is not an image.'),
        );
        await expectLater(
          submit(photos: [_photo(1), _photo(2), '%%%']),
          rejected('One of the photos could not be read.'),
        );
      });

      test('a missing location or category', () async {
        await expectLater(
          submit(location: '   '),
          rejected('Add where you found it.'),
        );
        await expectLater(
          submit(category: ''),
          rejected('Pick what kind of item it is.'),
        );
        await expectLater(
          submit(category: 'Umbrella'),
          rejected('Pick what kind of item it is.'),
          reason: 'only listed categories: each has its skill',
        );
      });
    });

    group('a valid intake', () {
      late int itemId;

      setUp(() async => itemId = await submit());

      test('belongs to the finder, with flags and timing', () async {
        final mine = (await endpoints.items.getMyReports(
          as(_finder),
        )).singleWhere((i) => i.id == itemId);
        expect(mine.type, ItemType.found);
        expect(mine.location, 'Snell Library, 2nd floor');
        expect(mine.flags, [IntakeFlag.closedWithContents]);
        expect(mine.intakeMillis, 21000);
      });

      test('keeps the sharp photos in private storage only', () async {
        final session = as(_admin, {Scope.admin}).build();
        final sealed = await ScopedSession(
          session,
          scope: SessionScope.admin,
        ).itemSealed(itemId);
        final keys = sealed!.sharpImageKeys!;
        expect(keys, hasLength(3));
        for (final key in keys) {
          expect(
            await session.storage.fileExists(storageId: 'private', path: key),
            isTrue,
          );
          expect(
            await session.storage.fileExists(storageId: 'public', path: key),
            isFalse,
          );
        }

        final photos = await sealedPhotos(session, itemId);
        expect(
          [
            for (final p in photos)
              base64Encode(
                p.buffer.asUint8List(p.offsetInBytes, p.lengthInBytes),
              ),
          ],
          [_photo(1), _photo(2), _photo(3)],
        );
      });
      test(
        'keeps a photo of the contents private, apart from the rest',
        () async {
          final id = await endpoints.intake.submitFound(
            as(_finder),
            photos: [_photo(1), _photo(2), _photo(3)],
            category: 'Bag/Backpack',
            flags: [IntakeFlag.closedWithContents],
            location: 'Library',
            contentsPhoto: _photo(9),
          );
          final session = as(_admin, {Scope.admin}).build();
          final sealed = await ScopedSession(
            session,
            scope: SessionScope.admin,
          ).itemSealed(id);
          expect(sealed!.sharpImageKeys, hasLength(3));
          final key = sealed.contentsImageKey!;
          expect(sealed.sharpImageKeys, isNot(contains(key)));
          expect(
            await session.storage.fileExists(storageId: 'private', path: key),
            isTrue,
          );
          expect(
            await session.storage.fileExists(storageId: 'public', path: key),
            isFalse,
          );
        },
      );

      test(
        'queues the vision step instead of making the finder wait',
        () async {
          final rows = await sessionBuilder.build().db.unsafeQuery(
            'SELECT "serializedObject" FROM serverpod_future_call '
            "WHERE name = 'intakeVision'",
          );
          expect(
            rows.map((r) => jsonDecode(r[0] as String)['itemId']),
            contains(itemId),
          );
        },
      );

      test('is invisible to other users until it is published', () async {
        expect(await endpoints.items.getById(as(_seeker), itemId), isNull);
      });

      test('records the vision output sealed', () async {
        final session = as(_admin, {Scope.admin}).build();
        await recordVisionOutput(
          session,
          itemId,
          title: 'backpack',
          description: 'navy nylon',
          attributes: '{"brand": "North Face"}',
          embedding: [0.1, 0.2],
          embeddingModel: 'm',
        );
        final admin = ScopedSession(session, scope: SessionScope.admin);
        expect((await admin.item(itemId))?.description, 'navy nylon');
        final sealed = await admin.itemSealed(itemId);
        expect(sealed?.attributes, contains('North Face'));
        expect(sealed?.sharpImageKeys, hasLength(3));
      });
    });
  });
}
