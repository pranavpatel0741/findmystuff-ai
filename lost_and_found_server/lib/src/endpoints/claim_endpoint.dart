import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/agents/gemini_client.dart';
import '../services/agents/grade/grade_agent.dart';
import '../services/claims.dart';

/// A claimant proving an item is theirs: open a claim on an item from one
/// of your searches, answer its questions, and see where it stands.
class ClaimEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<ChallengeView> openClaim(Session session, int reportId, int itemId) =>
      Claims(session).open(reportId, itemId);

  Future<ClaimView> answerChallenge(
    Session session,
    int claimId,
    List<String> answers,
  ) async {
    final key =
        session.passwords['geminiApiKey'] ??
        session.passwords['GEMINI_API_KEY'];
    if (key == null || key.isEmpty) {
      throw ClaimRejected(reason: 'Claims can’t be checked right now.');
    }
    final gemini = GeminiClient(apiKey: key);
    try {
      return await Claims(
        session,
      ).answer(claimId, answers, GradeAgent(gemini));
    } finally {
      gemini.close();
    }
  }

  Future<List<ClaimView>> myClaims(Session session) => Claims(session).mine();

  /// Whether the caller can review claims, so the app can show the screen.
  Future<bool> isAdmin(Session session) async =>
      session.authenticated?.scopes.contains(Scope.admin) ?? false;
}
