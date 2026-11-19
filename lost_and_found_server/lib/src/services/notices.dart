import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// The channel a person's open app listens on for new notices.
String noticeChannel(UuidValue userId) => 'inbox-$userId';

/// How old a notice gets before retention deletes it.
const noticesKept = Duration(days: 180);

/// Puts a notice in [userId]'s inbox and sends it to their open app, on
/// whichever server it is connected to. A notice says what happened and
/// where to look in the app: callers never put anything from an item's
/// sealed record in it, nor a pickup code. [dedupeKey] keeps one event from
/// making a second notice for the same person.
///
/// Best effort: a failure is logged, never thrown, so it cannot undo what
/// it tells of. Returns whether a notice was added.
Future<bool> notify(
  Session session,
  UuidValue userId, {
  required NoticeKind kind,
  required String title,
  required String body,
  int? itemId,
  int? claimId,
  int? reportId,
  String? dedupeKey,
}) async {
  try {
    if (dedupeKey != null &&
        await Notice.db.findFirstRow(
              session,
              where: (t) =>
                  t.userId.equals(userId) & t.dedupeKey.equals(dedupeKey),
            ) !=
            null) {
      return false;
    }
    final notice = await Notice.db.insertRow(
      session,
      Notice(
        userId: userId,
        kind: kind,
        title: title,
        body: body,
        itemId: itemId,
        claimId: claimId,
        reportId: reportId,
        dedupeKey: dedupeKey,
        at: DateTime.now().toUtc(),
      ),
    );
    // Through Redis when there is one, so an app connected to another
    // server gets it too.
    await session.messages.postMessage(
      noticeChannel(userId),
      noticeView(notice),
      global: session.serverpod.redisController != null,
    );
    return true;
  } catch (e) {
    session.log('Notice "$title" not added: $e', level: LogLevel.warning);
    return false;
  }
}

/// Tells every staff member at desk [deskId]. Staff at no desk see every
/// desk's work but get no notices.
Future<void> tellDesk(
  Session session,
  int? deskId, {
  required NoticeKind kind,
  required String title,
  required String body,
  int? itemId,
  int? claimId,
  int? reportId,
  String? dedupeKey,
}) async {
  if (deskId == null) return;
  final staff = await DeskStaff.db.find(
    session,
    where: (t) => t.deskId.equals(deskId),
  );
  for (final s in staff) {
    await notify(
      session,
      s.authUserId,
      kind: kind,
      title: title,
      body: body,
      itemId: itemId,
      claimId: claimId,
      reportId: reportId,
      dedupeKey: dedupeKey,
    );
  }
}

NoticeView noticeView(Notice n) => NoticeView(
  id: n.id!,
  kind: n.kind,
  title: n.title,
  body: n.body,
  itemId: n.itemId,
  claimId: n.claimId,
  reportId: n.reportId,
  at: n.at,
  read: n.readAt != null,
);

/// Deletes notices older than [noticesKept]. Returns how many.
Future<int> purgeOldNotices(Session session) async {
  final gone = await Notice.db.deleteWhere(
    session,
    where: (t) => t.at < DateTime.now().toUtc().subtract(noticesKept),
  );
  return gone.length;
}
