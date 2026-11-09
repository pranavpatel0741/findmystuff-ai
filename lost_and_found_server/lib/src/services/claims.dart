import 'dart:convert';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart'
    show EmailAccount;

import '../generated/protocol.dart';
import '../seal/seal.dart';
import 'agents/grade/grade_agent.dart';
import 'challenge.dart';
import 'match_notes.dart';
import 'photo.dart';
import 'photo_check_call.dart';

/// Ownership claims: the claimant's side (open, answer) and the admin's
/// (evidence packet, signed decision). No score, threshold or model output
/// releases an item: a person signs every release (I4).
class Claims {
  Claims(this._session);

  final Session _session;

  ScopedSession get _claimant =>
      ScopedSession(_session, scope: SessionScope.claimant);
  ScopedSession get _admin =>
      ScopedSession(_session, scope: SessionScope.admin);

  // ---- Claimant ----

  /// The longest answer graded; longer ones are turned away unsent.
  static const maxAnswerLength = 500;

  /// Opens a claim on [itemId], which must have been shown to the caller's
  /// report [reportId]. One attempt per person per item, unless an admin
  /// allows another.
  Future<ChallengeView> open(int reportId, int itemId) async {
    final context = await _claimant.claimContext(reportId, itemId);
    if (context == null) {
      throw ClaimRejected(
        reason: 'That item can’t be claimed from this report.',
      );
    }

    final sealed = await sealedSummaryFor(_session, itemId);
    // Details other listed items of the same kind share are asked last: a
    // navy backpack's colour proves nothing when five are listed.
    final lookalikes = await listedLookalikes(
      _session,
      category: context.category,
      excluding: itemId,
    );
    final selection = selectChallenge(
      rankByDistinctiveness(
        challengeFeatures(
          attributes: sealed?.attributes,
          contentsInside: sealed?.contentsInside,
          added: staffAdded(sealed?.staffDetails ?? const []),
        ),
        lookalikes,
      ),
      previous: context.previousSelections,
    );
    final own = await _claimant.insertClaim(
      context,
      featureKeys: selection.keys,
      questions: selection.questions,
      sealedDetails: selection.details,
      detailSources: selection.sources,
      selection: '$lookalikeRanking, ${lookalikes.length} similar items',
      required: selection.required,
      unverifiable: selection.unverifiable,
    );
    return ChallengeView(
      claimId: own.claim.id!,
      questions: selection.questions,
      unverifiable: selection.unverifiable,
    );
  }

  /// The questions of the caller's own claim [claimId] while it still waits
  /// for answers, so leaving the screen does not cost the attempt.
  Future<ChallengeView> challenge(int claimId) async {
    final own = await _claimant.ownClaim(claimId);
    if (own == null) {
      throw ClaimRejected(reason: 'That claim isn’t yours.');
    }
    if (own.claim.status != ClaimStatus.challenged) {
      throw ClaimRejected(reason: 'This claim has already been answered.');
    }
    return ChallengeView(
      claimId: claimId,
      questions: own.challenge.questions,
      unverifiable: own.challenge.unverifiable,
    );
  }

  /// Grades the caller's answers, one at a time, and applies the pass rule.
  /// The caller learns only "submitted" or "could not be verified", never
  /// which answers were right.
  Future<ClaimView> answer(
    int claimId,
    List<String> answers,
    GradeAgent grader,
  ) async {
    final own = await _claimant.ownClaim(claimId);
    if (own == null) {
      throw ClaimRejected(reason: 'That claim isn’t yours.');
    }
    if (own.claim.status != ClaimStatus.challenged) {
      throw ClaimRejected(reason: 'This claim has already been answered.');
    }
    final challenge = own.challenge;
    if (answers.length != challenge.questions.length) {
      throw ClaimRejected(reason: 'Answer every question.');
    }
    if (answers.any((a) => a.length > maxAnswerLength)) {
      throw ClaimRejected(reason: 'Keep each answer shorter.');
    }

    // Graded against what the claim was asked about when it opened, even
    // if staff have added details to the item since.
    final features =
        savedFeatures(challenge) ?? await _rebuiltFeatures(own.claim.itemId);
    final results = <GradeResult>[];
    final skills = <String>[];
    for (final (i, key) in challenge.featureKeys.indexed) {
      final feature = features[key];
      results.add(
        feature == null
            ? GradeResult.unclear
            : await grader.grade(feature: feature, answer: answers[i]),
      );
      skills.add(feature == null ? 'none' : grader.skillFor(feature.kind).id);
    }
    final status = challengePassed(results, challenge.required)
        ? ClaimStatus.inReview
        : ClaimStatus.notVerified;

    await _claimant.recordGrades(
      own,
      answers: answers,
      results: results,
      gradeModel: grader.model,
      gradePrompt: GradeAgent.promptVersion,
      gradeSkills: skills,
      status: status,
    );
    return _view(
      OwnClaim(
        claim: own.claim.copyWith(status: status),
        challenge: own.challenge,
        category: own.category,
        heldAt: own.heldAt,
      ),
    );
  }

