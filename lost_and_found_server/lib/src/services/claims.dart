import 'dart:convert';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart'
    show EmailAccount;

import '../generated/protocol.dart';
import '../seal/seal.dart';
import 'agents/grade/grade_agent.dart';
import 'challenge.dart';
import 'desks.dart';
import 'match_notes.dart';
import 'notices.dart';
import 'notify.dart';
import 'photo.dart';
import 'photo_check_call.dart';
import 'retention.dart';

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

  /// The longest reason staff or an assistant may give for a decision.
  static const maxNoteLength = 500;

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
    final claimId = own.claim.id!;
    await tellDesk(
      _session,
      await deskIdOf(_session, itemId),
      kind: NoticeKind.claimOpened,
      title: 'New claim on item #$itemId',
      body: selection.unverifiable
          ? 'Item #$itemId (${context.category}) has nothing to ask about, '
                'so the claim waits for you to check it in person.'
          : 'A student claimed item #$itemId (${context.category}) and is '
                'answering its questions.',
      claimId: claimId,
      itemId: itemId,
      dedupeKey: 'claim-opened:$claimId',
    );
    return ChallengeView(
      claimId: claimId,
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
  /// which answers were right. Answers sent twice at once take turns, so
  /// the second is refused before any model is called.
  Future<ClaimView> answer(
    int claimId,
    List<String> answers,
    GradeAgent grader,
  ) async {
    late final ClaimView view;
    await whileLocked(_session, 'claim-answer $claimId', () async {
      view = await _answer(claimId, answers, grader);
    });
    return view;
  }

  Future<ClaimView> _answer(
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
    final itemId = own.claim.itemId;
    await tellDesk(
      _session,
      await deskIdOf(_session, itemId),
      kind: NoticeKind.claimAnswered,
      title: status == ClaimStatus.inReview
          ? 'Claim #$claimId is ready for you'
          : 'Claim #$claimId didn’t pass its questions',
      body: status == ClaimStatus.inReview
          ? 'The answers for item #$itemId are in. Check them and decide.'
          : 'Item #$itemId stays listed. You can allow one more try, in '
                'person.',
      claimId: claimId,
      itemId: itemId,
      dedupeKey: 'claim-answered:$claimId',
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
  /// claim, any time before a decision. Only the desk holding the item sees
  /// it and what the check made of it; the claimant learns nothing from it.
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

  /// Desks that asked the caller to come in about an item, with where the
  /// desk is and when it is open.
  Future<List<DeskInviteView>> invites() async {
    final desks = {for (final d in await deskList(_session)) d.name: d};
    return [
      for (final (invite, item) in await _claimant.ownInvites())
        DeskInviteView(
          reportId: invite.reportId,
          item: item,
          desk:
              desks[item.heldAt] ??
              DeskInfo(name: item.heldAt ?? 'the lost-and-found desk'),
          invitedAt: invite.invitedAt,
        ),
    ];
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
    // The code is the claimant's alone, and only while the item waits for
    // them.
    pickupCode:
        own.claim.status == ClaimStatus.released &&
            own.claim.collectedAt == null
        ? own.claim.pickupCode
        : null,
    collectBy: own.claim.collectBy,
    collectedAt: own.claim.collectedAt,
    message: switch (own.claim.status) {
      ClaimStatus.challenged => 'Answer the questions to continue.',
      // Their report, answers and photo went to the desk holding it.
      ClaimStatus.inReview =>
        'Sent to ${own.heldAt ?? 'the lost-and-found desk'}. Staff there '
            'will check it and get back to you.',
      ClaimStatus.released when own.claim.collectedAt != null =>
        'Collected. Glad it’s back with you.',
      // Released before pickup codes: there is no code to show.
      ClaimStatus.released when own.claim.pickupCode == null =>
        'Approved. Collect it from '
            '${own.heldAt ?? 'the lost-and-found office'}.',
      ClaimStatus.released =>
        'Approved. Collect it from '
            '${own.heldAt ?? 'the lost-and-found office'}: show your pickup '
            'code and your student ID.',
      ClaimStatus.rejected => switch (own.claim.endedBecause) {
        ClaimEnd.otherClaimApproved || ClaimEnd.returnedInPerson =>
          'Someone else showed the desk this item is theirs, so your claim '
              'has ended. If you think it’s yours, ask at '
              '${own.heldAt ?? 'the lost-and-found desk'}.',
        ClaimEnd.disposed =>
          'The desk no longer has this item: it was held past the time '
              'limit.',
        ClaimEnd.notCollected =>
          'Not collected in time, so it went back on the shelf at '
              '${own.heldAt ?? 'the lost-and-found desk'}. If it’s yours, '
              'claim it again or ask at the desk.',
        // A failed challenge and an admin's no read the same: nothing here
        // says which answers were right.
        null => 'Could not be verified.',
      },
      ClaimStatus.notVerified => 'Could not be verified.',
    },
  );

  // ---- Admin ----

  /// Claims on items at the caller's desk, or at every desk when
  /// [allDesks] is set or the caller works at none.
  Future<List<ClaimQueueEntry>> queue({bool allDesks = false}) async {
    final desk = allDesks ? null : (await _admin.myDesk())?.id;
    final records = [
      for (final r in await _admin.claimQueue())
        if (desk == null || r.item.deskId == desk) r,
    ];
    if (records.isEmpty) return [];
    // Who claimed an item stays with the desk that sees it.
    final seen = {
      for (final r in records)
        if (await _admin.seesItem(r.item)) r.claim.id!,
    };
    final claimants = {
      for (final a in await EmailAccount.db.find(
        _session,
        where: (t) => t.authUserId.inSet({
          for (final r in records) r.claim.claimantId,
        }),
      ))
        a.authUserId: a.email,
    };
    final desks = await _admin.deskNames({
      for (final r in records) ?r.item.deskId,
    });
    return [
      for (final r in records)
        ClaimQueueEntry(
          claimId: r.claim.id!,
          itemId: r.item.id!,
          category: r.item.category,
          status: r.claim.status,
          openedAt: r.claim.openedAt,
          claimant: seen.contains(r.claim.id)
              ? claimants[r.claim.claimantId]
              : null,
          heldAt: desks[r.item.deskId],
          collectBy: r.claim.collectBy,
          collectedAt: r.claim.collectedAt,
        ),
    ];
  }

  /// The item waiting for the pickup code someone shows at the counter, so
  /// staff can check it is theirs before handing it over. Null when no item
  /// waits for [code].
  Future<PickupView?> pickup(String code) async {
    final record = await _admin.pickupRecord(code);
    return record == null ? null : _pickupView(record);
  }

  /// Hands over the item waiting for [code]. Only the desk holding it can.
  Future<PickupView> handOver(String code) async =>
      _pickupView(await _admin.handOver(code));

  Future<PickupView> _pickupView(ClaimRecord record) async {
    final claimant = await EmailAccount.db.findFirstRow(
      _session,
      where: (t) => t.authUserId.equals(record.claim.claimantId),
    );
    final desks = await _admin.deskNames({?record.item.deskId});
    return PickupView(
      claimId: record.claim.id!,
      itemId: record.item.id!,
      category: record.item.category,
      claimant: claimant?.email,
      heldAt: desks[record.item.deskId],
      collectBy: record.claim.collectBy,
      collectedAt: record.claim.collectedAt,
    );
  }

  /// Everything about a claim, itemised and computed by rule: each
  /// question with the sealed detail, the claimant's answer and its grade,
  /// and the evidence tier. Nothing generated, no summary sentence.
  /// Everything the claimant sent comes with it, for the desk holding the
  /// item: their loss report as they wrote it, their answers, and (through
  /// [photos]) their photos. Other desks are refused.
  Future<EvidencePacket> packet(int claimId) async {
    final record = await _record(claimId);
    await _admin.requireDeskView(record.item);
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
      reportText: record.report.text,
      reportFields: record.report.fields,
      reportLostAt: record.report.lostAt,
      reportHasPhoto: record.report.photoKey != null,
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
      collectBy: record.claim.collectBy,
      collectedAt: record.claim.collectedAt,
    );
  }

  /// The claimant's own photo of the item and the photo on their loss
  /// report, for the desk holding it.
  Future<ClaimPhotos> photos(int claimId) async {
    final (:claimant, :report) = await _admin.claimPhotos(
      await _record(claimId),
    );
    return ClaimPhotos(
      claimant: claimant == null ? null : base64Encode(claimant),
      report: report == null ? null : base64Encode(report),
    );
  }

  /// What the claimant's loss report said, in their own words and the
  /// details they filled in, set against the item's record.
  Future<List<MatchNote>> _matchNotes(ClaimRecord record) async {
    final item = record.item;
    final sealed = (await _admin.sealedFor({item.id!}))[item.id!];
    return reportNotes(
      record.report.text,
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
    if (reason != null && reason.length > maxNoteLength) {
      throw ClaimRejected(reason: 'Keep the reason shorter.');
    }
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
    final collectBy = release
        ? DateTime.now().toUtc().add(collectWithin)
        : null;
    final ended = await _admin.decide(
      record,
      release: release,
      tier: tier,
      possessionProof: possessionProof,
      transcript: transcript,
      reason: why == null || why.isEmpty ? null : why,
      onlyFrom: onlyFrom,
      collectBy: collectBy,
    );

    final desk = await deskOf(_session, record.item.deskId);
    final where = deskLine(desk?.name, hours: desk?.hours);
    if (release) {
      await tellStudent(
        _session,
        record.claim.claimantId,
        kind: NoticeKind.claimApproved,
        claimId: record.claim.id,
        subject: 'Approved: collect your item at ${desk?.name ?? 'the desk'}',
        text:
            'Your claim was approved. Collect it from $where by '
            '${_day(collectBy!)}. Show your pickup code, which is in the app '
            'under your claim, and your student ID.',
      );
    } else if (onlyFrom == null) {
      await tellStudent(
        _session,
        record.claim.claimantId,
        kind: NoticeKind.claimNotApproved,
        claimId: record.claim.id,
        subject: 'Your claim wasn’t approved',
        text:
            'The desk couldn’t confirm the item is yours. If you think it '
            'is, ask at $where.',
      );
    }
    await tellEnded(
      _session,
      ended,
      because: ClaimEnd.otherClaimApproved,
      where: where,
    );
  }

  /// Puts the item of released claim [claimId] back on the shelf once its
  /// date to collect by has passed, and tells the claimant.
  Future<void> putBack(int claimId) async {
    final record = await _record(claimId);
    final lapsed = await _admin.putBackOnShelf(record);
    final desk = await deskOf(_session, record.item.deskId);
    await tellStudent(
      _session,
      lapsed.claimantId,
      kind: NoticeKind.backOnShelf,
      claimId: lapsed.id,
      subject: 'Your item went back on the shelf',
      text:
          'It wasn’t collected by ${_day(lapsed.collectBy!)}, so '
          '${desk?.name ?? 'the desk'} put it back. If it’s yours, claim it '
          'again in the app or ask at ${deskLine(desk?.name, hours: desk?.hours)}.',
    );
  }

  static String _day(DateTime d) => d.toIso8601String().substring(0, 10);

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
