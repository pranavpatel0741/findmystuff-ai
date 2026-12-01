import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../seal/seal.dart';
import 'notices.dart';
import 'notify.dart';

/// How long things are kept. One place, so the policy can be read and
/// changed as a policy.
///
/// Found items are held this long before staff dispose of them. The system
/// only lists them as due; disposing is a physical act a person confirms.
const holdFoundItemsFor = Duration(days: 90);

/// How long an owner has to collect a released item from the desk. Staff
/// see the item as overdue after this and can put it back on the shelf;
/// nothing else happens on its own.
const collectWithin = Duration(days: 7);

/// Owners who haven't collected are reminded this long before their date.
const remindBefore = Duration(days: 2);

/// After a release, or a hand-over at the counter, the photos and sealed
/// detail are no longer needed.
const purgeReleasedAfter = Duration(days: 30);

/// A closed loss report keeps its photo and vectors this long.
const purgeClosedReportsAfter = Duration(days: 30);

/// An open loss report nobody has closed is closed and purged after this.
const purgeOpenReportsAfter = Duration(days: 180);

/// Whether a found item has been held past [holdFoundItemsFor].
bool dueForDisposal(Item item, DateTime now) =>
    item.type == ItemType.found &&
    (item.status == ItemStatus.received || item.status == ItemStatus.active) &&
    now.difference(item.dateLostFound) > holdFoundItemsFor;

/// Deletes what the policy says is no longer needed. Records stay (I6):
/// only photos, vectors and sealed detail go.
Future<RetentionReport> runRetention(Session session, {DateTime? now}) async {
  final at = (now ?? DateTime.now()).toUtc();

  final released = await releasedBefore(
    session,
    at.subtract(purgeReleasedAfter),
  );
  for (final item in released) {
    await purgeItemData(session, item, reason: 'retention after release');
  }
  final handedOver = await returnedInPersonBefore(
    session,
    at.subtract(purgeReleasedAfter),
  );
  for (final item in handedOver) {
    await purgeItemData(
      session,
      item,
      reason: 'retention after a hand-over at the counter',
    );
  }

  final reports = await reportsToPurge(
    session,
    closedBefore: at.subtract(purgeClosedReportsAfter),
    filedBefore: at.subtract(purgeOpenReportsAfter),
  );
  for (final report in reports) {
    await purgeLossReport(session, report);
  }

  final due = await pickupsToRemind(
    session,
    now: at,
    before: at.add(remindBefore),
  );
  for (final (claim, deskId) in due) {
    final desk = await deskOf(session, deskId);
    await tellStudent(
      session,
      claim.claimantId,
      kind: NoticeKind.pickupReminder,
      claimId: claim.id,
      dedupeKey: 'pickup-reminder:${claim.id}',
      subject: 'Reminder: collect your item by ${_day(claim.collectBy!)}',
      text:
          'It is waiting at ${deskLine(desk?.name, hours: desk?.hours)}. '
          'Bring your pickup code, which is in the app under your claim, and '
          'your student ID by ${_day(claim.collectBy!)}, or it goes back on '
          'the shelf.',
    );
    await markPickupReminded(session, claim);
  }

  // The desk holding an item nobody came for hears of it once.
  for (final (claim, deskId) in await overduePickups(session, now: at)) {
    await tellDesk(
      session,
      deskId,
      kind: NoticeKind.pickupOverdue,
      title: 'Claim #${claim.id} wasn’t collected',
      body:
          'Item #${claim.itemId} is past its date to be collected by. Put it '
          'back on the shelf from the claim, or wait if they are on their way.',
      claimId: claim.id,
      itemId: claim.itemId,
      dedupeKey: 'pickup-overdue:${claim.id}',
    );
  }
  await purgeOldNotices(session);

  return RetentionReport(
    itemsPurged: released.length + handedOver.length,
    reportsPurged: reports.length,
    pickupReminders: due.length,
  );
}

String _day(DateTime d) => d.toIso8601String().substring(0, 10);

/// Runs [runRetention] once a day, rescheduling itself.
class RetentionCall extends FutureCall<RetentionReport> {
  static const callName = 'retention';
  static const every = Duration(days: 1);

  @override
  Future<void> invoke(Session session, RetentionReport? _) async {
    try {
      final report = await runRetention(session);
      session.log(
        'Retention: purged ${report.itemsPurged} items and '
        '${report.reportsPurged} loss reports; reminded '
        '${report.pickupReminders} owners to collect',
      );
    } finally {
      await schedule(session.serverpod, after: every);
    }
  }

  /// Schedules the next run, replacing any already queued. Every server
  /// does this as it starts; servers starting at once take turns on a
  /// database lock, held until each has replaced the run, so one run is
  /// queued rather than one per server.
  static Future<void> schedule(Serverpod pod, {required Duration after}) async {
    final session = await pod.createSession(enableLogging: false);
    try {
      await whileLocked(session, callName, () async {
        await pod.cancelFutureCall(callName);
        await pod.futureCallWithDelay(
          callName,
          null,
          after,
          identifier: callName,
        );
      });
    } finally {
      await session.close();
    }
  }
}
