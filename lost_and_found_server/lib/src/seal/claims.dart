part of 'seal.dart';

/// What opening a claim needs. Holds nothing sealed: the questions are
/// chosen from [sealedSummaryFor], which only server-internal code calls.
class ClaimContext {
  ClaimContext({
    required this.itemId,
    required this.category,
    required this.reportId,
    required this.previousSelections,
  });

  final int itemId;
  final String category;
  final int reportId;

  /// Feature keys every earlier claim on this item was asked about.
  final List<List<String>> previousSelections;
}

/// A claim as its claimant may hold it: their claim, its questions and the
/// item's category. No item row and nothing sealed. Server-internal; the
/// claimant gets a ClaimView or ChallengeView.
class OwnClaim {
  OwnClaim({
    required this.claim,
    required this.challenge,
    required this.category,
    this.heldAt,
  });

  final Claim claim;
  final Challenge challenge;
  final String category;

  /// The desk holding the item, where an approved claimant collects it.
  final String? heldAt;
}

/// A claim with everything recorded about it, for staff. Server-internal.
class ClaimRecord {
  ClaimRecord({
    required this.claim,
    required this.challenge,
    required this.item,
    required this.sealed,
    required this.report,
    this.photoCheck,
  });

  final Claim claim;
  final Challenge challenge;
  final Item item;
  final ItemSealed? sealed;
  final LossReport report;

  /// The claimant's own photo, checked against the record, if they added
  /// one. Never the photo itself.
  final PhotoCheck? photoCheck;
}

/// What the background photo check of a claim compares: the claimant's
/// photo, the item's sharp photos and its sealed record. Server-internal;
/// none of it is ever returned to a client (I5).
class PhotoCheckInput {
  PhotoCheckInput({
    required this.check,
    required this.ownerPhoto,
    required this.itemPhotos,
    required this.sealed,
  });

  final PhotoCheck check;
  final Uint8List ownerPhoto;
  final List<Uint8List> itemPhotos;
  final SealedSummary? sealed;
}

/// Claim states a person still has to act on.
const _openClaimStates = {
  ClaimStatus.challenged,
  ClaimStatus.inReview,
  ClaimStatus.notVerified,
};

/// Characters of a pickup code: no 0 or O, 1 or I, to misread at the
/// counter.
const _pickupAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
const pickupCodeLength = 6;

/// [code] as typed at the counter, in upper case, without spaces or dashes.
String normalizePickupCode(String code) =>
    code.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

const _noPickup = 'No item is waiting for that code.';

