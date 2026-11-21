import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/screens/inbox_page.dart';
import 'package:lost_and_found_flutter/services/notice_center.dart';
import 'package:lost_and_found_flutter/widgets/notice_bell.dart';
import 'package:lost_and_found_flutter/widgets/refresh_on_notice.dart';

class _FakeNotices implements NoticeSource {
  int unread = 0;
  int countAsked = 0;
  int watches = 0;
  bool down = false;
  final notices = <NoticeView>[];
  final read = <int>[];
  StreamController<NoticeView>? live;

  @override
  Future<List<NoticeView>> mine() async => notices;

  @override
  Future<int> unreadCount() async {
    countAsked++;
    return unread;
  }

  @override
  Future<void> markRead(List<int> ids) async {
    read.addAll(ids);
    unread -= ids.length;
  }

  @override
  Future<void> markAllRead() async => unread = 0;

  @override
  Stream<NoticeView> watch() {
    watches++;
    if (down) return Stream.error(Exception('no connection'));
    live = StreamController<NoticeView>();
    return live!.stream;
  }
}

NoticeView _notice(
  int id, {
  NoticeKind kind = NoticeKind.claimApproved,
  int? itemId,
  bool read = false,
}) => NoticeView(
  id: id,
  kind: kind,
  title: 'Notice $id',
  body: 'Something happened.',
  itemId: itemId,
  at: DateTime.utc(2026, 11, 19),
  read: read,
);

/// Counts its reloads; shows notices about item 5 only.
class _ItemFive extends StatefulWidget {
  const _ItemFive(this.center);
  final NoticeCenter center;

  @override
  State<_ItemFive> createState() => _ItemFiveState();
}

class _ItemFiveState extends State<_ItemFive> with RefreshOnNotice {
  int reloads = 0;

  @override
  NoticeCenter get noticeCenter => widget.center;

  @override
  bool wantsNotice(NoticeView notice) => notice.itemId == 5;

  @override
  void reloadForNotice() => setState(() => reloads++);

  @override
  Widget build(BuildContext context) => Text('reloads $reloads');
}

void main() {
  late _FakeNotices source;
  late NoticeCenter center;

  setUp(() {
    source = _FakeNotices();
    center = NoticeCenter(
      source: source,
      pollWhileDown: const Duration(seconds: 10),
      pollWhileUp: const Duration(minutes: 5),
    );
  });

  testWidgets('a new notice shows on the bell at once', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(actions: [NoticeBell(center: center)]),
        ),
      ),
    );
    await center.start();
    expect(find.text('1'), findsNothing);

    source.live!.add(_notice(1));
    await tester.pump();
    expect(center.unread, 1);
    expect(find.text('1'), findsOneWidget);
    await center.stop();
  });

  testWidgets('a dropped stream is tried again, and the count is asked for '
      'meanwhile', (tester) async {
    source.down = true;
    await center.start();
    await tester.pump();
    expect(source.watches, 1);
    final asked = source.countAsked;

    // 1 s, then 2 s, then 4 s between tries.
    await tester.pump(const Duration(seconds: 1));
    expect(source.watches, 2);
    await tester.pump(const Duration(seconds: 2));
    expect(source.watches, 3);
    await tester.pump(const Duration(seconds: 4));
    expect(source.watches, 4);
    // Every try asks for the count first, and so does the poll.
    expect(source.countAsked, greaterThan(asked + 2));

    // Back up: the next try opens the stream and notices flow again.
    source.down = false;
    source.unread = 2;
    await tester.pump(const Duration(seconds: 8));
    expect(center.live, isTrue);
    expect(center.unread, 2);
    await center.stop();
  });

  testWidgets('a stream the server ends is opened again at once', (
    tester,
  ) async {
    await center.start();
    expect(source.watches, 1);
    await source.live!.close();
    await tester.pump();
    expect(source.watches, 2);
    await center.stop();
  });

  testWidgets('a page reloads only for a notice about what it shows', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: _ItemFive(center)));
    await center.start();
    await tester.pump(const Duration(milliseconds: 400));
    // Starting asks the server again: every page reloads once.
    expect(find.text('reloads 1'), findsOneWidget);

    source.live!.add(_notice(1, itemId: 3));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('reloads 1'), findsOneWidget);

    // Two close together make one reload.
    source.live!
      ..add(_notice(2, itemId: 5))
      ..add(_notice(3, itemId: 5));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('reloads 2'), findsOneWidget);
    await center.stop();
  });

  testWidgets('a page under another reloads once it shows again', (
    tester,
  ) async {
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(navigatorKey: nav, home: _ItemFive(center)),
    );
    await center.start();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('reloads 1'), findsOneWidget);

    nav.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const Text('above')),
    );
    await tester.pumpAndSettle();
    source.live!.add(_notice(1, itemId: 5));
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.text('reloads 1', skipOffstage: false),
      findsOneWidget,
      reason: 'not behind the page in use',
    );

    nav.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.text('reloads 2'), findsOneWidget);
    await center.stop();
  });

  testWidgets('the regular poll reloads pages only when the count moved', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: _ItemFive(center)));
    await center.start();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('reloads 1'), findsOneWidget);

    await tester.pump(const Duration(minutes: 5, milliseconds: 400));
    expect(find.text('reloads 1'), findsOneWidget, reason: 'nothing missed');

    source.unread = 1;
    await tester.pump(const Duration(minutes: 5, milliseconds: 400));
    expect(find.text('reloads 2'), findsOneWidget, reason: 'one was missed');
    await center.stop();
  });

  testWidgets('reading a notice reloads no page', (tester) async {
    source.unread = 1;
    await tester.pumpWidget(MaterialApp(home: _ItemFive(center)));
    await center.start();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('reloads 1'), findsOneWidget);

    await center.markRead([1]);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('reloads 1'), findsOneWidget);
    expect(center.unread, 0);
    await center.stop();
  });

  testWidgets('opening a notice marks it read', (tester) async {
    source.notices.addAll([_notice(1), _notice(2, read: true)]);
    source.unread = 1;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => InboxPage(center: center),
        ),
        GoRoute(path: '/dashboard', builder: (_, _) => const Text('home')),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text('Notice 1'), findsOneWidget);
    expect(find.text('Notice 2'), findsOneWidget);

    await tester.tap(find.text('Notice 1'));
    await tester.pumpAndSettle();
    expect(source.read, [1]);
    // A claim notice goes to the student's home, where claims are.
    expect(find.text('home'), findsOneWidget);
  });
}