  /// Adds the caller's own old photo of the item to their claim [claimId]
  /// and queues it to be checked against the record. Optional, one per
  /// claim, any time before a decision. Only staff see what it showed; the
  /// claimant learns nothing from it.
  Future<void> addOwnerPhoto(int claimId, Uint8List photo) async {
    await _claimant.addOwnerPhoto(
      claimId,
      photo,
      takenAt: photoTakenAt(photo),
    );
    await _session.serverpod.futureCallWithDelay(
      PhotoCheckCall.callName,
      PhotoCheckJob(claimId: claimId, attempt: 0),
      Duration.zero,
    );
  }

  /// The features of item [itemId] as they are now, for a claim opened
  /// before each claim kept its own copy.
  Future<Map<String, ChallengeFeature>> _rebuiltFeatures(int itemId) async {
    final sealed = await sealedSummaryFor(_session, itemId);
    return {
      for (final f in challengeFeatures(
        attributes: sealed?.attributes,
        contentsInside: sealed?.contentsInside,
      ))
        f.key: f,
    };
  }

  Future<List<ClaimView>> mine() async => [
    for (final c in await _claimant.ownClaims()) _view(c),
  ];

  static ClaimView _view(OwnClaim own) => ClaimView(
    claimId: own.claim.id!,
    itemId: own.claim.itemId,
    category: own.category,
    status: own.claim.status,
    heldAt: own.heldAt,
    message: switch (own.claim.status) {
      ClaimStatus.challenged => 'Answer the questions to continue.',
      ClaimStatus.inReview =>
        'Submitted. Staff will check it and get back to you.',
      ClaimStatus.released =>
        'Approved. Collect it from '
            '${own.heldAt ?? 'the lost-and-found office'}.',
      // A failed challenge and an admin's no read the same: nothing here
      // says which answers were right.
      ClaimStatus.notVerified ||
      ClaimStatus.rejected => 'Could not be verified.',
    },
  );

  // ---- Admin ----

  /// Claims on items at the caller's desk, or at every desk when
  /// [allDesks] is set or the caller works at none.
  Future<List<ClaimQueueEntry>> queue({bool allDesks = false}) async {
    final desk = allDesks ? null : (await _admin.myDesk())?.id;
    return [
      for (final r in await _admin.claimQueue())
        if (desk == null || r.item.deskId == desk) _entry(r),
    ];
  }

  static ClaimQueueEntry _entry(ClaimRecord r) => ClaimQueueEntry(
    claimId: r.claim.id!,
    itemId: r.item.id!,
    category: r.item.category,
    status: r.claim.status,
    openedAt: r.claim.openedAt,
  );

  /// Everything about a claim, itemised and computed by rule: each
  /// question with the sealed detail, the claimant's answer and its grade,
  /// and the evidence tier. Nothing generated, no summary sentence.
  Future<EvidencePacket> packet(int claimId) async {
    final record = await _record(claimId);
    final evidence = _evidence(record);
    final notes = await _matchNotes(record);
    final account = await EmailAccount.db.findFirstRow(
      _session,
      where: (t) => t.authUserId.equals(record.claim.claimantId),
    );
    final (tier, tierReason) = evidenceTier(
      passed: evidence.passed,
      asked: record.challenge.questions.length,
      contentsMatched: evidence.contentsMatched,
      reportPredatesListing: record.claim.reportPredatesListing,
    );
    return EvidencePacket(
      claimId: record.claim.id!,
      itemId: record.item.id!,
      category: record.item.category,
      status: record.claim.status,
      openedAt: record.claim.openedAt,
      identity:
          'Signed in as ${account?.email ?? record.claim.claimantId}. '
          'Being signed in proves nothing about ownership.',
      reportFiledAt: record.report.filedAt,
      firstPublicVisibility: record.item.firstPublicVisibility,
      reportPredatesListing: record.claim.reportPredatesListing,
      answers: evidence.answers,
      consistent: evidence.consistent,
      required: record.challenge.required,
      passed: evidence.passed,
      unverifiable: record.challenge.unverifiable,
      contentsMatched: evidence.contentsMatched,
      tier: tier,
      tierReason: tierReason,
      photoCheck: _photoCheck(record),
      matchNotes: notes,
    );
  }

  /// What the claimant's loss report said, set against the item's record.
  Future<List<MatchNote>> _matchNotes(ClaimRecord record) async {
    final item = record.item;
    final sealed = (await _admin.sealedFor({item.id!}))[item.id!];
    return compareFields(
      record.report.fields,
      itemRecord(
        tap: item.category,
        location: item.location,
        foundAt: item.dateLostFound,
        attributes: sealed?.attributes,
        contentsInside: sealed?.contentsInside ?? const [],
        added: staffAdded(sealed?.staffDetails ?? const []),
      ),
      lostAt: record.report.lostAt,
    );
  }

