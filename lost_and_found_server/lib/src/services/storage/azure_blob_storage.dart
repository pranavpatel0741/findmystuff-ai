import 'dart:convert';
import 'dart:io' show HttpDate, Platform;
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

/// Photos in Azure Blob Storage, one container per storage id: "public"
/// for the blurred photos anyone may see, "private" for the sharp ones only
/// the server reads. Serverpod has no Azure package, so this speaks the
/// Blob REST API for the five things the app does: store, read, check,
/// delete, and link to a public photo.
class AzureBlobStorage extends CloudStorage {
  AzureBlobStorage({
    required String storageId,
    required this.account,
    required this.container,
    required this.auth,
    this.public = false,
    Uri? endpoint,
    http.Client? client,
  }) : _base = endpoint ?? Uri.parse('https://$account.blob.core.windows.net'),
       _http = client ?? http.Client(),
       super(storageId);

  /// Blob Storage for the account in AZURE_STORAGE_ACCOUNT, signed in as the
  /// server's managed identity; null when the setting is missing, and the
  /// server keeps photos in its database.
  static (AzureBlobStorage, AzureBlobStorage)? fromEnvironment() {
    final account = Platform.environment['AZURE_STORAGE_ACCOUNT'];
    if (account == null || account.isEmpty) return null;
    final auth = ManagedIdentityAuth.fromEnvironment();
    return (
      AzureBlobStorage(
        storageId: 'public',
        account: account,
        container: 'public',
        auth: auth,
        public: true,
      ),
      AzureBlobStorage(
        storageId: 'private',
        account: account,
        container: 'private',
        auth: auth,
      ),
    );
  }

  /// Blob REST API version every request asks for.
  static const apiVersion = '2021-08-06';

  final String account;
  final String container;
  final BlobAuth auth;

  /// Anyone may read it: blobs get a public link.
  final bool public;

  final Uri _base;
  final http.Client _http;

  Uri _url(String path) => _base.replace(
    pathSegments: [
      ..._base.pathSegments.where((s) => s.isNotEmpty),
      container,
      ...path.split('/'),
    ],
  );

  Future<http.Response> _send(
    String method,
    String path, {
    Uint8List? body,
    Map<String, String> headers = const {},
  }) async {
    final request = http.Request(method, _url(path))
      ..headers.addAll({
        'x-ms-version': apiVersion,
        'x-ms-date': HttpDate.format(DateTime.now().toUtc()),
        ...headers,
      });
    if (body != null) request.bodyBytes = body;
    await auth.sign(request, account);
    // A storage call that hangs must not hold up the background jobs, which
    // run one at a time.
    return http.Response.fromStream(
      await _http.send(request).timeout(requestTimeout),
    );
  }

  /// The longest a request may wait for Blob Storage to start answering.
  static const requestTimeout = Duration(seconds: 30);

  Never _failed(String what, http.Response r) => throw CloudStorageException(
    '$what failed: ${r.statusCode} ${r.reasonPhrase ?? ''}',
  );

  @override
  Future<void> storeFile({
    required Session session,
    required String path,
    required ByteData byteData,
    DateTime? expiration,
    bool verified = true,
  }) async {
    // Blob Storage has no per-file expiry; retention deletes photos itself.
    final r = await _send(
      'PUT',
      path,
      body: byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      ),
      headers: {
        'x-ms-blob-type': 'BlockBlob',
        'Content-Type': _contentType(path),
      },
    );
    if (r.statusCode != 201) _failed('Storing $path', r);
  }

  @override
  Future<ByteData?> retrieveFile({
    required Session session,
    required String path,
  }) async {
    final r = await _send('GET', path);
    if (r.statusCode == 404) return null;
    if (r.statusCode != 200) _failed('Reading $path', r);
    return ByteData.sublistView(r.bodyBytes);
  }

  @override
  Future<Uri?> getPublicUrl({
    required Session session,
    required String path,
  }) async => public ? _url(path) : null;

  @override
  Future<bool> fileExists({
    required Session session,
    required String path,
  }) async {
    final r = await _send('HEAD', path);
    if (r.statusCode == 404) return false;
    if (r.statusCode != 200) _failed('Checking $path', r);
    return true;
  }

  @override
  Future<void> deleteFile({
    required Session session,
    required String path,
  }) async {
    final r = await _send('DELETE', path);
    if (r.statusCode != 202 && r.statusCode != 404) {
      _failed('Deleting $path', r);
    }
  }

  /// Photos are uploaded through the server, which checks them first.
  @override
  Future<String?> createDirectFileUploadDescription({
    required Session session,
    required String path,
    Duration expirationDuration = const Duration(minutes: 10),
    int maxFileSize = 10 * 1024 * 1024,
  }) async => null;

  @override
  Future<bool> verifyDirectFileUpload({
    required Session session,
    required String path,
  }) async => false;

  static String _contentType(String path) =>
      switch (path.split('.').last.toLowerCase()) {
        'jpg' || 'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        'webp' => 'image/webp',
        _ => 'application/octet-stream',
      };
}

/// How a request to Blob Storage proves who sent it.
abstract class BlobAuth {
  Future<void> sign(http.Request request, String account);
}

/// The server's managed identity on Azure: a token from the identity
/// endpoint the platform gives the container, kept until a few minutes
/// before it expires. No key lives in the app.
class ManagedIdentityAuth implements BlobAuth {
  ManagedIdentityAuth({
    required this.endpoint,
    required this.secret,
    this.clientId,
    http.Client? client,
  }) : _http = client ?? http.Client();

  /// From IDENTITY_ENDPOINT and IDENTITY_HEADER, which Container Apps sets,
  /// and AZURE_CLIENT_ID for a user-assigned identity.
  factory ManagedIdentityAuth.fromEnvironment() {
    final env = Platform.environment;
    final endpoint = env['IDENTITY_ENDPOINT'];
    final secret = env['IDENTITY_HEADER'];
    if (endpoint == null || secret == null) {
      throw StateError(
        'AZURE_STORAGE_ACCOUNT is set but the container has no managed '
        'identity (IDENTITY_ENDPOINT, IDENTITY_HEADER).',
      );
    }
    return ManagedIdentityAuth(
      endpoint: Uri.parse(endpoint),
      secret: secret,
      clientId: env['AZURE_CLIENT_ID'],
    );
  }

  final Uri endpoint;
  final String secret;
  final String? clientId;
  final http.Client _http;

  String? _token;
  DateTime _expires = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  Future<void> sign(http.Request request, String account) async {
    request.headers['Authorization'] = 'Bearer ${await _current()}';
  }

  Future<String> _current() async {
    if (_token != null &&
        DateTime.now().isBefore(
          _expires.subtract(const Duration(minutes: 5)),
        )) {
      return _token!;
    }
    final r = await _http
        .get(
          endpoint.replace(
            queryParameters: {
              'resource': 'https://storage.azure.com/',
              'api-version': '2019-08-01',
              'client_id': ?clientId,
            },
          ),
          headers: {'X-IDENTITY-HEADER': secret},
        )
        .timeout(const Duration(seconds: 10));
    if (r.statusCode != 200) {
      throw CloudStorageException(
        'No storage token from the managed identity: ${r.statusCode}',
      );
    }
    final json = jsonDecode(r.body) as Map<String, dynamic>;
    _token = json['access_token'] as String;
    _expires = DateTime.fromMillisecondsSinceEpoch(
      int.parse('${json['expires_on']}') * 1000,
    );
    return _token!;
  }
}
