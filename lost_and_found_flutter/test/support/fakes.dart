import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/config/app_config.dart';
import 'package:lost_and_found_flutter/main.dart' as app;
import 'package:lost_and_found_flutter/services/api_service.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

/// What the screens ask the server for, answered here instead. Every call
/// is written to [calls] as `name(arguments)`, so a test can check what was
/// sent; a name in [fails] throws what it maps to.
class FakeApi implements ApiService {
  final calls = <String>[];
  final fails = <String, Object>{};

  /// Whether [name] was called, with any arguments.
  bool called(String name) => calls.any((c) => c.startsWith('$name('));

  /// Makes calls to [name] wait until the test completes the result: a slow
  /// server.
  Completer<void> hold(String name) => _held[name] = Completer<void>();
  final _held = <String, Completer<void>>{};

  Future<T> _call<T>(String name, String args, T Function() answer) async {
    calls.add('$name($args)');
    if (_held[name] case final held?) await held.future;
    if (fails[name] case final error?) {
      // A server's error comes back later, never before the page that
      // asked has drawn.
      await SchedulerBinding.instance.endOfFrame;
      throw error;
    }
    return answer();
  }

  // ---- Staff ----

  StaffDesks staffDesks = StaffDesks(
    mine: DeskView(id: 1, name: 'Snell Library desk'),
    desks: [
      DeskView(id: 1, name: 'Snell Library desk'),
      DeskView(id: 2, name: 'Curry Student Center desk'),
    ],
  );
  AdminOverview overview = overviewOf();
  String csv = 'id,category\n1,Umbrella';
  RetentionReport retention = RetentionReport(
    itemsPurged: 3,
    reportsPurged: 2,
    pickupReminders: 0,
  );
  final pickups = <String, PickupView>{};
  List<ClaimQueueEntry> queue = [];
  final packets = <int, EvidencePacket>{};
  ClaimPhotos? sentPhotos;
  final items = <int, AdminItemView>{};
  final photos = <int, ItemPhotos>{};
  List<ReportView> reports = [];
  final matches = <int, ReportMatches>{};
  ReportMatches? afterInvite;
  final reportPhotos = <int, String>{};
  final reportsFor = <int, List<ReportView>>{};
  List<AdminItemView> inventory = [];
  InventorySearch found = InventorySearch(items: [], byAi: []);
  List<MatchNote> described = [];

  @override
  Future<StaffDesks> desks() => _call('desks', '', () => staffDesks);

  PeopleView peopleView = PeopleView(desks: [], accounts: [], more: false);

  @override
  Future<PeopleView> people() => _call('people', '', () => peopleView);

  @override
  Future<AdminOverview> adminOverview() =>
      _call('adminOverview', '', () => overview);

  @override
  Future<String> exportItemsCsv() => _call('exportItemsCsv', '', () => csv);

  @override
  Future<RetentionReport> runRetention() =>
      _call('runRetention', '', () => retention);

  @override
  Future<PickupView?> pickup(String code) =>
      _call('pickup', code, () => pickups[code]);

  @override
  Future<PickupView> handOver(String code) =>
      _call('handOver', code, () => pickups.remove(code)!);

  @override
  Future<List<ClaimQueueEntry>> claimQueue() =>
      _call('claimQueue', '', () => queue);

  @override
  Future<EvidencePacket> evidencePacket(int claimId) =>
      _call('evidencePacket', '$claimId', () => packets[claimId]!);

  @override
  Future<ClaimPhotos> claimPhotos(int claimId) =>
      _call('claimPhotos', '$claimId', () => sentPhotos!);

  @override
  Future<AdminItemView> adminItem(int itemId) =>
      _call('adminItem', '$itemId', () => items[itemId]!);

  @override
  Future<ItemPhotos> itemPhotos(int itemId) =>
      _call('itemPhotos', '$itemId', () => photos[itemId]!);

  @override
  Future<void> releaseClaim(
    int claimId, {
    required bool possessionProof,
    String? reason,
  }) => _call(
    'releaseClaim',
    '$claimId, possessionProof: $possessionProof, reason: $reason',
    () {},
  );

  @override
  Future<void> rejectClaim(int claimId, {String? reason}) =>
      _call('rejectClaim', '$claimId, reason: $reason', () {});

  @override
  Future<void> allowRetry(int claimId) =>
      _call('allowRetry', '$claimId', () {});

  @override
  Future<void> putBackOnShelf(int claimId) =>
      _call('putBackOnShelf', '$claimId', () {});

  @override
  Future<List<ReportView>> openReports() =>
      _call('openReports', '', () => reports);

