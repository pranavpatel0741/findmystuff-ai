import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart'
    show EmailAccount;

import '../generated/protocol.dart';
import '../seal/seal.dart';
import 'email/smtp_email_service.dart';
import 'match.dart';

/// After [itemId] is published, flags every open loss report whose search
/// would now show it, so its seeker knows to search again. The flag (and
/// the optional email) says nothing about which item or how close: the
/// seeker sees the item the normal way, among their results.
///
/// Returns the ids of the reports flagged.
Future<List<int>> rematchNewItem(
  Session session,
  int itemId, {
  required String model,
}) async {
  final (pool, _) = await matchCandidates(session, model: model);
  final candidate = pool.where((c) => c.itemId == itemId).firstOrNull;
  if (candidate == null) return [];

  final hits = [
    for (final r in await openReportsFor(session, model: model))
      if ((r.textVector != null || r.imageVector != null) &&
          wouldShow(
            MatchQuery(text: r.textVector, image: r.imageVector),
            candidate,
            pool,
          ))
        r,
  ];
  if (hits.isEmpty) return [];

  for (final report in await markAlerted(session, hits)) {
    await _tellSeeker(session, report);
  }
  return [for (final r in hits) r.id!];
}

/// Best-effort email: the in-app flag is the record, this is a courtesy.
Future<void> _tellSeeker(Session session, LossReport report) async {
  final smtp = SmtpEmailService.fromSession(session);
  if (smtp == null) return;
  try {
    final account = await EmailAccount.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(report.userId),
    );
    if (account == null) return;
    await smtp.sendText(
      to: account.email,
      subject: 'Something that might be yours was handed in',
      text:
          'An item that could match your lost-item report was just handed '
          'in. Open the app and choose Search again in My reports to take a '
          'look.',
    );
  } catch (e) {
    session.log('Re-match email not sent: $e', level: LogLevel.warning);
  }
}
