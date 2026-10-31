part of 'seal.dart';

/// What opening a claim needs, read from the sealed store. Server-internal.
class ClaimContext {
  ClaimContext({
    required this.item,
    required this.sealed,
    required this.report,
    required this.previousSelections,
    required this.priorClaim,
  });

  final Item item;
  final ItemSealed? sealed;
  final LossReport report;

  /// Feature keys every earlier claim on this item was asked about.
  final List<List<String>> previousSelections;

  /// The caller's most recent claim on this item, if any.
  final Claim? priorClaim;
}

/// A claim with everything recorded about it. Server-internal.
class ClaimRecord {
  ClaimRecord({
    required this.claim,
    required this.challenge,
    required this.item,
    required this.sealed,
    required this.report,
  });

  final Claim claim;
  final Challenge challenge;
  final Item item;
  final ItemSealed? sealed;
  final LossReport report;
}

extension ClaimStore on ScopedSession {
  // ---- Claimant ----

  /// What the caller needs to claim [itemId] from their report [reportId].
  /// Null unless the report is theirs, the item is a listed found item, and
  /// it was actually shown to that report: nobody claims an item by
  /// guessing its id.
  Future<ClaimContext?> claimContext(int reportId, int itemId) async {
    final report = await ownLossReport(reportId);
    if (report == null) return null;
    final shown = await ResultSet.db.find(
      _session,
      where: (t) => t.reportId.equals(reportId),
    );
    if (!shown.any((r) => r.itemIds.contains(itemId))) return null;

    final item = await Item.db.findById(_session, itemId);
    if (item == null ||
        item.type != ItemType.found ||
        item.status != ItemStatus.active) {
      return null;
    }
    final sealed = await ItemSealed.db.findFirstRow(
      _session,
      where: (t) => t.itemId.equals(itemId),
    );
    final claims = await Claim.db.find(
      _session,
      where: (t) => t.itemId.equals(itemId),
      orderBy: (t) => t.openedAt,
    );
    final challenges = claims.isEmpty
        ? <Challenge>[]
        : await Challenge.db.find(
            _session,
            where: (t) => t.claimId.inSet({for (final c in claims) c.id!}),
          );
    final mine = [
      for (final c in claims)
        if (c.claimantId == _me) c,
    ];
    return ClaimContext(
      item: item,
      sealed: sealed,
      report: report,
      previousSelections: [for (final c in challenges) c.featureKeys],
      priorClaim: mine.lastOrNull,
    );
  }

  /// Opens a claim with its challenge, as the caller's.
  Future<ClaimRecord> insertClaim(
    ClaimContext context, {
    required List<String> featureKeys,
    required List<String> questions,
    required int required,
    required bool unverifiable,
  }) {
    final listedAt = context.item.firstPublicVisibility;
    return _session.db.transaction((transaction) async {
      final claim = await Claim.db.insertRow(
        _session,
        Claim(
          itemId: context.item.id!,
          reportId: context.report.id!,
          claimantId: _me,
          openedAt: DateTime.now().toUtc(),
          // Nothing to answer: straight to a person.
          status: unverifiable ? ClaimStatus.inReview : ClaimStatus.challenged,
          reportPredatesListing:
              listedAt != null && context.report.filedAt.isBefore(listedAt),
          retryAllowed: false,
        ),
        transaction: transaction,
      );
      final challenge = await Challenge.db.insertRow(
        _session,
        Challenge(
          claimId: claim.id!,
          featureKeys: featureKeys,
          questions: questions,
          required: required,
          unverifiable: unverifiable,
        ),
        transaction: transaction,
      );
      await _audit(
        _session,
        'claim',
        claim.id!,
        null,
        claim.status.name,
        _me,
        transaction: transaction,
      );
      return ClaimRecord(
        claim: claim,
        challenge: challenge,
        item: context.item,
        sealed: context.sealed,
        report: context.report,
      );
    });
  }

  /// The caller's own claim [claimId], or null if it is not theirs.
  Future<ClaimRecord?> ownClaim(int claimId) async {
    final claim = await Claim.db.findFirstRow(
      _session,
      where: (t) => t.id.equals(claimId) & t.claimantId.equals(_me),
    );
    return claim == null ? null : _record(claim);
  }

  Future<List<ClaimRecord>> ownClaims() async {
    final claims = await Claim.db.find(
      _session,
      where: (t) => t.claimantId.equals(_me),
      orderBy: (t) => t.openedAt,
      orderDescending: true,
    );
    return [for (final c in claims) await _record(c)];
  }

