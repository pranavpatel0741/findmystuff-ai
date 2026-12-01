part of 'seal.dart';

// Re-matching, re-embedding, retention and the staff console.
// Server-internal functions take a raw Session and never return sealed data
// to a client; the console goes through an admin-scoped ScopedSession.
//
// Updates name the columns they change rather than writing back a whole row
// read earlier, so one job cannot undo another's change in between.

/// A listed item search cannot see: it has no vector from the current
/// embedding model. Server-internal.
typedef StaleItem = ({
  int itemId,
  String category,
  String location,
  String? attributes,
});

/// Listed found items with no search vector from [model], with what is
/// needed to build one. Server-internal.
Future<List<StaleItem>> staleListedItems(
  Session session, {
  required String model,
}) async {
  final listed = await Item.db.find(
    session,
    where: (t) =>
        t.type.equals(ItemType.found) & t.status.equals(ItemStatus.active),
  );
  if (listed.isEmpty) return [];
  final sealed = {
    for (final s in await ItemSealed.db.find(
      session,
      where: (t) => t.itemId.inSet({for (final i in listed) i.id!}),
    ))
      s.itemId: s,
  };
  return [
    for (final i in listed)
      if (sealed[i.id] == null ||
          sealed[i.id]!.embeddingModel != model ||
          (sealed[i.id]!.embedding?.isEmpty ?? true))
        (
          itemId: i.id!,
          category: i.category,
          location: i.location,
          attributes: sealed[i.id]?.attributes,
        ),
  ];
}

/// Replaces item [itemId]'s search vectors with ones from [model].
Future<void> recordSearchVectors(
  Session session,
  int itemId, {
  required List<double> text,
  List<double>? image,
  required String model,
}) async {
  final updated = await ItemSealed.db.updateWhere(
    session,
    columnValues: (t) => [
      t.embedding(text),
      t.imageEmbedding(image),
      t.embeddingModel(model),
    ],
    where: (t) => t.itemId.equals(itemId),
  );
  if (updated.isEmpty) {
    await ItemSealed.db.insertRow(
      session,
      ItemSealed(
        itemId: itemId,
        embedding: text,
        imageEmbedding: image,
        embeddingModel: model,
      ),
    );
  }
}

/// The sealed attributes of up to [limit] other listed found items in
/// [category], newest first, so a claim can ask about what sets item
/// [excluding] apart from them. Server-internal: never returned.
Future<List<String>> listedLookalikes(
  Session session, {
  required String category,
  required int excluding,
  int limit = 50,
}) async {
  final items = await Item.db.find(
    session,
    where: (t) =>
        t.type.equals(ItemType.found) &
        t.status.equals(ItemStatus.active) &
        t.category.equals(category) &
        t.id.notEquals(excluding),
    orderBy: (t) => t.dateLostFound,
    orderDescending: true,
    limit: limit,
  );
  if (items.isEmpty) return [];
  final sealed = await ItemSealed.db.find(
    session,
    where: (t) => t.itemId.inSet(<int>{for (final i in items) i.id!}),
  );
  return [for (final s in sealed) ?s.attributes];
}

/// The sealed text a challenge is built and graded from. Server-internal:
/// call it only after checking the caller may claim the item, and never
/// return it.
Future<SealedSummary?> sealedSummaryFor(Session session, int itemId) async {
  final sealed = await ItemSealed.db.findFirstRow(
    session,
    where: (t) => t.itemId.equals(itemId),
  );
  if (sealed == null) return null;
  final staff = await StaffDetail.db.find(
    session,
    where: (t) => t.itemId.equals(itemId),
    orderBy: (t) => t.id,
  );
  return _summaryOf(sealed, staff);
}

/// Open loss reports whose vectors came from [model].
Future<List<LossReport>> openReportsFor(
  Session session, {
  required String model,
}) => LossReport.db.find(
  session,
  where: (t) =>
      t.state.equals(LossReportState.open) & t.embeddingModel.equals(model),
);

