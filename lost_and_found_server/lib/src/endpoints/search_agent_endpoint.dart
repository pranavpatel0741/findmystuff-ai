import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../seal/seal.dart';
import '../services/agent_access.dart';
import '../services/loss_search.dart';

/// What a student's campus agent may do, over A2A: search handed-in items as
/// that student, search one of their reports again, and list their reports.
///
/// The same search as in the app: it files a loss report as the student,
/// counts towards their reports-per-day limit, is recorded (I6), and
/// returns only public summaries in intake-date order with no scores (I1,
/// I2). Claiming, and answering the questions, happen only in the app.
class SearchAgentEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  @override
  Set<Scope> get requiredScopes => {AgentAccess.search};

  Future<LossReportResult> findItems(
    Session session,
    String text,
    List<LossField> fields,
    DateTime? lostAt,
  ) => LossSearch.withGemini(
    session,
    (search) =>
        search.file(session, text: text, fields: fields, lostAt: lostAt),
  );

  Future<LossReportResult> searchAgain(Session session, int reportId) =>
      LossSearch.withGemini(
        session,
        (search) => search.searchAgain(session, reportId),
      );

  Future<List<AgentReportView>> myReports(Session session) async {
    final claimant = ScopedSession(session, scope: SessionScope.claimant);
    final askedIn = {
      for (final (invite, item) in await claimant.ownInvites())
        invite.reportId: item.heldAt ?? 'A lost-and-found desk',
    };
    return [
      for (final r in await claimant.ownLossReports())
        AgentReportView(
          reportId: r.id!,
          text: r.text,
          filedAt: r.filedAt,
          state: r.state,
          newMatches: r.alertedAt != null,
          askedInBy: askedIn[r.id],
        ),
    ];
  }
}