  /// Stores how the caller's answers graded, once.
  Future<void> recordGrades(
    ClaimRecord record, {
    required List<String> answers,
    required List<GradeResult> results,
    required String gradeModel,
    required String gradePrompt,
    required ClaimStatus status,
  }) async {
    if (record.claim.claimantId != _me ||
        record.claim.status != ClaimStatus.challenged) {
      throw StateError('Claim is not awaiting answers');
    }
    await _session.db.transaction((transaction) async {
      await Challenge.db.updateRow(
        _session,
        record.challenge.copyWith(
          answers: answers,
          results: results,
          gradeModel: gradeModel,
          gradePrompt: gradePrompt,
          answeredAt: DateTime.now().toUtc(),
        ),
        transaction: transaction,
      );
      await Claim.db.updateRow(
        _session,
        record.claim.copyWith(status: status),
        transaction: transaction,
      );
      await _audit(
        _session,
        'claim',
        record.claim.id!,
        record.claim.status.name,
        status.name,
        _me,
        transaction: transaction,
      );
    });
  }

  // ---- Admin ----

  Future<List<ClaimRecord>> claimQueue() async {
    _requireAdmin('claims');
    final claims = await Claim.db.find(
      _session,
      orderBy: (t) => t.openedAt,
      orderDescending: true,
    );
    return [for (final c in claims) await _record(c)];
  }

  Future<ClaimRecord?> claimRecord(int claimId) async {
    _requireAdmin('claims');
    final claim = await Claim.db.findById(_session, claimId);
    return claim == null ? null : _record(claim);
  }

  /// A person's signed decision (I4). Releasing marks the item claimed.
  Future<void> decide(
    ClaimRecord record, {
    required bool release,
    required int tier,
    required bool possessionProof,
    required String transcript,
    String? reason,
  }) async {
    _requireAdmin('claims');
    final from = record.claim.status;
    if (from != ClaimStatus.inReview && from != ClaimStatus.notVerified) {
      throw StateError('Claim is not awaiting a decision');
    }
    final to = release ? ClaimStatus.released : ClaimStatus.rejected;
    await _session.db.transaction((transaction) async {
      await ClaimDecision.db.insertRow(
        _session,
        ClaimDecision(
          claimId: record.claim.id!,
          signerId: _me,
          signedAt: DateTime.now().toUtc(),
          released: release,
          tier: tier,
          possessionProof: possessionProof,
          transcript: transcript,
          reason: reason,
        ),
        transaction: transaction,
      );
      await Claim.db.updateRow(
        _session,
        record.claim.copyWith(status: to),
        transaction: transaction,
      );
      await _audit(
        _session,
        'claim',
        record.claim.id!,
        from.name,
        to.name,
        _me,
        reason: reason,
        transaction: transaction,
      );
      if (release) {
        await Item.db.updateRow(
          _session,
          record.item.copyWith(status: ItemStatus.claimed),
          transaction: transaction,
        );
        await _audit(
          _session,
          'item',
          record.item.id!,
          record.item.status.name,
          ItemStatus.claimed.name,
          _me,
          transaction: transaction,
        );
      }
    });
  }

  /// Lets the claimant of [record] try once more, started by an admin in
  /// person.
  Future<void> allowRetry(ClaimRecord record) async {
    _requireAdmin('claims');
    await Claim.db.updateRow(
      _session,
      record.claim.copyWith(retryAllowed: true),
    );
    await _audit(
      _session,
      'claim',
      record.claim.id!,
      record.claim.status.name,
      record.claim.status.name,
      _me,
      reason: 'retry allowed',
    );
  }

  void _requireAdmin(String table) {
    if (scope != SessionScope.admin) throw SealViolation(table);
  }

  Future<ClaimRecord> _record(Claim claim) async {
    final challenge = await Challenge.db.findFirstRow(
      _session,
      where: (t) => t.claimId.equals(claim.id!),
    );
    final item = await Item.db.findById(_session, claim.itemId);
    final sealed = await ItemSealed.db.findFirstRow(
      _session,
      where: (t) => t.itemId.equals(claim.itemId),
    );
    final report = await LossReport.db.findById(_session, claim.reportId);
    return ClaimRecord(
      claim: claim,
      challenge: challenge!,
      item: item!,
      sealed: sealed,
      report: report!,
    );
  }
}

/// Appends to the audit log. Nothing ever updates or deletes a row.
Future<void> _audit(
  Session session,
  String entity,
  int entityId,
  String? from,
  String to,
  UuidValue? actor, {
  String? reason,
  Transaction? transaction,
}) async {
  await AuditLog.db.insertRow(
    session,
    AuditLog(
      entity: entity,
      entityId: entityId,
      fromState: from,
      toState: to,
      actor: actor,
      at: DateTime.now().toUtc(),
      reason: reason,
    ),
    transaction: transaction,
  );
}