/// Records that newly listed [itemId] flagged [reports], for the desk
/// holding it. A pair already recorded is left alone.
Future<void> recordAlerts(
  Session session,
  int itemId,
  List<LossReport> reports,
) async {
  if (reports.isEmpty) return;
  final known = {
    for (final a in await ReportAlert.db.find(
      session,
      where: (t) =>
          t.itemId.equals(itemId) &
          t.reportId.inSet(<int>{for (final r in reports) r.id!}),
    ))
      a.reportId,
  };
  final now = DateTime.now().toUtc();
  await ReportAlert.db.insert(session, [
    for (final r in reports)
      if (!known.contains(r.id))
        ReportAlert(reportId: r.id!, itemId: itemId, at: now),
  ]);
}

/// Flags [reports] as having new possible matches. Returns the ones newly
/// flagged, so their seekers are told only once. A report closed or purged
/// since it was read is left alone.
Future<List<LossReport>> markAlerted(
  Session session,
  List<LossReport> reports,
) async {
  if (reports.isEmpty) return [];
  return LossReport.db.updateWhere(
    session,
    columnValues: (t) => [t.alertedAt(DateTime.now().toUtc())],
    where: (t) =>
        t.id.inSet(<int>{for (final r in reports) r.id!}) &
        t.state.equals(LossReportState.open) &
        t.alertedAt.equals(null) &
        t.purgedAt.equals(null),
  );
}

/// Deletes an item's photos (sharp, contents and blurred), its sealed
/// detail and the photos claimants added to their claims on it, keeping the
/// item row and every claim record (I6).
Future<void> purgeItemData(
  Session session,
  Item item, {
  required String reason,
}) async {
  final sealed = await ItemSealed.db.findFirstRow(
    session,
    where: (t) => t.itemId.equals(item.id!),
  );
  for (final key in [
    ...?sealed?.sharpImageKeys,
    if (sealed?.contentsImageKey != null) sealed!.contentsImageKey!,
  ]) {
    await session.storage.deleteFile(storageId: _sealedStorage, path: key);
  }
  final view = await ItemPublic.db.findFirstRow(
    session,
    where: (t) => t.itemId.equals(item.id!),
  );
  if (view != null) {
    if (view.blurredImageKey case final key?) {
      await session.storage.deleteFile(storageId: _publicStorage, path: key);
    }
    await ItemPublic.db.deleteRow(session, view);
  }
  if (sealed != null) await ItemSealed.db.deleteRow(session, sealed);
  // The finder's note goes with item_sealed; details staff added are
  // sealed too.
  await StaffDetail.db.deleteWhere(
    session,
    where: (t) => t.itemId.equals(item.id!),
  );
  final claims = await Claim.db.find(
    session,
    where: (t) => t.itemId.equals(item.id!),
  );
  await _purgeOwnerPhotos(session, {for (final c in claims) c.id!});
  final purged = await Item.db.updateById(
    session,
    item.id!,
    columnValues: (t) => [t.purgedAt(DateTime.now().toUtc())],
  );
  await _audit(
    session,
    'item',
    item.id!,
    purged!.status.name,
    purged.status.name,
    null,
    reason: 'photos and sealed detail deleted: $reason',
  );
}

/// Released items, collected or not, whose latest release was signed
/// before [before] and whose data is still held. An item put back on the
/// shelf and released again counts from its new release.
Future<List<Item>> releasedBefore(Session session, DateTime before) async {
  final decisions = await ClaimDecision.db.find(
    session,
    where: (t) => t.released.equals(true) & (t.signedAt < before),
  );
  if (decisions.isEmpty) return [];
  final claims = await Claim.db.find(
    session,
    where: (t) => t.id.inSet(<int>{for (final d in decisions) d.claimId}),
  );
  final itemIds = <int>{for (final c in claims) c.itemId};
  final everyClaim = await Claim.db.find(
    session,
    where: (t) => t.itemId.inSet(itemIds),
  );
  final releasedSince = await ClaimDecision.db.find(
    session,
    where: (t) =>
        t.released.equals(true) &
        (t.signedAt >= before) &
        t.claimId.inSet(<int>{for (final c in everyClaim) c.id!}),
  );
  final itemOf = {for (final c in everyClaim) c.id!: c.itemId};
  final again = <int>{for (final d in releasedSince) ?itemOf[d.claimId]};
  return Item.db.find(
    session,
    where: (t) =>
        t.id.inSet(itemIds.difference(again)) &
        t.status.inSet({ItemStatus.claimed, ItemStatus.closed}) &
        t.purgedAt.equals(null),
  );
}

