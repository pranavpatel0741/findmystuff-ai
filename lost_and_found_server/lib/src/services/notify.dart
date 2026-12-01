import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart'
    show EmailAccount;

import '../generated/protocol.dart';
import 'email/smtp_email_service.dart';
import 'notices.dart';

/// Sends one email. [sendMail] is replaced in tests.
typedef MailSender =
    Future<void> Function(
      Session session, {
      required String to,
      required String subject,
      required String text,
    });

/// How notices go out: by SMTP when the server has it set up, otherwise
/// only logged. Tests replace it to see what would be sent.
MailSender sendMail = _smtp;

/// Whether notices also go by email: the server setting emailNotices is
/// "true". Off by default; the inbox in the app has every notice. Tests
/// replace it.
bool Function(Session session) emailNotices = (session) =>
    session.passwords['emailNotices'] == 'true';

/// Tells student [userId] that something happened they can act on in the
/// app: a notice in their inbox, and an email when [emailNotices] is on.
/// Best effort: their home page shows the same thing, so a missing mail
/// server or a failed send is only logged. A notice says what happened and
/// where to go, never anything from an item's record and never a pickup
/// code.
Future<void> tellStudent(
  Session session,
  UuidValue userId, {
  required NoticeKind kind,
  required String subject,
  required String text,
  int? itemId,
  int? claimId,
  int? reportId,
  String? dedupeKey,
}) async {
  await notify(
    session,
    userId,
    kind: kind,
    title: subject,
    body: text,
    itemId: itemId,
    claimId: claimId,
    reportId: reportId,
    dedupeKey: dedupeKey,
  );
  if (!emailNotices(session)) return;
  EmailAccount? account;
  try {
    account = await EmailAccount.db.findFirstRow(
      session,
      where: (t) => t.authUserId.equals(userId),
    );
    if (account == null) return;
    await sendMail(session, to: account.email, subject: subject, text: text);
  } catch (e) {
    session.log(
      'Notice "$subject" not sent: ${withoutAddress('$e', account?.email)}',
      level: LogLevel.warning,
    );
  }
}

/// [message] with [email] taken out, for logs, which never hold who was
/// written to: mail errors often repeat the address.
String withoutAddress(String message, String? email) =>
    email == null || email.isEmpty
    ? message
    : message.replaceAll(email, '<recipient>');

Future<void> _smtp(
  Session session, {
  required String to,
  required String subject,
  required String text,
}) async {
  final smtp = SmtpEmailService.fromSession(session);
  if (smtp == null) {
    session.log('No mail server set up: notice "$subject" not emailed');
    return;
  }
  await smtp.sendText(to: to, subject: subject, text: text);
}

/// How a notice names a desk and when it is open.
String deskLine(String? desk, {String? hours}) =>
    '${desk ?? 'the lost-and-found desk'}'
    '${hours == null ? '' : ' (open $hours)'}';

/// The desk [deskId] as anyone may see it, or null.
Future<DeskInfo?> deskOf(Session session, int? deskId) async {
  if (deskId == null) return null;
  final desk = await Desk.db.findById(session, deskId);
  return desk == null
      ? null
      : DeskInfo(name: desk.name, location: desk.location, hours: desk.hours);
}

/// Tells the claimants of [ended] that their claims ended [because], as
/// the app says it.
Future<void> tellEnded(
  Session session,
  List<Claim> ended, {
  required ClaimEnd because,
  required String where,
}) async {
  for (final claim in ended) {
    await tellStudent(
      session,
      claim.claimantId,
      kind: NoticeKind.claimEnded,
      claimId: claim.id,
      subject: 'Your claim has ended',
      text: switch (because) {
        ClaimEnd.disposed =>
          'The desk no longer has the item you claimed: it was held past the '
              'time limit.',
        _ =>
          'Someone else showed the desk the item you claimed is theirs. If '
              'you think it’s yours, ask at $where.',
      },
    );
  }
}