  @override
  Future<ReportMatches> reportMatches(int reportId) =>
      _call('reportMatches', '$reportId', () => matches[reportId]!);

  @override
  Future<String?> reportPhoto(int reportId) =>
      _call('reportPhoto', '$reportId', () => reportPhotos[reportId]);

  @override
  Future<ReportMatches> inviteToDesk(int reportId, int itemId) => _call(
    'inviteToDesk',
    '$reportId, $itemId',
    () => afterInvite ?? matches[reportId]!,
  );

  @override
  Future<List<ReportView>> itemReports(int itemId) =>
      _call('itemReports', '$itemId', () => reportsFor[itemId] ?? []);

  @override
  Future<List<AdminItemView>> adminItems(String filter) =>
      _call('adminItems', filter, () => inventory);

  @override
  Future<InventorySearch> searchInventory(String text, {XFile? photo}) =>
      _call('searchInventory', text, () => found);

  @override
  Future<List<MatchNote>> checkDescription(int itemId, String text) =>
      _call('checkDescription', '$itemId, $text', () => described);

  @override
  Future<AdminItemView> returnInPerson(
    int itemId, {
    required String ownerName,
    String? ownerContact,
    required String described,
    required bool idChecked,
  }) => _call(
    'returnInPerson',
    '$itemId, ownerName: $ownerName, ownerContact: $ownerContact, '
        'described: $described, idChecked: $idChecked',
    () => items[itemId]!,
  );

  @override
  Future<AdminItemView> decideDetail(
    int itemId,
    String source,
    int index, {
    required bool present,
  }) => _call(
    'decideDetail',
    '$itemId, $source, $index, present: $present',
    () => items[itemId]!,
  );

  @override
  Future<void> recheckDetails(int itemId) =>
      _call('recheckDetails', '$itemId', () {});

  @override
  Future<AdminItemView> addPrivateDetail(
    int itemId,
    String kind,
    String detail,
  ) => _call(
    'addPrivateDetail',
    '$itemId, $kind, $detail',
    () => items[itemId]!,
  );

  @override
  Future<AdminItemView> removePrivateDetail(int itemId, int detailId) => _call(
    'removePrivateDetail',
    '$itemId, $detailId',
    () => items[itemId]!,
  );

  @override
  Future<AdminItemView> moveItem(int itemId, int deskId) =>
      _call('moveItem', '$itemId, $deskId', () => items[itemId]!);

  @override
  Future<AdminItemView> setBin(int itemId, String? bin) =>
      _call('setBin', '$itemId, $bin', () => items[itemId]!);

  @override
  Future<void> retryPipeline(int itemId) =>
      _call('retryPipeline', '$itemId', () {});

  @override
  Future<void> disposeItem(int itemId, {String? note}) =>
      _call('disposeItem', '$itemId, note: $note', () {});

  // ---- Assistants ----

  List<AgentToken> tokens = [];
  String newToken =
      'fms_test_0123456789'; // gitleaks:allow (a made-up token for tests)

  @override
  Future<List<AgentToken>> myAgentTokens() =>
      _call('myAgentTokens', '', () => tokens);

  @override
  Future<AgentTokenCreated> createAgentToken(
    AgentKind kind,
    String label,
    int days,
  ) => _call('createAgentToken', '${kind.name}, $label, $days', () {
    final info = agentToken(label, kind: kind);
    tokens = [...tokens, info];
    return AgentTokenCreated(token: newToken, info: info);
  });

  @override
  Future<void> revokeAgentToken(UuidValue id) =>
      _call('revokeAgentToken', '$id', () {
        tokens = [
          for (final t in tokens)
            if (t.id != id) t,
        ];
      });

  // ---- Students ----

  bool admin = false;
  List<LossReport> lossReports = [];
  List<ClaimView> claims = [];
  List<DeskInfo> deskInfos = [];
  List<DeskInviteView> invites = [];
  LossReportResult again = LossReportResult(reportId: 1, items: []);
  ChallengeView challenge = ChallengeView(
    claimId: 1,
    questions: ['What was inside it?'],
    unverifiable: false,
  );

  @override
  Future<bool> isAdmin() => _call('isAdmin', '', () => admin);

  @override
  Future<List<LossReport>> myLossReports() =>
      _call('myLossReports', '', () => lossReports);

  @override
  Future<List<ClaimView>> myClaims() => _call('myClaims', '', () => claims);

  @override
  Future<List<DeskInfo>> deskList() => _call('deskList', '', () => deskInfos);

  @override
  Future<List<DeskInviteView>> deskInvites() =>
      _call('deskInvites', '', () => invites);

