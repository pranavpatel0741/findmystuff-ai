import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/services/api_service.dart';

import 'support/fakes.dart';

/// A photo of [width] by [height] in random colours: too noisy to compress,
/// so it stays large.
XFile _noisyPhoto(int width, int height) {
  final random = Random(1);
  final image = img.Image(width: width, height: height);
  for (final p in image) {
    p.setRgb(random.nextInt(256), random.nextInt(256), random.nextInt(256));
  }
  return XFile.fromData(img.encodePng(image), name: 'big.png');
}

final _small = XFile.fromData(base64Decode(png), name: 'small.png');

/// What ApiService sends the server for each call: the screens' tests use a
/// fake in its place, so this is where its own work is checked.
void main() {
  late FakeServer server;
  final api = ApiService();

  setUp(() async => server = await fakeServer());

  group('logging a found item', () {
    test('sends small photos as they are, and no blank notes', () async {
      server.answers['intake.submitFound'] = (_) => 41;
      final id = await api.submitFoundItem(
        photos: [_small],
        category: 'Keys',
        flags: [IntakeFlag.valuable],
        location: 'Snell Library',
        timeTaken: const Duration(seconds: 42),
        contentsPhoto: _small,
        finderNote: '',
        finderEmail: '',
      );

      expect(id, 41);
      expect(server.callsTo('intake.submitFound'), [
        {
          'photos': [png],
          'category': 'Keys',
          'flags': [IntakeFlag.valuable],
          'location': 'Snell Library',
          'intakeMillis': 42000,
          'contentsPhoto': png,
          'finderNote': null,
          'finderEmail': null,
        },
      ]);
    });

    test('keeps what the finder said', () async {
      server.answers['intake.submitFound'] = (_) => 42;
      await api.submitFoundItem(
        photos: [],
        category: 'Keys',
        flags: [],
        location: 'Snell Library',
        timeTaken: Duration.zero,
        finderNote: 'Under a table',
        finderEmail: 'finder@example.edu',
      );
      final sent = server.callsTo('intake.submitFound').single;
      expect(sent['contentsPhoto'], isNull);
      expect(sent['finderNote'], 'Under a table');
      expect(sent['finderEmail'], 'finder@example.edu');
    });

    test('shrinks a large photo to 1024 pixels on its longest side', () async {
      server.answers['intake.submitFound'] = (_) => 43;
      await api.submitFoundItem(
        photos: [_noisyPhoto(1600, 800)],
        category: 'Bag/Backpack',
        flags: [],
        location: 'Curry Student Center',
        timeTaken: Duration.zero,
      );
      final sent = server.callsTo('intake.submitFound').single['photos'];
      final photo = img.decodeImage(base64Decode((sent as List).single));
      expect((photo!.width, photo.height), (1024, 512));
    });

    test('drops a large file that is no photo', () async {
      server.answers['intake.submitFound'] = (_) => 44;
      final junk = XFile.fromData(
        Uint8List.fromList(List.filled(700 * 1024, 7)),
        name: 'junk.png',
      );
      await api.submitFoundItem(
        photos: [junk, _small],
        category: 'Keys',
        flags: [],
        location: 'Snell Library',
        timeTaken: Duration.zero,
      );
      expect(server.callsTo('intake.submitFound').single['photos'], [png]);
    });
  });

  test('fitWithin keeps the shape, and a small image as it is', () {
    final tall = img.Image(width: 300, height: 3000);
    final fitted = fitWithin(tall, 1000);
    expect((fitted.width, fitted.height), (100, 1000));
    final small = img.Image(width: 50, height: 40);
    expect(fitWithin(small, 1000), same(small));
  });

  test('a loss report sends the words, the details and the date', () async {
    final result = LossReportResult(reportId: 9, items: []);
    server.answers['search.fileLossReport'] = (_) => result;
    final fields = [
      LossField(field: LossFieldType.colour, value: 'blue', sure: true),
    ];
    final lost = DateTime.utc(2026, 11, 2);

    expect(
      await api.fileLossReport(
        text: 'blue umbrella',
        fields: fields,
        lostAt: lost,
      ),
      same(result),
    );
    expect(server.callsTo('search.fileLossReport'), [
      {
        'text': 'blue umbrella',
        'fields': fields,
        'photo': null,
        'lostAt': lost,
      },
    ]);

    await api.fileLossReport(text: '', fields: [], photo: _small);
    expect(server.callsTo('search.fileLossReport').last['photo'], png);
  });

  test('an owner’s photo that fits goes as it was taken', () async {
    server.answers['claim.addOwnerPhoto'] = (_) => null;
    await api.addOwnerPhoto(5, _small);
    expect(server.callsTo('claim.addOwnerPhoto'), [
      {'claimId': 5, 'photo': png},
    ]);
  });

  test('the desk list is fetched once, and again after a failure', () async {
    final snell = DeskInfo(name: 'Snell Library desk');
    await expectLater(api.deskList(), throwsA(isA<ServerpodClientException>()));
    // A failure is not kept: the next asks again.
    server.answers['desks.list'] = (_) => [snell];
    expect(await api.deskList(), [snell]);
    expect(await api.deskList(), [snell]);
    expect(server.callsTo('desks.list'), hasLength(2));

    expect(await api.desk('Snell Library desk'), snell);
    expect(await api.desk('Curry desk'), isNull);
    expect(await api.desk(null), isNull);
  });

  test('whether someone is staff, and no if it can’t be told', () async {
    expect(await api.isAdmin(), isFalse);
    server.answers['claim.isAdmin'] = (_) => true;
    expect(await api.isAdmin(), isTrue);
  });

  group('each call sends its arguments to its endpoint', () {
    final token = UuidValue.fromString('00000000-0000-4000-8000-000000000009');
    // Only what is sent is checked here: every call is answered with
    // nothing, so those that return something fail after sending.
    final cases = <(String, Future<Object?> Function(), Map<String, dynamic>)>[
      ('search.searchAgain', () => api.searchAgain(3), {'reportId': 3}),
      ('search.myLossReports', api.myLossReports, {}),
      ('search.closeLossReport', () => api.closeLossReport(3), {'reportId': 3}),
      (
        'claim.openClaim',
        () => api.openClaim(3, 14),
        {'reportId': 3, 'itemId': 14},
      ),
      (
        'claim.answerChallenge',
        () => api.answerChallenge(7, ['red']),
        {
          'claimId': 7,
          'answers': ['red'],
        },
      ),
      ('claim.myClaims', api.myClaims, {}),
      ('claim.myChallenge', () => api.myChallenge(7), {'claimId': 7}),
      ('claim.deskInvites', api.deskInvites, {}),
      ('admin.claimQueue', api.claimQueue, {'allDesks': null}),
      ('admin.desks', api.desks, {}),
      (
        'admin.moveItem',
        () => api.moveItem(14, 2),
        {'itemId': 14, 'deskId': 2},
      ),
      ('admin.evidencePacket', () => api.evidencePacket(7), {'claimId': 7}),
      ('admin.openReports', api.openReports, {}),
      ('admin.reportMatches', () => api.reportMatches(3), {'reportId': 3}),
      ('admin.itemReports', () => api.itemReports(14), {'itemId': 14}),
      (
        'admin.release',
        () => api.releaseClaim(7, possessionProof: true, reason: 'unlocked'),
        {'claimId': 7, 'possessionProof': true, 'reason': 'unlocked'},
      ),
      (
        'admin.reject',
        () => api.rejectClaim(7, reason: 'wrong colour'),
        {'claimId': 7, 'reason': 'wrong colour'},
      ),
      ('admin.allowRetry', () => api.allowRetry(7), {'claimId': 7}),
      ('admin.pickup', () => api.pickup('K7P2QX'), {'code': 'K7P2QX'}),
      ('admin.handOver', () => api.handOver('K7P2QX'), {'code': 'K7P2QX'}),
      ('admin.overview', api.adminOverview, {'allDesks': null}),
      (
        'admin.items',
        () => api.adminItems('check'),
        {'filter': 'check', 'allDesks': null},
      ),
      ('admin.item', () => api.adminItem(14), {'itemId': 14}),
      (
        'admin.inviteToDesk',
        () => api.inviteToDesk(3, 14),
        {'reportId': 3, 'itemId': 14},
      ),
      (
        'admin.checkDescription',
        () => api.checkDescription(14, 'black wallet'),
        {'itemId': 14, 'text': 'black wallet'},
      ),
      (
        'admin.returnInPerson',
        () => api.returnInPerson(
          14,
          ownerName: 'Ada Lovelace',
          described: 'black wallet',
          idChecked: true,
        ),
        {
          'itemId': 14,
          'ownerName': 'Ada Lovelace',
          'ownerContact': null,
          'described': 'black wallet',
          'idChecked': true,
        },
      ),
      ('admin.putBackOnShelf', () => api.putBackOnShelf(7), {'claimId': 7}),
      (
        'admin.searchInventory',
        () => api.searchInventory('keys'),
        {'text': 'keys', 'photo': null},
      ),
      ('admin.itemPhotos', () => api.itemPhotos(14), {'itemId': 14}),
      ('admin.claimPhotos', () => api.claimPhotos(7), {'claimId': 7}),
      ('admin.reportPhoto', () => api.reportPhoto(3), {'reportId': 3}),
      ('admin.setBin', () => api.setBin(14, 'B4'), {'itemId': 14, 'bin': 'B4'}),
      (
        'admin.addPrivateDetail',
        () => api.addPrivateDetail(14, 'damage', 'scuffed'),
        {'itemId': 14, 'kind': 'damage', 'detail': 'scuffed'},
      ),
      (
        'admin.decideDetail',
        () => api.decideDetail(14, 'vision', 2, present: false),
        {'itemId': 14, 'source': 'vision', 'index': 2, 'present': false},
      ),
      ('admin.recheckDetails', () => api.recheckDetails(14), {'itemId': 14}),
      (
        'admin.removePrivateDetail',
        () => api.removePrivateDetail(14, 3),
        {'itemId': 14, 'detailId': 3},
      ),
      ('admin.retryPipeline', () => api.retryPipeline(14), {'itemId': 14}),
      (
        'admin.disposeItem',
        () => api.disposeItem(14, note: 'donated'),
        {'itemId': 14, 'note': 'donated'},
      ),
      ('admin.exportItemsCsv', api.exportItemsCsv, {}),
      ('admin.runRetention', api.runRetention, {}),
      (
        'agentAccess.createToken',
        () => api.createAgentToken(AgentKind.search, 'Campus agent', 7),
        {'kind': AgentKind.search, 'label': 'Campus agent', 'days': 7},
      ),
      ('agentAccess.myTokens', api.myAgentTokens, {}),
      (
        'agentAccess.revokeToken',
        () => api.revokeAgentToken(token),
        {
          'id': token,
        },
      ),
    ];

    for (final (endpoint, call, args) in cases) {
      test(endpoint, () async {
        server.answers[endpoint] = (_) => null;
        try {
          await call();
        } on TypeError {
          // Answered with nothing where something was due.
        }
        expect(server.callsTo(endpoint), [args]);
      });
    }
  });
}
