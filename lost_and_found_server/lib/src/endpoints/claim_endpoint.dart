import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/agents/gemini_client.dart';
import '../services/agents/grade/grade_agent.dart';
import '../services/claims.dart';
import '../services/agent_access.dart';
import '../services/photo.dart';

/// A claimant proving an item is theirs: open a claim on an item from one
/// of your searches, answer its questions, and see where it stands.
class ClaimEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// People signed in to the app only; agent tokens are turned away.
  @override
  Set<Scope> get requiredScopes => {AgentAccess.person};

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
      final model = GeminiModels.from(session.passwords).grade;
      final view = await Claims(
        session,
      ).answer(claimId, answers, GradeAgent(gemini, model: model));
      session.log('Graded claim $claimId: ${gemini.usage}');
      return view;
    } on GeminiException catch (e) {
      // Nothing was recorded: the claim still waits for answers, so the
      // claimant can send them again later.
      session.log('Grading unavailable: $e', level: LogLevel.warning);
      throw ClaimRejected(
        reason: 'Answers can’t be checked right now. Try again in a while.',
      );
    } finally {
      gemini.close();
    }
  }

  /// Adds the caller's own old photo of the item to their claim, for staff
  /// to weigh. Optional, one per claim, before a decision. The original
  /// file keeps the date it was taken; the photo never leaves the server.
  Future<void> addOwnerPhoto(
    Session session,
    int claimId,
    String photo,
  ) async {
    final Uint8List bytes;
    try {
      bytes = decodePhoto(photo);
    } on PhotoProblem catch (e) {
      throw ClaimRejected(reason: e.reason);
    }
    await Claims(session).addOwnerPhoto(claimId, bytes);
  }

  /// The questions of one of the caller's claims still waiting for
  /// answers, to come back to it later.
  Future<ChallengeView> myChallenge(Session session, int claimId) =>
      Claims(session).challenge(claimId);

  Future<List<ClaimView>> myClaims(Session session) => Claims(session).mine();

  /// Desks that think they may have the caller's item: claim it from the
  /// report, or go to the desk.
  Future<List<DeskInviteView>> deskInvites(Session session) =>
      Claims(session).invites();

  /// Whether the caller can review claims, so the app can show the screen.
  Future<bool> isAdmin(Session session) async =>
      session.authenticated?.scopes.contains(Scope.admin) ?? false;
}