const _alreadyTried =
    'You’ve already tried to claim this item. Ask at the desk holding it '
    'if you’d like another try.';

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

    // Through the allow-list, like any claimant read of an item.
    final item = (await select('items', [
      'id',
      'type',
      'category',
      'status',
    ], id: itemId)).firstOrNull;
    if (item == null ||
        ItemType.fromJson(item['type']) != ItemType.found ||
        ItemStatus.fromJson(item['status']) != ItemStatus.active) {
      return null;
    }
    final claims = await Claim.db.find(
      _session,
      where: (t) => t.itemId.equals(itemId),
      orderBy: (t) => t.id,
    );
    final challenges = claims.isEmpty
        ? <Challenge>[]
        : await Challenge.db.find(
            _session,
            where: (t) => t.claimId.inSet({for (final c in claims) c.id!}),
          );
    return ClaimContext(
      itemId: itemId,
      category: item['category'] as String,
      reportId: reportId,
      previousSelections: [for (final c in challenges) c.featureKeys],
    );
  }

  /// Opens a claim with its challenge, as the caller's. Checks again, with
  /// the item locked, that it is still listed and the caller has no
  /// attempt left over: two opens sent at once get one claim.
  Future<OwnClaim> insertClaim(
    ClaimContext context, {
    required List<String> featureKeys,
    required List<String> questions,
    required int required,
    required bool unverifiable,
    List<String>? sealedDetails,
    List<String>? detailSources,
    String? selection,
  }) {
    return _session.db.transaction((transaction) async {
      await _lockItem(_session, context.itemId, transaction);
      final item = await Item.db.findById(
        _session,
        context.itemId,
        transaction: transaction,
      );
      if (item == null ||
          item.type != ItemType.found ||
          item.status != ItemStatus.active) {
        throw ClaimRejected(reason: 'That item can’t be claimed now.');
      }
      // Whoever logged the item, or the finder whose email the desk took,
      // has seen it and could photograph or describe it: their claim would
      // prove nothing.
      if (item.reporterId == _me || await _isFinderOf(item.id!, transaction)) {
        throw ClaimRejected(
          reason: 'You handed this item in, so you can’t claim it.',
        );
      }
      final prior = await Claim.db.findFirstRow(
        _session,
        where: (t) =>
            t.itemId.equals(context.itemId) & t.claimantId.equals(_me),
        orderBy: (t) => t.id,
        orderDescending: true,
        transaction: transaction,
      );
      if (prior != null && !prior.retryAllowed) {
        throw ClaimRejected(reason: _alreadyTried);
      }
      final report = await LossReport.db.findById(
        _session,
        context.reportId,
        transaction: transaction,
      );
      final listedAt = item.firstPublicVisibility;
      final claim = await Claim.db.insertRow(
        _session,
        Claim(
          itemId: context.itemId,
          reportId: context.reportId,
          claimantId: _me,
          openedAt: DateTime.now().toUtc(),
          // Nothing to answer: straight to a person.
          status: unverifiable ? ClaimStatus.inReview : ClaimStatus.challenged,
          reportPredatesListing:
              listedAt != null && report!.filedAt.isBefore(listedAt),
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
          sealedDetails: sealedDetails,
          detailSources: detailSources,
          selection: selection,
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
      return OwnClaim(
        claim: claim,
        challenge: challenge,
        category: item.category,
      );
    });
  }

  /// The caller's own claim [claimId], or null if it is not theirs.
  Future<OwnClaim?> ownClaim(int claimId) async {
    final claim = await Claim.db.findFirstRow(
      _session,
      where: (t) => t.id.equals(claimId) & t.claimantId.equals(_me),
    );
    return claim == null ? null : _own(claim);
  }

  /// The items the caller claimed from their report [reportId] that are
  /// still at a desk, so searching again shows each as their claim rather
  /// than as a new match. Through the allow-list, like any claimant read of
  /// an item.
  Future<List<int>> ownClaimedItemIds(int reportId) async {
    final claims = await Claim.db.find(
      _session,
      where: (t) => t.reportId.equals(reportId) & t.claimantId.equals(_me),
    );
    final ids = <int>[];
    for (final itemId in {for (final c in claims) c.itemId}) {
      final item = (await select('items', [
        'id',
        'status',
      ], id: itemId)).firstOrNull;
      final status = item == null ? null : ItemStatus.fromJson(item['status']);
      if (status == ItemStatus.active || status == ItemStatus.claimed) {
        ids.add(itemId);
      }
    }
    return ids;
  }

  Future<List<OwnClaim>> ownClaims() async {
    final claims = await Claim.db.find(
      _session,
      where: (t) => t.claimantId.equals(_me),
      orderBy: (t) => t.id,
      orderDescending: true,
    );
    return [for (final c in claims) await _own(c)];
  }

  /// Stores how the caller's answers graded. Only the first set of answers
  /// counts: one sent in parallel finds the claim already moved on, and
  /// learns nothing from it.
  Future<void> recordGrades(
    OwnClaim own, {
    required List<String> answers,
    required List<GradeResult> results,
    required String gradeModel,
    required String gradePrompt,
    required List<String> gradeSkills,
    required ClaimStatus status,
  }) async {
    await _session.db.transaction((transaction) async {
      await _lockItem(_session, own.claim.itemId, transaction);
      final moved = await Claim.db.updateWhere(
        _session,
        columnValues: (t) => [t.status(status)],
        where: (t) =>
            t.id.equals(own.claim.id!) &
            t.claimantId.equals(_me) &
            t.status.equals(ClaimStatus.challenged),
        transaction: transaction,
      );
      if (moved.isEmpty) {
        throw ClaimRejected(reason: 'This claim has already been answered.');
      }
      await Challenge.db.updateRow(
        _session,
        own.challenge.copyWith(
          answers: answers,
          results: results,
          gradeModel: gradeModel,
          gradePrompt: gradePrompt,
          gradeSkills: gradeSkills,
          answeredAt: DateTime.now().toUtc(),
        ),
        transaction: transaction,
      );
      await _audit(
        _session,
        'claim',
        own.claim.id!,
        ClaimStatus.challenged.name,
        status.name,
        _me,
        transaction: transaction,
      );
    });
  }

  /// Adds the caller's own old photo of the item to their claim [claimId],
  /// for staff to weigh against the record. One per claim, before a
  /// decision. The photo goes to private storage and never leaves the
  /// server; [takenAt] is what its own data says.
  Future<PhotoCheck> addOwnerPhoto(
    int claimId,
    Uint8List photo, {
    DateTime? takenAt,
  }) async {
    final own = await ownClaim(claimId);
    if (own == null) {
      throw ClaimRejected(reason: 'That claim isn’t yours.');
    }
    if (!_openClaimStates.contains(own.claim.status)) {
      throw ClaimRejected(reason: 'This claim has already been decided.');
    }
    Future<bool> hasPhoto() async =>
        await PhotoCheck.db.findFirstRow(
          _session,
          where: (t) => t.claimId.equals(claimId),
        ) !=
        null;
    const already = 'This claim already has a photo.';
    if (await hasPhoto()) throw ClaimRejected(reason: already);

    final key = (await _storeSharpImages(
      _session,
      [photo],
      folder: 'claims',
    )).single;
    try {
      return await _session.db.transaction((transaction) async {
        final check = await PhotoCheck.db.insertRow(
          _session,
          PhotoCheck(
            claimId: claimId,
            photoKey: key,
            takenAt: takenAt,
            addedAt: DateTime.now().toUtc(),
            status: PhotoCheckStatus.pending,
          ),
          transaction: transaction,
        );
        await _audit(
          _session,
          'claim',
          claimId,
          own.claim.status.name,
          own.claim.status.name,
          _me,
          reason: 'owner photo added',
          transaction: transaction,
        );
        return check;
      });
    } catch (_) {
      await _session.storage.deleteFile(storageId: _sealedStorage, path: key);
      // Two sent at once: the unique claim index kept the first.
      if (await hasPhoto()) throw ClaimRejected(reason: already);
      rethrow;
    }
  }

  Future<OwnClaim> _own(Claim claim) async {
    final challenge = await Challenge.db.findFirstRow(
      _session,
      where: (t) => t.claimId.equals(claim.id!),
    );
    final item = (await select('items', [
      'category',
      'deskId',
    ], id: claim.itemId)).single;
    final deskId = item['deskId'] as int?;
    return OwnClaim(
      claim: claim,
      challenge: challenge!,
      category: item['category'] as String,
      heldAt: deskId == null ? null : (await _deskNames({deskId}))[deskId],
    );
  }

  /// Whether the signed-in user's email is the finder's email the desk took
  /// for item [itemId].
  Future<bool> _isFinderOf(int itemId, Transaction transaction) async {
    final sealed = await ItemSealed.db.findFirstRow(
      _session,
      where: (t) => t.itemId.equals(itemId),
      transaction: transaction,
    );
    final finder = sealed?.finderEmail;
    if (finder == null) return false;
    final account = await EmailAccount.db.findFirstRow(
      _session,
      where: (t) => t.authUserId.equals(_me),
      transaction: transaction,
    );
    return account?.email.toLowerCase() == finder;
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

  /// A person's signed decision (I4). A release needs an answered claim on
  /// an item still listed; it marks the item claimed, gives the claimant a
  /// pickup code to collect it by [collectBy], closes the owner's report and
  /// ends every other claim on the item. A no can also close a claim left
  /// unanswered.
  ///
  /// The item is locked throughout, so two releases of one item, or a
  /// release racing a disposal, cannot both happen.
  /// Returns the other claims on the item a release ended.
  Future<List<Claim>> decide(
    ClaimRecord record, {
    required bool release,
    required int tier,
    required bool possessionProof,
    required String transcript,
    String? reason,
    Set<ClaimStatus>? onlyFrom,
    DateTime? collectBy,
  }) async {
    _requireAdmin('claims');
    final id = record.claim.id!;
    final to = release ? ClaimStatus.released : ClaimStatus.rejected;
    // [onlyFrom] narrows this further, checked under the lock: closing an
    // unanswered claim must not reject one answered a moment ago.
    final from = {
      ClaimStatus.inReview,
      ClaimStatus.notVerified,
      if (!release) ClaimStatus.challenged,
    }.intersection(onlyFrom ?? ClaimStatus.values.toSet());
    return _session.db.transaction((transaction) async {
      await _lockItem(_session, record.claim.itemId, transaction);
      final claim = await Claim.db.findById(
        _session,
        id,
        transaction: transaction,
      );
      if (claim == null || !from.contains(claim.status)) {
        throw ClaimRejected(reason: 'This claim isn’t waiting for a decision.');
      }
      final item = (await Item.db.findById(
        _session,
        claim.itemId,
        transaction: transaction,
      ))!;
      await requireHoldingDesk(item, transaction: transaction);
      if (release && item.status != ItemStatus.active) {
        throw ClaimRejected(
          reason: 'This item is no longer here to release.',
        );
      }
      final now = DateTime.now().toUtc();
      await ClaimDecision.db.insertRow(
        _session,
        ClaimDecision(
          claimId: id,
          signerId: _me,
          signedAt: now,
          released: release,
          tier: tier,
          possessionProof: possessionProof,
          transcript: transcript,
          reason: reason,
        ),
        transaction: transaction,
      );
      final code = release ? await _newPickupCode(transaction) : null;
      await Claim.db.updateById(
        _session,
        id,
        columnValues: (t) => [
          t.status(to),
          if (release) ...[t.pickupCode(code), t.collectBy(collectBy)],
        ],
        transaction: transaction,
      );
      await _audit(
        _session,
        'claim',
        id,
        claim.status.name,
        to.name,
        _me,
        reason: reason,
        transaction: transaction,
      );
      if (!release) return <Claim>[];

      // The owner has their item: stop re-matching their report.
      await LossReport.db.updateWhere(
        _session,
        columnValues: (t) => [
          t.state(LossReportState.closed),
          t.closedAt(now),
        ],
        where: (t) =>
            t.id.equals(claim.reportId) & t.state.equals(LossReportState.open),
        transaction: transaction,
      );
      await Item.db.updateById(
        _session,
        item.id!,
        columnValues: (t) => [t.status(ItemStatus.claimed)],
        transaction: transaction,
      );
      await _audit(
        _session,
        'item',
        item.id!,
        item.status.name,
        ItemStatus.claimed.name,
        _me,
        transaction: transaction,
      );
      // Anyone else's claim on it ends here, on the record.
      final others = await Claim.db.find(
        _session,
        where: (t) =>
            t.itemId.equals(item.id!) &
            t.id.notEquals(id) &
            t.status.inSet(_openClaimStates),
        transaction: transaction,
      );
      for (final other in others) {
        await Claim.db.updateById(
          _session,
          other.id!,
          columnValues: (t) => [
            t.status(ClaimStatus.rejected),
            t.endedBecause(ClaimEnd.otherClaimApproved),
          ],
          transaction: transaction,
        );
        await _audit(
          _session,
          'claim',
          other.id!,
          other.status.name,
          ClaimStatus.rejected.name,
          _me,
          reason: 'item released on claim $id',
          transaction: transaction,
        );
      }
      return others;
    });
  }

  /// Hands [item] to its owner at the counter, with no claim in the app:
  /// they described it before staff showed it, staff checked their photo
  /// ID, and the signed-in staff member signs for it here (I4). Only the
  /// desk holding it, only while it is on the shelf. Every open claim on it
  /// ends; they are returned so their claimants can be told.
  Future<List<Claim>> returnInPerson(
    Item item, {
    required String ownerName,
    String? ownerContact,
    required String described,
  }) async {
    _requireAdmin('in_person_return');
    return _session.db.transaction((transaction) async {
      await _lockItem(_session, item.id!, transaction);
      final current = (await Item.db.findById(
        _session,
        item.id!,
        transaction: transaction,
      ))!;
      await requireHoldingDesk(current, transaction: transaction);
      final desk = current.deskId;
      if (desk == null) throw ClaimRejected(reason: 'Move it to a desk first.');
      if (current.status == ItemStatus.claimed) {
        throw ClaimRejected(
          reason:
              'This item is waiting for someone with a pickup code. Put it '
              'back on the shelf from their claim first if they missed it.',
        );
      }
      if (current.status != ItemStatus.received &&
          current.status != ItemStatus.active) {
        throw ClaimRejected(reason: 'That item has already left the desk.');
      }
      await InPersonReturn.db.insertRow(
        _session,
        InPersonReturn(
          itemId: current.id!,
          deskId: desk,
          handedOverBy: _me,
          ownerName: ownerName,
          ownerContact: ownerContact,
          described: described,
          at: DateTime.now().toUtc(),
        ),
        transaction: transaction,
      );
      await Item.db.updateById(
        _session,
        current.id!,
        columnValues: (t) => [t.status(ItemStatus.closed)],
        transaction: transaction,
      );
      await _audit(
        _session,
        'item',
        current.id!,
        current.status.name,
        ItemStatus.closed.name,
        _me,
        reason: 'handed to its owner in person',
        transaction: transaction,
      );
      final open = await Claim.db.find(
        _session,
        where: (t) =>
            t.itemId.equals(current.id!) & t.status.inSet(_openClaimStates),
        transaction: transaction,
      );
      for (final claim in open) {
        await Claim.db.updateById(
          _session,
          claim.id!,
          columnValues: (t) => [
            t.status(ClaimStatus.rejected),
            t.endedBecause(ClaimEnd.returnedInPerson),
          ],
          transaction: transaction,
        );
        await _audit(
          _session,
          'claim',
          claim.id!,
          claim.status.name,
          ClaimStatus.rejected.name,
          _me,
          reason: 'item handed to its owner in person',
          transaction: transaction,
        );
      }
      return open;
    });
  }

  /// How item [itemId] was handed over at the counter, if it was.
  Future<InPersonReturn?> inPersonReturn(int itemId) async {
    _requireAdmin('in_person_return');
    return InPersonReturn.db.findFirstRow(
      _session,
      where: (t) => t.itemId.equals(itemId),
    );
  }

  /// Puts an item nobody collected back on the shelf: its release passed
  /// the date to collect by. Only the desk holding it. The claim ends as not
  /// collected, its claimant may claim again, and the item is listed again.
  Future<Claim> putBackOnShelf(ClaimRecord record) async {
    _requireAdmin('claims');
    return _session.db.transaction((transaction) async {
      await _lockItem(_session, record.claim.itemId, transaction);
      final claim = (await Claim.db.findById(
        _session,
        record.claim.id!,
        transaction: transaction,
      ))!;
      final item = (await Item.db.findById(
        _session,
        claim.itemId,
        transaction: transaction,
      ))!;
      await requireHoldingDesk(item, transaction: transaction);
      final by = claim.collectBy;
      if (claim.status != ClaimStatus.released ||
          claim.collectedAt != null ||
          by == null ||
          item.status != ItemStatus.claimed) {
        throw ClaimRejected(reason: 'This item isn’t waiting to be collected.');
      }
      if (by.isAfter(DateTime.now().toUtc())) {
        throw ClaimRejected(
          reason:
              'They have until ${by.toIso8601String().substring(0, 10)} to '
              'collect it.',
        );
      }
      final lapsed = await Claim.db.updateById(
        _session,
        claim.id!,
        columnValues: (t) => [
          t.status(ClaimStatus.rejected),
          t.endedBecause(ClaimEnd.notCollected),
          t.retryAllowed(true),
        ],
        transaction: transaction,
      );
      await Item.db.updateById(
        _session,
        item.id!,
        columnValues: (t) => [t.status(ItemStatus.active)],
        transaction: transaction,
      );
      await _audit(
        _session,
        'claim',
        claim.id!,
        ClaimStatus.released.name,
        ClaimStatus.rejected.name,
        _me,
        reason: 'not collected by the date to collect by',
        transaction: transaction,
      );
      await _audit(
        _session,
        'item',
        item.id!,
        ItemStatus.claimed.name,
        ItemStatus.active.name,
        _me,
        reason: 'not collected: back on the shelf',
        transaction: transaction,
      );
      return lapsed!;
    });
  }

  /// The released claim whose item waits at a desk for [code], for staff at
  /// the counter. Null when no item waits for it.
  Future<ClaimRecord?> pickupRecord(String code) async {
    _requireAdmin('claims');
    final claim = await _waitingFor(normalizePickupCode(code));
    return claim == null ? null : _record(claim);
  }

  /// Hands the item waiting for [code] to the person at the counter, who
  /// showed it. Only the desk holding the item can. The item is locked, so
  /// it cannot be handed over twice.
  Future<ClaimRecord> handOver(String code) async {
    _requireAdmin('claims');
    final normalized = normalizePickupCode(code);
    final found = await _waitingFor(normalized);
    if (found == null) throw ClaimRejected(reason: _noPickup);
    await _session.db.transaction((transaction) async {
      await _lockItem(_session, found.itemId, transaction);
      final claim = await Claim.db.findById(
        _session,
        found.id!,
        transaction: transaction,
      );
      if (claim == null ||
          claim.status != ClaimStatus.released ||
          claim.collectedAt != null ||
          claim.pickupCode != normalized) {
        throw ClaimRejected(reason: _noPickup);
      }
      final item = (await Item.db.findById(
        _session,
        claim.itemId,
        transaction: transaction,
      ))!;
      await requireHoldingDesk(item, transaction: transaction);
      if (item.status != ItemStatus.claimed) {
        throw ClaimRejected(reason: 'This item isn’t waiting for pickup.');
      }
      await Claim.db.updateById(
        _session,
        claim.id!,
        columnValues: (t) => [
          t.collectedAt(DateTime.now().toUtc()),
          t.handedOverBy(_me),
        ],
        transaction: transaction,
      );
      await Item.db.updateById(
        _session,
        item.id!,
        columnValues: (t) => [t.status(ItemStatus.closed)],
        transaction: transaction,
      );
      await _audit(
        _session,
        'item',
        item.id!,
        item.status.name,
        ItemStatus.closed.name,
        _me,
        reason: 'handed over with the pickup code of claim ${claim.id}',
        transaction: transaction,
      );
    });
    return (await claimRecord(found.id!))!;
  }

  /// What the claimant of [record] sent with it that staff look at
  /// themselves: their own photo of the item, and the photo they attached to
  /// their loss report. For the staff who see its item ([requireDeskView]),
  /// never an assistant. Null where there is none, or it was deleted under
  /// retention.
  Future<({Uint8List? claimant, Uint8List? report})> claimPhotos(
    ClaimRecord record,
  ) async {
    _requireAdmin('photo_check');
    await requireDeskView(record.item);
    final key = record.photoCheck?.photoKey;
    final data = key == null
        ? null
        : await _session.storage.retrieveFile(
            storageId: _sealedStorage,
            path: key,
          );
    return (
      claimant: data?.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      ),
      report: await lossReportPhoto(_session, record.report),
    );
  }

  /// Lets the claimant of [record] try once more, started by an admin in
  /// person. Only for a claim that could not be verified or was turned
  /// down: a live attempt cannot be given a second one alongside it.
  Future<void> allowRetry(ClaimRecord record) async {
    _requireAdmin('claims');
    await requireHoldingDesk(record.item);
    final updated = await Claim.db.updateWhere(
      _session,
      columnValues: (t) => [t.retryAllowed(true)],
      where: (t) =>
          t.id.equals(record.claim.id!) &
          t.status.inSet({ClaimStatus.notVerified, ClaimStatus.rejected}),
    );
    if (updated.isEmpty) {
      throw ClaimRejected(
        reason: 'Only a claim that was not verified can be tried again.',
      );
    }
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

  /// The released claim not yet collected whose code is [code].
  Future<Claim?> _waitingFor(String code) async {
    if (code.length != pickupCodeLength) return null;
    return Claim.db.findFirstRow(
      _session,
      where: (t) =>
          t.pickupCode.equals(code) &
          t.status.equals(ClaimStatus.released) &
          t.collectedAt.equals(null),
    );
  }

  /// A pickup code no item still waiting at a desk has.
  Future<String> _newPickupCode(Transaction transaction) async {
    final random = Random.secure();
    while (true) {
      final code = String.fromCharCodes([
        for (var i = 0; i < pickupCodeLength; i++)
          _pickupAlphabet.codeUnitAt(random.nextInt(_pickupAlphabet.length)),
      ]);
      final taken = await Claim.db.count(
        _session,
        where: (t) =>
            t.pickupCode.equals(code) &
            t.status.equals(ClaimStatus.released) &
            t.collectedAt.equals(null),
        transaction: transaction,
      );
      if (taken == 0) return code;
    }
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
    final photoCheck = await PhotoCheck.db.findFirstRow(
      _session,
      where: (t) => t.claimId.equals(claim.id!),
    );
    return ClaimRecord(
      claim: claim,
      challenge: challenge!,
      item: item!,
      sealed: sealed,
      report: report!,
      photoCheck: photoCheck,
    );
  }
}

/// What the pending photo check of claim [claimId] compares, with up to
/// [maxItemPhotos] of the item's sharp photos. Null when there is nothing
/// left to check: no pending check, or its photo was purged meanwhile.
Future<PhotoCheckInput?> photoCheckInput(
  Session session,
  int claimId, {
  int maxItemPhotos = 3,
}) async {
  final check = await PhotoCheck.db.findFirstRow(
    session,
    where: (t) =>
        t.claimId.equals(claimId) & t.status.equals(PhotoCheckStatus.pending),
  );
  final key = check?.photoKey;
  if (check == null || key == null) return null;
  final claim = await Claim.db.findById(session, claimId);
  final owner = await session.storage.retrieveFile(
    storageId: _sealedStorage,
    path: key,
  );
  if (claim == null || owner == null) return null;
  return PhotoCheckInput(
    check: check,
    ownerPhoto: owner.buffer.asUint8List(
      owner.offsetInBytes,
      owner.lengthInBytes,
    ),
    itemPhotos: [
      for (final data in (await sealedPhotos(
        session,
        claim.itemId,
      )).take(maxItemPhotos))
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    ],
    sealed: await sealedSummaryFor(session, claim.itemId),
  );
}

/// Records how the claimant's photo compared with each of [details].
Future<void> recordPhotoCheck(
  Session session,
  int claimId, {
  required List<String> details,
  required List<PhotoMatch> results,
  required String model,
  required String prompt,
}) async {
  await PhotoCheck.db.updateWhere(
    session,
    columnValues: (t) => [
      t.status(PhotoCheckStatus.done),
      t.details(details),
      t.results(results),
      t.model(model),
      t.prompt(prompt),
      t.checkedAt(DateTime.now().toUtc()),
    ],
    where: (t) =>
        t.claimId.equals(claimId) & t.status.equals(PhotoCheckStatus.pending),
  );
}

/// The photo check of claim [claimId] could not run: staff decide without
/// it.
Future<void> failPhotoCheck(Session session, int claimId) async {
  await PhotoCheck.db.updateWhere(
    session,
    columnValues: (t) => [
      t.status(PhotoCheckStatus.failed),
      t.checkedAt(DateTime.now().toUtc()),
    ],
    where: (t) =>
        t.claimId.equals(claimId) & t.status.equals(PhotoCheckStatus.pending),
  );
}

/// Deletes the claimants' own photos on [claimIds], keeping what the check
/// found (I6).
Future<void> _purgeOwnerPhotos(Session session, Set<int> claimIds) async {
  if (claimIds.isEmpty) return;
  final checks = await PhotoCheck.db.find(
    session,
    where: (t) => t.claimId.inSet(claimIds) & t.photoKey.notEquals(null),
  );
  for (final check in checks) {
    await session.storage.deleteFile(
      storageId: _sealedStorage,
      path: check.photoKey!,
    );
    await PhotoCheck.db.updateRow(
      session,
      check.copyWith(photoKey: null, purgedAt: DateTime.now().toUtc()),
    );
  }
}

/// Holds item [itemId]'s row until [transaction] ends. Everything that
/// changes who an item belongs to (opening or answering a claim, a
/// release, a disposal) takes this first, so those changes happen one at a
/// time and each sees the last one's result.
/// Released claims whose item still waits at a desk, due to be collected
/// by [before] and not yet reminded, each with the desk holding its item.
/// Server-internal, for the daily reminder.
Future<List<(Claim, int? deskId)>> pickupsToRemind(
  Session session, {
  required DateTime now,
  required DateTime before,
}) async {
  final due = await Claim.db.find(
    session,
    where: (t) =>
        t.status.equals(ClaimStatus.released) &
        t.pickupCode.notEquals(null) &
        t.collectedAt.equals(null) &
        t.pickupRemindedAt.equals(null) &
        (t.collectBy > now) &
        (t.collectBy <= before),
  );
  if (due.isEmpty) return const [];
  final desks = {
    for (final i in await Item.db.find(
      session,
      where: (t) => t.id.inSet(<int>{for (final c in due) c.itemId}),
    ))
      i.id!: i.deskId,
  };
  return [for (final c in due) (c, desks[c.itemId])];
}

/// Released claims whose item still waits at a desk past its date to be
/// collected by, each with the desk holding its item. Server-internal, for
/// the daily notice to that desk.
Future<List<(Claim, int? deskId)>> overduePickups(
  Session session, {
  required DateTime now,
}) async {
  final due = await Claim.db.find(
    session,
    where: (t) =>
        t.status.equals(ClaimStatus.released) &
        t.pickupCode.notEquals(null) &
        t.collectedAt.equals(null) &
        (t.collectBy < now),
  );
  if (due.isEmpty) return const [];
  final desks = {
    for (final i in await Item.db.find(
      session,
      where: (t) =>
          t.id.inSet(<int>{for (final c in due) c.itemId}) &
          t.status.equals(ItemStatus.claimed),
    ))
      i.id!: i.deskId,
  };
  return [
    for (final c in due)
      if (desks.containsKey(c.itemId)) (c, desks[c.itemId]),
  ];
}

/// Records that [claim]'s claimant was reminded, so they are reminded once.
Future<void> markPickupReminded(Session session, Claim claim) =>
    Claim.db.updateById(
      session,
      claim.id!,
      columnValues: (t) => [t.pickupRemindedAt(DateTime.now().toUtc())],
    );

Future<void> _lockItem(
  Session session,
  int itemId,
  Transaction transaction,
) async {
  await session.db.unsafeQuery(
    'SELECT "id" FROM "items" WHERE "id" = @id FOR UPDATE',
    parameters: QueryParameters.named({'id': itemId}),
    transaction: transaction,
  );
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