/// Items handed to their owner at the counter before [before] whose data is
/// still held: like a release, their photos and sealed detail are no longer
/// needed.
Future<List<Item>> returnedInPersonBefore(
  Session session,
  DateTime before,
) async {
  final returns = await InPersonReturn.db.find(
    session,
    where: (t) => t.at < before,
  );
  if (returns.isEmpty) return [];
  return Item.db.find(
    session,
    where: (t) =>
        t.id.inSet(<int>{for (final r in returns) r.itemId}) &
        t.status.equals(ItemStatus.closed) &
        t.purgedAt.equals(null),
  );
}

/// Deletes a loss report's photo and search vectors, and the photos its
/// seeker added to claims made from it, closing it if it is still open.
/// The report itself and its result sets stay (I6).
Future<void> purgeLossReport(Session session, LossReport report) async {
  final key = report.photoKey;
  if (key != null) {
    await session.storage.deleteFile(storageId: _sealedStorage, path: key);
  }
  final claims = await Claim.db.find(
    session,
    where: (t) => t.reportId.equals(report.id!),
  );
  await _purgeOwnerPhotos(session, {for (final c in claims) c.id!});
  final now = DateTime.now().toUtc();
  final purged = await LossReport.db.updateById(
    session,
    report.id!,
    columnValues: (t) => [
      t.photoKey(null),
      t.textVector(null),
      t.imageVector(null),
      t.purgedAt(now),
    ],
  );
  final closed = await LossReport.db.updateWhere(
    session,
    columnValues: (t) => [
      t.state(LossReportState.closed),
      t.closedAt(now),
    ],
    where: (t) =>
        t.id.equals(report.id!) & t.state.equals(LossReportState.open),
  );
  if (purged != null && closed.isNotEmpty) {
    await _audit(
      session,
      'loss_report',
      report.id!,
      LossReportState.open.name,
      LossReportState.closed.name,
      null,
      reason: 'retention',
    );
  }
}

/// Loss reports still holding data: closed before [closedBefore], or filed
/// before [filedBefore].
Future<List<LossReport>> reportsToPurge(
  Session session, {
  required DateTime closedBefore,
  required DateTime filedBefore,
}) => LossReport.db.find(
  session,
  where: (t) =>
      t.purgedAt.equals(null) &
      ((t.closedAt < closedBefore) | (t.filedAt < filedBefore)),
);

extension SeekerReports on ScopedSession {
  /// How many loss reports the caller has filed since [since].
  Future<int> ownLossReportsFiledSince(DateTime since) => LossReport.db.count(
    _session,
    where: (t) => t.userId.equals(_me) & (t.filedAt > since),
  );

  /// Clears the "new possible matches" flag on the caller's own report.
  Future<LossReport> clearOwnAlert(LossReport report) async {
    if (report.userId != _me) throw StateError('Not the seeker');
    return (await LossReport.db.updateById(
      _session,
      report.id!,
      columnValues: (t) => [t.alertedAt(null)],
    ))!;
  }

  /// The seeker found it, or gave up: stop re-matching their report.
  Future<LossReport?> closeOwnLossReport(int reportId) async {
    final report = await ownLossReport(reportId);
    if (report == null) return null;
    final closed = await LossReport.db.updateWhere(
      _session,
      columnValues: (t) => [
        t.state(LossReportState.closed),
        t.closedAt(DateTime.now().toUtc()),
      ],
      where: (t) =>
          t.id.equals(reportId) &
          t.userId.equals(_me) &
          t.state.equals(LossReportState.open),
    );
    if (closed.isEmpty) return report;
    await _audit(
      _session,
      'loss_report',
      reportId,
      LossReportState.open.name,
      LossReportState.closed.name,
      _me,
    );
    return closed.single;
  }
}