  static PhotoCheckView? _photoCheck(ClaimRecord record) {
    final check = record.photoCheck;
    if (check == null) return null;
    final taken = check.takenAt;
    String day(DateTime d) => d.toIso8601String().substring(0, 10);
    final handedIn = day(record.item.dateLostFound);
    return PhotoCheckView(
      status: check.status,
      addedAt: check.addedAt,
      takenAt: taken,
      takenNote: taken == null
          ? 'The photo carries no date.'
          : 'Taken ${day(taken)} by the photo’s own data, which anyone can '
                'edit; the item was handed in $handedIn.',
      rows: [
        for (final (i, detail) in (check.details ?? const <String>[]).indexed)
          PhotoCheckRow(
            detail: detail,
            result: check.results?.elementAtOrNull(i) ?? PhotoMatch.cantTell,
          ),
      ],
      purged: check.purgedAt != null,
    );
  }

  /// Records a person's signed decision. Releasing without a passed
  /// challenge or proof in person needs a written reason.
  Future<void> decide(
    int claimId, {
    required bool release,
    bool possessionProof = false,
    String? reason,
    Set<ClaimStatus>? onlyFrom,
  }) async {
    final record = await _record(claimId);
    final evidence = _evidence(record);
    final (tier, _) = evidenceTier(
      passed: evidence.passed,
      asked: record.challenge.questions.length,
      contentsMatched: evidence.contentsMatched,
      reportPredatesListing: record.claim.reportPredatesListing,
      possessionProof: possessionProof,
    );
    final why = reason?.trim();
    if (release &&
        !possessionProof &&
        !evidence.passed &&
        (why == null || why.isEmpty)) {
      throw ClaimRejected(
        reason: 'Give a reason for releasing on weak evidence.',
      );
    }
    // What the signer had in front of them, as it was.
    final photo = _photoCheck(record);
    final transcript = jsonEncode({
      'answers': [
        for (final a in evidence.answers)
          {
            'question': a.question,
            'sealed_detail': a.sealedDetail,
            'source': a.source,
            'answer': a.answer,
            'result': a.result.name,
          },
      ],
      if (photo != null)
        'photo_check': {
          'status': photo.status.name,
          'taken_at': photo.takenAt?.toIso8601String(),
          'model': record.photoCheck?.model,
          'prompt': record.photoCheck?.prompt,
          'rows': [
            for (final r in photo.rows)
              {'detail': r.detail, 'result': r.result.name},
          ],
        },
      'match_notes': {
        'rules': matchNotesVersion,
        'notes': [
          for (final n in await _matchNotes(record))
            {
              'field': n.field,
              'said': n.said,
              'sure': n.sure,
              'outcome': n.outcome.name,
              'on_record': n.onRecord,
            },
        ],
      },
    });
    await _admin.decide(
      record,
      release: release,
      tier: tier,
      possessionProof: possessionProof,
      transcript: transcript,
      reason: why == null || why.isEmpty ? null : why,
      onlyFrom: onlyFrom,
    );
  }

  /// Closes a claim its claimant never answered, and nothing else.
  Future<void> closeUnanswered(int claimId, {String? reason}) => decide(
    claimId,
    release: false,
    reason: reason ?? 'closed unanswered',
    onlyFrom: {ClaimStatus.challenged},
  );

  Future<void> allowRetry(int claimId) async =>
      _admin.allowRetry(await _record(claimId));

  Future<ClaimRecord> _record(int claimId) async {
    final record = await _admin.claimRecord(claimId);
    if (record == null) throw ClaimRejected(reason: 'No such claim.');
    return record;
  }

  static ({
    List<GradedAnswer> answers,
    int consistent,
    bool passed,
    bool contentsMatched,
  })
  _evidence(ClaimRecord record) {
    final challenge = record.challenge;
    final features =
        savedFeatures(challenge) ??
        {
          for (final f in challengeFeatures(
            attributes: record.sealed?.attributes,
            contentsInside: record.sealed?.contentsInside,
          ))
            f.key: f,
        };
    final results = challenge.results ?? const <GradeResult>[];
    final answers = [
      for (final (i, key) in challenge.featureKeys.indexed)
        GradedAnswer(
          question: challenge.questions[i],
          sealedDetail:
              features[key]?.detail ?? '(feature no longer on record)',
          source: features[key]?.source ?? DetailSource.vision,
          answer:
              (challenge.answers ?? const []).elementAtOrNull(i) ??
              '(not answered)',
          result: results.elementAtOrNull(i) ?? GradeResult.unclear,
        ),
    ];
    // Tier 3 is naming what the finder photographed inside a closed item;
    // contents seen from outside are in the photos and prove nothing extra.
    final contentsMatched = [
      for (final (i, key) in challenge.featureKeys.indexed)
        if (key == QuestionKind.contents.name &&
            (features[key]?.fromFinder ?? false) &&
            results.elementAtOrNull(i) == GradeResult.consistent)
          true,
    ].isNotEmpty;
    return (
      answers: answers,
      consistent: results.where((r) => r == GradeResult.consistent).length,
      passed: challengePassed(results, challenge.required),
      contentsMatched: contentsMatched,
    );
  }
}
