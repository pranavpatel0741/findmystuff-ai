import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lost_and_found_server/src/services/storage/azure_blob_storage.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

/// The storage calls take a session they never use.
class _Session implements Session {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final session = _Session();
  late List<http.Request> sent;
  late int tokensAsked;
  late Map<String, http.Response> replies;

  AzureBlobStorage storage({bool public = false}) {
    final client = MockClient((request) async {
      if (request.url.host == 'identity.local') {
        tokensAsked++;
        expect(request.headers['X-IDENTITY-HEADER'], 'shh');
        expect(request.url.queryParameters, {
          'resource': 'https://storage.azure.com/',
          'api-version': '2019-08-01',
          'client_id': 'app-id',
        });
        final soon = DateTime.now().add(const Duration(hours: 1));
        return http.Response(
          jsonEncode({
            'access_token': 'token-$tokensAsked',
            'expires_on': '${soon.millisecondsSinceEpoch ~/ 1000}',
          }),
          200,
        );
      }
      sent.add(request);
      return replies['${request.method} ${request.url.path}'] ??
          http.Response('', 500);
    });
    return AzureBlobStorage(
      storageId: public ? 'public' : 'private',
      account: 'findmystuff',
      container: public ? 'public' : 'private',
      public: public,
      auth: ManagedIdentityAuth(
        endpoint: Uri.parse('http://identity.local/msi/token'),
        secret: 'shh',
        clientId: 'app-id',
        client: client,
      ),
      client: client,
    );
  }

  setUp(() {
    sent = [];
    tokensAsked = 0;
    replies = {};
  });

  test('a photo is stored as a block blob, signed in as the app', () async {
    replies['PUT /private/items/7/a.jpg'] = http.Response('', 201);
    final s = storage();
    await s.storeFile(
      session: session,
      path: 'items/7/a.jpg',
      byteData: ByteData.sublistView(Uint8List.fromList([1, 2, 3])),
    );
    await s.storeFile(
      session: session,
      path: 'items/7/a.jpg',
      byteData: ByteData.sublistView(Uint8List.fromList([4])),
    );
    final put = sent.first;
    expect(
      put.url.toString(),
      'https://findmystuff.blob.core.windows.net/private/items/7/a.jpg',
    );
    expect(put.headers['x-ms-blob-type'], 'BlockBlob');
    expect(put.headers['Content-Type'], 'image/jpeg');
    expect(put.headers['x-ms-version'], AzureBlobStorage.apiVersion);
    expect(put.headers['Authorization'], 'Bearer token-1');
    expect(put.bodyBytes, [1, 2, 3]);
    // The token is kept until it is nearly expired.
    expect(tokensAsked, 1);
  });

  test('reading a photo, and one that is not there', () async {
    replies['GET /private/a.jpg'] = http.Response.bytes([9, 8], 200);
    replies['GET /private/gone.jpg'] = http.Response('', 404);
    final s = storage();
    final got = await s.retrieveFile(session: session, path: 'a.jpg');
    expect(got!.buffer.asUint8List(), [9, 8]);
    expect(await s.retrieveFile(session: session, path: 'gone.jpg'), isNull);
  });

  test('checking and deleting; deleting what is gone is fine', () async {
    replies['HEAD /private/a.jpg'] = http.Response('', 200);
    replies['HEAD /private/b.jpg'] = http.Response('', 404);
    replies['DELETE /private/a.jpg'] = http.Response('', 202);
    replies['DELETE /private/b.jpg'] = http.Response('', 404);
    final s = storage();
    expect(await s.fileExists(session: session, path: 'a.jpg'), isTrue);
    expect(await s.fileExists(session: session, path: 'b.jpg'), isFalse);
    await s.deleteFile(session: session, path: 'a.jpg');
    await s.deleteFile(session: session, path: 'b.jpg');
  });

  test('a failed call says so instead of losing the photo quietly', () async {
    final s = storage();
    await expectLater(
      s.storeFile(
        session: session,
        path: 'a.jpg',
        byteData: ByteData(1),
      ),
      throwsA(isA<CloudStorageException>()),
    );
    await expectLater(
      s.retrieveFile(session: session, path: 'a.jpg'),
      throwsA(isA<CloudStorageException>()),
    );
  });

  test('only the public container gives links', () async {
    expect(
      '${await storage(public: true).getPublicUrl(session: session, path: 'blur/7.jpg')}',
      'https://findmystuff.blob.core.windows.net/public/blur/7.jpg',
    );
    expect(
      await storage().getPublicUrl(session: session, path: 'items/7/a.jpg'),
      isNull,
    );
    expect(
      await storage().createDirectFileUploadDescription(
        session: session,
        path: 'x',
      ),
      isNull,
    );
  });
}