/// What staff see of an item's sealed record: text only, never photo
/// paths. Server-internal.
class SealedSummary {
  const SealedSummary({
    required this.attributes,
    this.allAttributes,
    this.checks = const [],
    required this.contentsInside,
    required this.piiFrames,
    required this.unverifiable,
    this.finderNote,
    this.finderEmail,
    this.staffDetails = const [],
    this.photoCount = 0,
    this.visionModel,
    this.visionPrompt,
    this.visionSkill,
    this.embeddingModel,
    this.hasImageVector = false,
  });

  /// What the photo analysis recorded, without the details the intake check
  /// did not let through: what ownership questions are built from.
  final String? attributes;

  /// Everything the photo analysis recorded, checked or not, for staff to
  /// see.
  final String? allAttributes;

  /// The intake check's verdicts and staff decisions.
  final List<DetailCheck> checks;

  final List<String> contentsInside;
  final List<int> piiFrames;
  final bool unverifiable;
  final String? finderNote;
  final String? finderEmail;

  /// Details staff wrote down from the item itself, oldest first.
  final List<StaffDetail> staffDetails;

  /// How many sharp photos are stored, never where.
  final int photoCount;

  /// What read the photos, and what the item is searched by.
  final String? visionModel;
  final String? visionPrompt;
  final String? visionSkill;
  final String? embeddingModel;
  final bool hasImageVector;
}

SealedSummary _summaryOf(
  ItemSealed r, [
  List<StaffDetail> staff = const [],
]) => SealedSummary(
  attributes: usableAttributes(r.attributes, r.detailChecks),
  allAttributes: r.attributes,
  checks: r.detailChecks ?? const [],
  contentsInside: r.contentsInside ?? const [],
  piiFrames: r.piiFrames ?? const [],
  unverifiable: r.unverifiable ?? false,
  finderNote: r.finderNote,
  finderEmail: r.finderEmail,
  staffDetails: staff,
  photoCount: r.sharpImageKeys?.length ?? 0,
  visionModel: r.visionModel,
  visionPrompt: r.visionPrompt,
  visionSkill: r.visionSkill,
  embeddingModel: r.embeddingModel,
  hasImageVector: r.imageEmbedding?.isNotEmpty ?? false,
);

extension Console on ScopedSession {
  /// Found items, newest first; only those [atDesk] holds when given.
  Future<List<Item>> foundItems({int? atDesk}) async {
    _requireStaff('items');
    return Item.db.find(
      _session,
      where: (t) => atDesk == null
          ? t.type.equals(ItemType.found)
          : t.type.equals(ItemType.found) & t.deskId.equals(atDesk),
      orderBy: (t) => t.dateLostFound,
      orderDescending: true,
    );
  }

  /// Desks staff can move items to, by name.
  Future<List<Desk>> activeDesks() async {
    _requireStaff('desk');
    return Desk.db.find(
      _session,
      where: (t) => t.active.equals(true),
      orderBy: (t) => t.name,
    );
  }

  /// Desk names by id, active or not, for showing where items are.
  Future<Map<int, String>> deskNames(Set<int> ids) async {
    _requireStaff('desk');
    return _deskNames(ids);
  }

  /// Tells the owner of [report] that the desk holding [item] may have it:
  /// only that desk, only for a listed item the report was shown or that
  /// flagged it when listed. Asking twice keeps the first.
  Future<DeskInvite> inviteToDesk(LossReport report, Item item) async {
    _requireStaff('desk_invite');
    await requireHoldingDesk(item);
    final desk = item.deskId;
    if (desk == null) {
      throw ClaimRejected(reason: 'Move it to a desk first.');
    }
    if (item.status != ItemStatus.active) {
      throw ClaimRejected(reason: 'Only a listed item can be offered.');
    }
    final shown = await ResultSet.db.find(
      _session,
      where: (t) => t.reportId.equals(report.id!),
    );
    final flagged = await ReportAlert.db.count(
      _session,
      where: (t) => t.reportId.equals(report.id!) & t.itemId.equals(item.id!),
    );
    if (flagged == 0 && !shown.any((r) => r.itemIds.contains(item.id))) {
      throw ClaimRejected(reason: 'That report was never shown this item.');
    }
    final asked = await DeskInvite.db.findFirstRow(
      _session,
      where: (t) => t.reportId.equals(report.id!) & t.itemId.equals(item.id!),
    );
    if (asked != null) return asked;
    final invite = await DeskInvite.db.insertRow(
      _session,
      DeskInvite(
        reportId: report.id!,
        itemId: item.id!,
        deskId: desk,
        invitedBy: _me,
        invitedAt: DateTime.now().toUtc(),
      ),
    );
    await _audit(
      _session,
      'item',
      item.id!,
      item.status.name,
      item.status.name,
      _me,
      reason: 'asked the owner of report ${report.id} to come in',
    );
    return invite;
  }

