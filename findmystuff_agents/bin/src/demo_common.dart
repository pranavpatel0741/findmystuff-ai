// What bin/e2e.dart and bin/seed_demo.dart share: the demo accounts sheet,
// signing in through the app's own API, the photos, and how the real owner
// would answer a question. Neither prints a password or a token.
import 'dart:convert';
import 'dart:io';

import 'package:lost_and_found_client/lost_and_found_client.dart';

/// The default sheet, from findmystuff_agents/.
const defaultSheet = '../deploy/azure/demo-accounts.local.md';

/// A sheet's accounts: the rows of every table with a Password column, in
/// either shape, the local sheet's "| Email | Password | Role |" or the
/// grader's private copy, "| Account | Password | Role | … |", whose cells
/// are in code marks. A table with no Password column, such as one that
/// only describes the accounts, gives none.
List<({String email, String password, bool staff})> _accounts(File sheet) {
  List<String> cells(String row) => [
    for (final c in row.substring(1, row.length - 1).split('|'))
      c.trim().replaceAll('`', ''),
  ];
  final separator = RegExp(r'^\|[-:| ]+\|$');
  final lines = [for (final l in sheet.readAsLinesSync()) l.trim()];
  final accounts = <({String email, String password, bool staff})>[];
  List<String>? header;
  for (var i = 0; i < lines.length; i++) {
    final row = lines[i];
    if (!row.startsWith('|') || !row.endsWith('|')) {
      header = null;
    } else if (header == null) {
      if (i + 1 < lines.length && separator.hasMatch(lines[i + 1])) {
        header = [for (final c in cells(row)) c.toLowerCase()];
        i++;
      }
    } else {
      final c = cells(row);
      final who = header.indexWhere((h) => h == 'email' || h == 'account');
      final password = header.indexOf('password');
      final role = header.indexOf('role');
      if (who < 0 || password < 0 || c.length != header.length) continue;
      if (!c[who].contains('@') || c[password].isEmpty) continue;
      accounts.add((
        email: c[who].toLowerCase(),
        password: c[password],
        staff: role >= 0 && c[role].toLowerCase().contains('staff'),
      ));
    }
  }
  return accounts;
}

/// The sheet's passwords by email.
Map<String, String> readSheet(File sheet) => {
  for (final a in _accounts(sheet)) a.email: a.password,
};

/// Whether the sheet lists each account as staff (true) or a student.
Map<String, bool> readStaff(File sheet) => {
  for (final a in _accounts(sheet)) a.email: a.staff,
};

/// "--name value" pairs.
/// `--name value` pairs; a `--name` followed by another option or by
/// nothing is a switch, with an empty value.
Map<String, String> readArgs(List<String> argv) {
  final args = <String, String>{};
  for (var i = 0; i < argv.length; i++) {
    final name = argv[i].replaceFirst('--', '');
    final valued = i + 1 < argv.length && !argv[i + 1].startsWith('--');
    args[name] = valued ? argv[++i] : '';
  }
  return args;
}

class Bearer implements ClientAuthKeyProvider {
  Bearer(this._token);
  final String _token;
  @override
  Future<String?> get authHeaderValue async => 'Bearer $_token';
}

/// Signs in as [email] with the sheet's password, through the app's API.
Future<Client> signIn(
  String api,
  Map<String, String> passwords,
  String email,
) async {
  final password = passwords[email];
  if (password == null) throw StateError('$email is not in the sheet');
  final client = Client(api);
  final auth = await client.emailIdp.login(email: email, password: password);
  client.authKeyProvider = Bearer(auth.token);
  return client;
}

/// The web app's settings, as a browser reads them.
Future<Map<String, dynamic>> getJson(String url) async {
  final http = HttpClient();
  try {
    final res = await (await http.getUrl(Uri.parse(url))).close();
    final body = await utf8.decodeStream(res);
    if (res.statusCode != 200) throw HttpException('${res.statusCode} $url');
    return jsonDecode(body) as Map<String, dynamic>;
  } finally {
    http.close();
  }
}

/// The API address the web app at [web] uses.
Future<String> apiOf(String web) async =>
    '${(await getJson('$web/assets/assets/config.json'))['apiUrl']}';

/// The .jpg photos in [dir], by name, base64 as the API takes them.
List<String> readPhotos(String dir) => [
  for (final f
      in Directory(dir)
          .listSync()
          .whereType<File>()
          .where((f) => f.path.toLowerCase().endsWith('.jpg'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path)))
    base64Encode(f.readAsBytesSync()),
];

/// An error, shortened, with nothing secret in it.
String short(Object e) {
  final text = switch (e) {
    ServerpodClientException(:final message, :final statusCode) =>
      '$statusCode $message',
    _ => '$e',
  };
  return text.length > 200 ? '${text.substring(0, 200)}…' : text;
}

/// Polls until [poll] gives a value, or null after [max].
Future<T?> until<T>(
  Future<T?> Function() poll, {
  Duration every = const Duration(seconds: 5),
  Duration max = const Duration(minutes: 5),
}) async {
  final end = DateTime.now().add(max);
  while (DateTime.now().isBefore(end)) {
    final value = await poll();
    if (value != null) return value;
    await Future<void>.delayed(every);
  }
  return null;
}

const _questions = {
  'What was inside it?': 'contents',
  'Describe any stickers, labels or patches on it, and where they are.':
      'marking',
  'Is anything attached to it, such as a keychain, charm or tag? Describe it.':
      'attachment',
  'Describe any damage or wear, and where it is.': 'damage',
  'Is there any writing, engraving or printing on it? What does it say?':
      'writing',
  'Is there a brand name or logo on it? Which one?': 'brand',
  'Describe anything that would set it apart from others like it.': 'other',
};

/// What the real owner would say to [question]: the item's own details of
/// that kind, from the desk's record of it, or all of them.
String ownerAnswer(String question, AdminItemView item) {
  final kind = _questions[question];
  final a = item.analysis;
  final byKind = <String>[
    for (final s in a?.seen ?? const <SeenDetail>[])
      if (s.kind == kind) s.detail,
    for (final p in item.privateDetails)
      if (p.kind == kind) p.detail,
    if (kind == 'brand' && a?.brand != null) a!.brand!,
    if (kind == 'writing') ...?a?.writing,
    if (kind == 'contents') ...item.contentsInside,
  ];
  final all = <String>[
    if (a?.brand != null) 'It is a ${a!.brand} ${item.category.toLowerCase()}',
    if (a != null && a.colours.isNotEmpty) 'colour: ${a.colours.join(', ')}',
    for (final s in a?.seen ?? const <SeenDetail>[]) s.detail,
    ...?a?.writing,
    for (final p in item.privateDetails) p.detail,
  ];
  final text = (byKind.isNotEmpty ? byKind : all).join('. ');
  return text.length > 480 ? text.substring(0, 480) : text;
}