  @override
  Future<void> closeLossReport(int reportId) =>
      _call('closeLossReport', '$reportId', () {});

  @override
  Future<LossReportResult> searchAgain(int reportId) =>
      _call('searchAgain', '$reportId', () => again);

  @override
  Future<ChallengeView> myChallenge(int claimId) =>
      _call('myChallenge', '$claimId', () => challenge);

  @override
  Future<ChallengeView> openClaim(int reportId, int itemId) =>
      _call('openClaim', '$reportId, $itemId', () => challenge);

  // Anything else a test should not reach.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Makes ApiService() answer from a new [FakeApi] for one test.
FakeApi useFakeApi() {
  final api = FakeApi();
  ApiService.fake = api;
  addTearDown(() => ApiService.fake = null);
  return api;
}

/// The app's global client with no server behind it: each call is written
/// to [calls] as `endpoint.method` with its arguments, and answered by
/// [answers]. A call with no answer fails, as with no connection.
class FakeServer extends Client {
  FakeServer() : super('http://localhost:1/') {
    authSessionManager = FlutterAuthSessionManager(storage: _Remembered());
  }

  final calls = <(String, Map<String, dynamic>)>[];
  final answers = <String, Object? Function(Map<String, dynamic> args)>{};

  /// The arguments of every call to [name].
  List<Map<String, dynamic>> callsTo(String name) => [
    for (final (n, args) in calls)
      if (n == name) args,
  ];

  @override
  Future<T> callServerEndpoint<T>(
    String endpoint,
    String method,
    Map<String, dynamic> args, {
    bool authenticated = true,
  }) async {
    final name = '$endpoint.$method';
    calls.add((name, args));
    final answer = answers[name];
    if (answer == null) throw ServerpodClientException('No connection', -1);
    return answer(args) as T;
  }

  /// Signs in as a student, as the server would after a password.
  Future<void> signIn() => auth.updateSignedInUser(signedIn);

  Future<void> signOut() => auth.updateSignedInUser(null);

  bool get isSignedIn => auth.isAuthenticated;
}

final signedIn = AuthSuccess(
  authStrategy: 'session',
  token: 'test-session',
  authUserId: UuidValue.fromString('00000000-0000-4000-8000-000000000001'),
  scopeNames: {},
);

/// Keeps the session in memory, where the app keeps it in secure storage.
class _Remembered implements ClientAuthSuccessStorage {
  AuthSuccess? _data;

  @override
  Future<void> set(AuthSuccess? data) async => _data = data;

  @override
  Future<AuthSuccess?> get() async => _data;
}

FakeServer? _server;

/// The app's client, signed out and with nothing answered yet. One for a
/// whole test file: the app sets its client once.
Future<FakeServer> fakeServer() async {
  final server = _server ??= app.client = FakeServer();
  server.calls.clear();
  server.answers.clear();
  await server.signOut();
  // The demo's sign-in form: email and password, no sign-up.
  _config ??= app.appConfig = AppConfig(apiUrl: null, signUp: false);
  return server;
}

AppConfig? _config;

/// [page] at /page, in an app with the routes it opens, each showing its
/// own path, at [size]. With [stillBackground], as for someone who asked
/// for less motion: the sign-in page's background then rests, and the
/// page settles. Returns the router, to see where the page went.
Future<GoRouter> showPage(
  WidgetTester tester,
  Widget page, {
  Size size = const Size(1200, 2400),
  Map<String, Widget Function(GoRouterState state)> routes = const {},
  bool stillBackground = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/page',
    routes: [
      GoRoute(path: '/page', builder: (_, _) => page),
      for (final path in [
        '/',
        '/dashboard',
        '/profile',
        '/inbox',
        '/search',
        '/report-lost',
        '/report-found',
        '/my-reports',
        '/results',
        '/claim',
        '/desks',
        '/assistants',
        '/people',
        '/reports/:id',
      ])
        GoRoute(
          path: path,
          builder: (_, state) =>
              routes[path]?.call(state) ?? Text('at ${state.uri}'),
        ),
    ],
  );
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: stillBackground),
        child: child!,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

/// Where [router] is now.
String whereIs(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.toString();

/// A button that opens [page] on top, to see it close again.
Widget opener(Widget Function() page) => Builder(
  builder: (context) => Scaffold(
    body: TextButton(
      onPressed: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => page())),
      child: const Text('open'),
    ),
  ),
);

/// Records what the app copies, where a test has no clipboard.
List<String> watchClipboard(WidgetTester tester) {
  final copied = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') {
      copied.add((call.arguments as Map)['text'] as String);
    }
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  return copied;
}