  /// The newly listed items that flagged each of [reportIds].
  Future<Map<int, Set<int>>> alertsFor(Set<int> reportIds) async {
    _requireStaff('report_alert');
    if (reportIds.isEmpty) return {};
    final alerts = <int, Set<int>>{};
    for (final a in await ReportAlert.db.find(
      _session,
      where: (t) => t.reportId.inSet(reportIds),
    )) {
      (alerts[a.reportId] ??= {}).add(a.itemId);
    }
    return alerts;
  }

  /// The loss reports item [itemId] flagged when it was listed, and when.
  Future<Map<int, DateTime>> alertsOf(int itemId) async {
    _requireStaff('report_alert');
    return {
      for (final a in await ReportAlert.db.find(
        _session,
        where: (t) => t.itemId.equals(itemId),
      ))
        a.reportId: a.at,
    };
  }

  /// When this desk asked the owner of [reportId] about each item.
  Future<Map<int, DateTime>> invitesFor(int reportId) async {
    _requireStaff('desk_invite');
    return {
      for (final i in await DeskInvite.db.find(
        _session,
        where: (t) => t.reportId.equals(reportId),
      ))
        i.itemId: i.invitedAt,
    };
  }

  /// Sends [item] from the desk holding it to desk [deskId], which then
  /// holds it and alone can release it.
  Future<Item> moveItemToDesk(Item item, int deskId) async {
    _requireStaff('items');
    return _session.db.transaction((transaction) async {
      await _lockItem(_session, item.id!, transaction);
      final current = (await Item.db.findById(
        _session,
        item.id!,
        transaction: transaction,
      ))!;
      await requireHoldingDesk(current, transaction: transaction);
      final to = await Desk.db.findById(
        _session,
        deskId,
        transaction: transaction,
      );
      if (to == null || !to.active) {
        throw ClaimRejected(reason: 'No such desk.');
      }
      if (current.deskId == to.id) {
        throw ClaimRejected(reason: 'It is already at ${to.name}.');
      }
      final from = current.deskId == null
          ? null
          : await Desk.db.findById(
              _session,
              current.deskId!,
              transaction: transaction,
            );
      final moved = await Item.db.updateById(
        _session,
        current.id!,
        columnValues: (t) => [t.deskId(to.id)],
        transaction: transaction,
      );
      await _audit(
        _session,
        'item',
        current.id!,
        current.status.name,
        current.status.name,
        _me,
        reason: 'moved from ${from?.name ?? 'no desk'} to ${to.name}',
        transaction: transaction,
      );
      return moved!;
    });
  }

  /// The sealed fields the console shows, by item id.
  Future<Map<int, SealedSummary>> sealedFor(Set<int> itemIds) async {
    _requireStaff('item_sealed');
    if (itemIds.isEmpty) return {};
    final rows = await ItemSealed.db.find(
      _session,
      where: (t) => t.itemId.inSet(itemIds),
    );
    final staff = <int, List<StaffDetail>>{};
    for (final d in await StaffDetail.db.find(
      _session,
      where: (t) => t.itemId.inSet(itemIds),
      orderBy: (t) => t.id,
    )) {
      (staff[d.itemId] ??= []).add(d);
    }
    return {
      for (final r in rows) r.itemId: _summaryOf(r, staff[r.itemId] ?? []),
    };
  }

