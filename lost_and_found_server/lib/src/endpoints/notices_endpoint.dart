import 'dart:async';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart'
    show AuthenticationInfoAuthUserId;

import '../generated/protocol.dart';
import '../services/agent_access.dart';
import '../services/notices.dart';

/// Your own inbox: notices about your reports, claims and, for desk staff,
/// your desk's items. Each person sees only their own.
class NoticesEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// People signed in to the app only; agent tokens are turned away.
  @override
  Set<Scope> get requiredScopes => {AgentAccess.person};

  /// How long one [watch] lasts before the app opens another. Who may
  /// listen is checked when a stream opens, so a stream outlives no sign-in
  /// by more than this.
  static const watchFor = Duration(minutes: 10);

  /// How many notices [mine] returns at most.
  static const shown = 50;

  static UuidValue _me(Session session) => session.authenticated!.authUserId;

  /// Your newest notices, newest first.
  Future<List<NoticeView>> mine(Session session) async => [
    for (final n in await Notice.db.find(
      session,
      where: (t) => t.userId.equals(_me(session)),
      orderBy: (t) => t.at,
      orderDescending: true,
      limit: shown,
    ))
      noticeView(n),
  ];

  Future<int> unreadCount(Session session) => Notice.db.count(
    session,
    where: (t) => t.userId.equals(_me(session)) & t.readAt.equals(null),
  );

  /// Marks your notices [ids] read. Anyone else's ids are ignored.
  Future<void> markRead(Session session, List<int> ids) async {
    if (ids.isEmpty) return;
    await Notice.db.updateWhere(
      session,
      columnValues: (t) => [t.readAt(DateTime.now().toUtc())],
      where: (t) =>
          t.userId.equals(_me(session)) &
          t.id.inSet(ids.toSet()) &
          t.readAt.equals(null),
    );
  }

  Future<void> markAllRead(Session session) async {
    await Notice.db.updateWhere(
      session,
      columnValues: (t) => [t.readAt(DateTime.now().toUtc())],
      where: (t) => t.userId.equals(_me(session)) & t.readAt.equals(null),
    );
  }

  /// Your new notices as they arrive, on whichever server raised them, for
  /// [watchFor]; then it ends and the app watches again.
  Stream<NoticeView> watch(Session session) async* {
    final out = StreamController<NoticeView>();
    final incoming = session.messages
        .createStream<NoticeView>(noticeChannel(_me(session)))
        .listen(out.add, onError: out.addError);
    final end = Timer(watchFor, out.close);
    out.onCancel = () async {
      end.cancel();
      await incoming.cancel();
    };
    yield* out.stream;
  }
}