// ---- Records, as the server sends them ----

AdminOverview overviewOf({
  int detailsToCheck = 0,
  int claimsInReview = 0,
  int claimsNotVerified = 0,
  int readyForPickup = 0,
  int pickupOverdue = 0,
  int receivedNotListed = 0,
  int dueForDisposal = 0,
  int claimsChallenged = 0,
  int openReports = 0,
}) => AdminOverview(
  receivedNotListed: receivedNotListed,
  personalDetailsFlagged: 0,
  unverifiable: 0,
  detailsToCheck: detailsToCheck,
  dueForDisposal: dueForDisposal,
  claimsChallenged: claimsChallenged,
  claimsInReview: claimsInReview,
  claimsNotVerified: claimsNotVerified,
  claimsReleased: 12,
  readyForPickup: readyForPickup,
  pickupOverdue: pickupOverdue,
  claimsRejected: 4,
  openReports: openReports,
  reportsWithNewMatches: 0,
);

AdminItemView adminItem(
  int id, {
  String category = 'Wallet/Purse',
  ItemStatus status = ItemStatus.active,
  bool atMyDesk = true,
  bool seesDetails = true,
  String? heldAt = 'Snell Library desk',
  int? deskId = 1,
  String? bin,
  String? colour,
  List<String> features = const [],
  List<String> contentsInside = const [],
  String? finderNote,
  String? finderEmail,
  List<PrivateDetail> privateDetails = const [],
  ItemAnalysis? analysis,
  List<DetailCheck> checks = const [],
  List<int> personalDetailsInFrames = const [],
  bool unverifiable = false,
  bool purged = false,
  String? handedOverInPerson,
}) => AdminItemView(
  id: id,
  category: category,
  colour: colour,
  status: status,
  location: 'Snell Library, second floor',
  deskId: deskId,
  heldAt: heldAt,
  atMyDesk: atMyDesk,
  seesDetails: seesDetails,
  bin: bin,
  flags: [],
  intakeDate: DateTime(2026, 11, 2),
  features: features,
  contentsInside: contentsInside,
  finderNote: finderNote,
  finderEmail: finderEmail,
  privateDetails: privateDetails,
  analysis: analysis,
  checks: checks,
  personalDetailsInFrames: personalDetailsInFrames,
  unverifiable: unverifiable,
  dueForDisposal: false,
  purged: purged,
  handedOverInPerson: handedOverInPerson,
);

ReportView reportView(
  int id, {
  String text = 'Black leather wallet with a red stitch',
  String seeker = 'Ada Lovelace',
  int shown = 2,
  bool alerted = false,
  bool hasPhoto = false,
  List<LossField> fields = const [],
}) => ReportView(
  reportId: id,
  seeker: seeker,
  text: text,
  fields: fields,
  filedAt: DateTime(2026, 11, 3),
  alerted: alerted,
  shown: shown,
  hasPhoto: hasPhoto,
);

MatchNote note(
  String field,
  String said,
  MatchOutcome outcome, {
  String? onRecord,
  bool sure = true,
}) => MatchNote(
  field: field,
  said: said,
  sure: sure,
  outcome: outcome,
  onRecord: onRecord,
);

AgentToken agentToken(String label, {AgentKind kind = AgentKind.staff}) =>
    AgentToken(
      id: UuidValue.fromString(
        '00000000-0000-4000-8000-'
        '${label.hashCode.abs().toRadixString(16).padLeft(12, '0')}',
      ),
      kind: kind,
      label: label,
      created: DateTime(2026, 11, 1),
      lastUsed: DateTime(2026, 11, 20),
      expiresAt: DateTime(2026, 11, 27),
    );

ClaimView claimView(
  int id, {
  ClaimStatus status = ClaimStatus.inReview,
  String category = 'Keys',
  String? heldAt,
  String? pickupCode,
  DateTime? collectBy,
}) => ClaimView(
  claimId: id,
  itemId: id + 100,
  category: category,
  status: status,
  message: 'Staff are checking your answers.',
  heldAt: heldAt,
  pickupCode: pickupCode,
  collectBy: collectBy,
);

LossReport lossReport(
  int id, {
  String text = 'Blue umbrella with a wooden handle',
  List<LossField> fields = const [],
  LossReportState state = LossReportState.open,
  DateTime? alertedAt,
}) => LossReport(
  id: id,
  userId: signedIn.authUserId,
  text: text,
  fields: fields,
  filedAt: DateTime(2026, 11, 5),
  state: state,
  alertedAt: alertedAt,
);

/// A 1x1 PNG.
const png =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';
