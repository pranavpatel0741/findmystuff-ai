import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';

import '../main.dart';

/// Where notices come from: the server, or a fake in tests.
abstract class NoticeSource {
  Future<List<NoticeView>> mine();
  Future<int> unreadCount();
  Future<void> markRead(List<int> ids);
  Future<void> markAllRead();

  /// New notices as they happen, until the server ends the stream.
  Stream<NoticeView> watch();
}

class _ServerNotices implements NoticeSource {
  @override
  Future<List<NoticeView>> mine() => client.notices.mine();
  @override
  Future<int> unreadCount() => client.notices.unreadCount();
  @override
  Future<void> markRead(List<int> ids) => client.notices.markRead(ids);
  @override
  Future<void> markAllRead() => client.notices.markAllRead();
  @override
  Stream<NoticeView> watch() => client.notices.watch();
}

/// The signed-in person's inbox, kept up to date while the app is open.
/// It listens for new notices over the server's stream and, when that
/// drops, tries again (1 s, then longer, up to 30 s) and meanwhile asks for
/// the unread count every minute, so nothing waits on a refresh.
///
/// Pages listen to [changes] to reload when something they show changed:
/// a notice, or null for "you may have missed some, reload".
class NoticeCenter extends ChangeNotifier with WidgetsBindingObserver {
  NoticeCenter({
    NoticeSource? source,
    this.pollWhileDown = const Duration(minutes: 1),
    this.pollWhileUp = const Duration(minutes: 5),
    this.maxBackoff = const Duration(seconds: 30),
  }) : _source = source ?? _ServerNotices();

  /// The app's one inbox.
  static final instance = NoticeCenter();

  final NoticeSource _source;
  final Duration pollWhileDown;
  final Duration pollWhileUp;
  final Duration maxBackoff;

  int _unread = 0;
  int get unread => _unread;

  /// Whether the live stream is open.
  bool get live => _sub != null;

  final _changes = StreamController<NoticeView?>.broadcast();
  Stream<NoticeView?> get changes => _changes.stream;

  StreamSubscription<NoticeView>? _sub;
  Timer? _retry;
  Timer? _poll;
  Duration _backoff = const Duration(seconds: 1);
  bool _running = false;

  /// Starts watching, for a signed-in person. Safe to call again.
  Future<void> start() async {
    if (_running) return;
    _running = true;
    WidgetsBinding.instance.addObserver(this);
    await resync();
    _connect();
  }

  /// Stops watching, on sign-out.
  Future<void> stop() async {
    if (!_running) return;
    _running = false;
    WidgetsBinding.instance.removeObserver(this);
    _retry?.cancel();
    _poll?.cancel();
    // Not awaited: nothing waits on the server hearing it.
    unawaited(_sub?.cancel());
    _sub = null;
    _unread = 0;
    notifyListeners();
  }

  /// Asks the server again, and tells pages to reload. With [always] off
  /// (the regular polls) pages reload only if the unread count moved, which
  /// means a notice was missed: reloading every open page every few minutes
  /// for nothing made lists jump under people's fingers.
  Future<void> resync({bool always = true}) async {
    final before = _unread;
    try {
      _setUnread(await _source.unreadCount());
    } catch (_) {
      // Offline: the next poll or reconnect tries again.
    }
    if (_running && (always || _unread != before)) _changes.add(null);
  }

  Future<List<NoticeView>> latest() => _source.mine();

  Future<void> markRead(List<int> ids) async {
    if (ids.isEmpty) return;
    await _source.markRead(ids);
    // Only the count changes: no page needs to reload for it.
    try {
      _setUnread(await _source.unreadCount());
    } catch (_) {}
  }

  Future<void> markAllRead() async {
    await _source.markAllRead();
    _setUnread(0);
  }

  void _connect() {
    if (!_running) return;
    _retry?.cancel();
    try {
      _sub = _source.watch().listen(
        (notice) {
          _backoff = const Duration(seconds: 1);
          _setUnread(_unread + 1);
          _changes.add(notice);
        },
        onError: (_) => _dropped(),
        onDone: _ended,
        cancelOnError: true,
      );
      _schedulePoll(pollWhileUp);
    } catch (_) {
      _dropped();
    }
  }

  // The server ends each stream after a while: open the next one at once.
  void _ended() {
    _sub = null;
    if (!_running) return;
    _backoff = const Duration(seconds: 1);
    _connect();
  }

  void _dropped() {
    _sub = null;
    if (!_running) return;
    notifyListeners();
    _schedulePoll(pollWhileDown);
    _retry = Timer(_backoff, () async {
      // Anything raised while it was down.
      await resync();
      _connect();
    });
    final next = _backoff * 2;
    _backoff = next > maxBackoff ? maxBackoff : next;
  }

  void _schedulePoll(Duration every) {
    _poll?.cancel();
    _poll = Timer.periodic(every, (_) => resync(always: false));
  }

  void _setUnread(int value) {
    if (value == _unread) return;
    _unread = value;
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _running) {
      resync();
      if (_sub == null) _connect();
    }
  }
}