  /// Records a detail the signed-in staff member wrote down from the item
  /// itself. [email] is shown as its source.
  Future<StaffDetail> addStaffDetail(
    Item item, {
    required String kind,
    required String detail,
    required String email,
  }) async {
    _requireStaff('staff_detail');
    await requireHoldingDesk(item);
    return _session.db.transaction((transaction) async {
      final saved = await StaffDetail.db.insertRow(
        _session,
        StaffDetail(
          itemId: item.id!,
          kind: kind,
          detail: detail,
          addedBy: _me,
          addedByEmail: email,
          addedAt: DateTime.now().toUtc(),
        ),
        transaction: transaction,
      );
      // The detail itself stays sealed; the log says only that one was
      // added, and of which kind.
      await _audit(
        _session,
        'item',
        item.id!,
        item.status.name,
        item.status.name,
        _me,
        reason: 'private detail ${saved.id} added ($kind)',
        transaction: transaction,
      );
      return saved;
    });
  }

  /// Removes staff detail [detailId] of [item], if it is there.
  Future<void> removeStaffDetail(Item item, int detailId) async {
    _requireStaff('staff_detail');
    await requireHoldingDesk(item);
    await _session.db.transaction((transaction) async {
      final detail = await StaffDetail.db.findFirstRow(
        _session,
        where: (t) => t.id.equals(detailId) & t.itemId.equals(item.id!),
        transaction: transaction,
      );
      if (detail == null) return;
      await StaffDetail.db.deleteRow(
        _session,
        detail,
        transaction: transaction,
      );
      await _audit(
        _session,
        'item',
        item.id!,
        item.status.name,
        item.status.name,
        _me,
        reason: 'private detail $detailId removed (${detail.kind})',
        transaction: transaction,
      );
    });
  }

  /// Whether [item] can be checked with questions, after its details
  /// changed.
  Future<void> setUnverifiable(Item item, bool unverifiable) async {
    _requireStaff('item_sealed');
    await ItemSealed.db.updateWhere(
      _session,
      columnValues: (t) => [t.unverifiable(unverifiable)],
      where: (t) => t.itemId.equals(item.id!),
    );
  }

  Future<List<Claim>> allClaims() async {
    _requireStaff('claims');
    return Claim.db.find(_session);
  }

  Future<List<LossReport>> openLossReports() async {
    _requireStaff('loss_report');
    return LossReport.db.find(
      _session,
      where: (t) => t.state.equals(LossReportState.open),
      orderBy: (t) => t.filedAt,
      orderDescending: true,
    );
  }

  Future<LossReport?> lossReport(int reportId) async {
    _requireStaff('loss_report');
    return LossReport.db.findById(_session, reportId);
  }

  /// What [reportIds] were shown, every search, newest first.
  Future<List<ResultSet>> resultSetsFor(Set<int> reportIds) async {
    _requireStaff('result_set');
    if (reportIds.isEmpty) return [];
    return ResultSet.db.find(
      _session,
      where: (t) => t.reportId.inSet(reportIds),
      orderBy: (t) => t.shownAt,
      orderDescending: true,
    );
  }

  Future<List<Item>> foundItemsById(Set<int> itemIds) async {
    _requireStaff('items');
    if (itemIds.isEmpty) return [];
    return Item.db.find(
      _session,
      where: (t) => t.id.inSet(itemIds) & t.type.equals(ItemType.found),
    );
  }

  Future<List<Claim>> claimsFromReport(int reportId) async {
    _requireStaff('claims');
    return Claim.db.find(
      _session,
      where: (t) => t.reportId.equals(reportId),
    );
  }

  Future<Item> setBin(Item item, String? bin) async {
    _requireStaff('items');
    await requireHoldingDesk(item);
    final updated = await Item.db.updateById(
      _session,
      item.id!,
      columnValues: (t) => [t.bin(bin)],
    );
    await _audit(
      _session,
      'item',
      item.id!,
      updated!.status.name,
      updated.status.name,
      _me,
      reason: 'bin ${bin ?? '(none)'}',
    );
    return updated;
  }

  /// Records what the signed-in staff member found on the item itself about
  /// a detail the intake check could not confirm: [present] keeps it for
  /// questions, otherwise it is removed from them. Only the desk holding
  /// the item can. Claims already open keep the questions they were given.
  Future<void> decideDetailCheck(
    Item item, {
    required String source,
    required int index,
    required bool present,
    required String email,
  }) async {
    _requireStaff('item_sealed');
    await requireHoldingDesk(item);
    await _session.db.transaction((transaction) async {
      final sealed = await ItemSealed.db.findFirstRow(
        _session,
        where: (t) => t.itemId.equals(item.id!),
        transaction: transaction,
      );
      final checks = sealed?.detailChecks ?? const <DetailCheck>[];
      final i = checks.indexWhere(
        (c) => c.source == source && c.index == index,
      );
      if (sealed == null || i < 0) {
        throw ClaimRejected(reason: 'That detail isn’t on record.');
      }
      final decided = [...checks];
      decided[i] = checks[i].copyWith(
        staff: present ? staffConfirmed : staffRemoved,
        decidedBy: email,
        decidedAt: DateTime.now().toUtc(),
      );
      await ItemSealed.db.updateById(
        _session,
        sealed.id!,
        columnValues: (t) => [t.detailChecks(decided)],
        transaction: transaction,
      );
      await _audit(
        _session,
        'item',
        item.id!,
        item.status.name,
        item.status.name,
        _me,
        reason:
            '${present ? 'confirmed' : 'removed'} $source detail '
            '${index + 1} after the intake check',
        transaction: transaction,
      );
    });
  }

  /// The sharp photos of [item] and of what is inside it, for the staff who
  /// see it ([requireDeskView]): the desk that took them. Only the staff
  /// console asks; a seeker and an assistant only ever get the blurred
  /// image (I5). Empty once purged under retention.
  Future<({List<Uint8List> photos, Uint8List? contents})> staffPhotos(
    Item item,
  ) async {
    _requireStaff('item_sealed');
    await requireDeskView(item);
    return (
      photos: [
        for (final p in await sealedPhotos(_session, item.id!))
          p.buffer.asUint8List(p.offsetInBytes, p.lengthInBytes),
      ],
      contents: await sealedContentsPhoto(_session, item.id!),
    );
  }

  /// Staff disposed of the item: record it, then purge its photos and
  /// sealed detail. An item already released or disposed of stays as it
  /// is; the item is locked so a release cannot slip in between. Returns
  /// the open claims it ended.
  Future<List<Claim>> disposeItem(Item item, {String? note}) async {
    _requireStaff('items');
    final ended = <Claim>[];
    await _session.db.transaction((transaction) async {
      await _lockItem(_session, item.id!, transaction);
      final current = (await Item.db.findById(
        _session,
        item.id!,
        transaction: transaction,
      ))!;
      await requireHoldingDesk(current, transaction: transaction);
      if (current.status == ItemStatus.claimed) {
        throw ClaimRejected(
          reason: 'This item is waiting for its owner to collect it.',
        );
      }
      if (current.status == ItemStatus.closed ||
          current.status == ItemStatus.disposed) {
        throw ClaimRejected(reason: 'That item has already left the desk.');
      }
      await Item.db.updateById(
        _session,
        item.id!,
        columnValues: (t) => [t.status(ItemStatus.disposed)],
        transaction: transaction,
      );
      await _audit(
        _session,
        'item',
        item.id!,
        current.status.name,
        ItemStatus.disposed.name,
        _me,
        reason: note,
        transaction: transaction,
      );
      // Every open claim on it ends: nobody can collect it now.
      for (final claim in await Claim.db.find(
        _session,
        where: (t) =>
            t.itemId.equals(item.id!) & t.status.inSet(_openClaimStates),
        transaction: transaction,
      )) {
        ended.add(claim);
        await Claim.db.updateById(
          _session,
          claim.id!,
          columnValues: (t) => [
            t.status(ClaimStatus.rejected),
            t.endedBecause(ClaimEnd.disposed),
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
          reason: 'item disposed of',
          transaction: transaction,
        );
      }
    });
    final fresh = await Item.db.findById(_session, item.id!);
    await purgeItemData(_session, fresh!, reason: 'disposed of');
    return ended;
  }
}

/// Records that [actor] created or revoked an AI assistant's token.
Future<void> auditAgentToken(
  Session session,
  UuidValue actor,
  String change,
) => _audit(session, 'agent_token', 0, null, 'changed', actor, reason: change);
