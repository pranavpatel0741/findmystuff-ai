import 'dart:convert';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart'
    show AuthenticationInfoAuthUserId;
import 'package:serverpod_auth_idp_server/providers/email.dart'
    show EmailAccount;

import '../generated/protocol.dart';
import '../seal/seal.dart';
import 'challenge.dart';
import 'detail_checks.dart';
import 'intake_check_call.dart';
import 'agents/intake_vision/attributes.dart';
import 'export.dart';
import 'intake_vision_call.dart';
import 'match_notes.dart';
import 'reembed.dart';
import 'retention.dart';

/// The staff console: what needs attention, each item's sealed record, bins,
/// disposal, exports and retention. Staff see sealed text but never the
/// sharp photos, which do not leave the server (I5).
class Console {
  Console(this._session);

  final Session _session;

  ScopedSession get _admin =>
      ScopedSession(_session, scope: SessionScope.admin);

  /// The desk whose items the console shows: the caller's own, or every
  /// desk when [allDesks] is set or the caller works at none.
  Future<int?> _deskFilter(bool allDesks) async =>
      allDesks ? null : (await _admin.myDesk())?.id;

  /// The desks staff can pick from, and the caller's own.
  Future<StaffDesks> desks() async {
    final mine = await _admin.myDesk();
    return StaffDesks(
      mine: mine == null ? null : DeskView(id: mine.id!, name: mine.name),
      desks: [
        for (final d in await _admin.activeDesks())
          DeskView(id: d.id!, name: d.name),
      ],
    );
  }

  /// Sends item [itemId] to desk [deskId]: only the desk holding it can.
  Future<AdminItemView> moveItem(int itemId, int deskId) async {
    await _admin.moveItemToDesk(await _found(itemId), deskId);
    return item(itemId);
  }

  Future<AdminOverview> overview({bool allDesks = false}) async {
    final now = DateTime.now().toUtc();
    final items = await _admin.foundItems(
      atDesk: await _deskFilter(allDesks),
    );
    final ids = {for (final i in items) i.id!};
    final sealed = await _admin.sealedFor(ids);
    final claims = [
      for (final c in await _admin.allClaims())
        if (ids.contains(c.itemId)) c,
    ];
    // Loss reports belong to no desk: a seeker searches every desk.
    final reports = await _admin.openLossReports();
    int claimsIn(ClaimStatus s) => claims.where((c) => c.status == s).length;
    return AdminOverview(
      receivedNotListed: items
          .where((i) => i.status == ItemStatus.received)
          .length,
      personalDetailsFlagged: sealed.values
          .where((s) => s.piiFrames.isNotEmpty)
          .length,
      unverifiable: sealed.values.where((s) => s.unverifiable).length,
      detailsToCheck: sealed.values
          .where((s) => s.checks.any(needsStaff))
          .length,
      dueForDisposal: items.where((i) => dueForDisposal(i, now)).length,
      claimsChallenged: claimsIn(ClaimStatus.challenged),
      claimsInReview: claimsIn(ClaimStatus.inReview),
      claimsNotVerified: claimsIn(ClaimStatus.notVerified),
      claimsReleased: claimsIn(ClaimStatus.released),
      claimsRejected: claimsIn(ClaimStatus.rejected),
      openReports: reports.length,
      reportsWithNewMatches: reports.where((r) => r.alertedAt != null).length,
    );
  }

  /// Found items, filtered by what needs attention: "received" (not yet
  /// listed), "check" (details the intake check could not confirm),
  /// "flagged" (personal details or unverifiable), "disposal" (held past
  /// the retention period), or everything.
  Future<List<AdminItemView>> items(
    String filter, {
    bool allDesks = false,
  }) async {
    final now = DateTime.now().toUtc();
    final items = await _admin.foundItems(
      atDesk: await _deskFilter(allDesks),
    );
    final sealed = await _admin.sealedFor({for (final i in items) i.id!});
    final desks = await _desks(items);
    final views = [
      for (final i in items) await _view(i, sealed[i.id], now, desks),
    ];
    return switch (filter) {
      'received' => [
        for (final v in views)
          if (v.status == ItemStatus.received) v,
      ],
      'check' => [
        for (final v in views)
          if (v.checks.any(needsStaff)) v,
      ],
      'flagged' => [
        for (final v in views)
          if (v.personalDetailsInFrames.isNotEmpty || v.unverifiable) v,
      ],
      'disposal' => [
        for (final v in views)
          if (v.dueForDisposal) v,
      ],
      _ => views,
    };
  }

  Future<AdminItemView> item(int itemId) async {
    final item = await _found(itemId);
    final sealed = (await _admin.sealedFor({itemId}))[itemId];
    return _view(item, sealed, DateTime.now().toUtc(), await _desks([item]));
  }

  /// The names of the desks holding [items], and the caller's own desk.
  Future<({Map<int, String> names, int? mine})> _desks(
    List<Item> items,
  ) async => (
    names: await _admin.deskNames({for (final i in items) ?i.deskId}),
    mine: (await _admin.myDesk())?.id,
  );

  Future<AdminItemView> setBin(int itemId, String? bin) async {
    final trimmed = bin?.trim();
    await _admin.setBin(
      await _found(itemId),
      trimmed == null || trimmed.isEmpty ? null : trimmed,
    );
    return item(itemId);
  }

  /// Queues the intake pipeline again for an item stuck in received. Not
  /// for a listed item: running vision again would change the sealed detail
  /// its claims are graded on.
  Future<void> retryPipeline(int itemId) async {
    final item = await _found(itemId);
    await _admin.requireHoldingDesk(item);
    if (item.status != ItemStatus.received) {
      throw ClaimRejected(
        reason: 'Only an item not yet listed can be retried.',
      );
    }
    await _session.serverpod.futureCallWithDelay(
      IntakeVisionCall.callName,
      IntakeJob(
        itemId: itemId,
        category: item.category,
        location: item.location,
        attempt: 0,
      ),
      Duration.zero,
    );
  }

  Future<void> dispose(int itemId, {String? note}) async =>
      _admin.disposeItem(await _found(itemId), note: note);

  /// Longest private detail staff can add.
  static const maxDetailLength = 300;

  /// Records a detail the signed-in staff member wrote down from item
  /// [itemId] itself, to be asked about as a [kind] question. An item that
  /// had too little to ask about can then be checked with questions.
  Future<AdminItemView> addPrivateDetail(
    int itemId,
    String kind,
    String detail,
  ) async {
    if (!QuestionKind.values.asNameMap().containsKey(kind)) {
      throw ClaimRejected(reason: 'Pick which question it answers.');
    }
    final text = detail.trim();
    if (text.length < 3) {
      throw ClaimRejected(reason: 'Describe the detail.');
    }
    if (text.length > maxDetailLength) {
      throw ClaimRejected(reason: 'Keep the detail shorter.');
    }
    final item = await _found(itemId);
    final me = _session.authenticated!.authUserId;
    final account = await EmailAccount.db.findFirstRow(
      _session,
      where: (t) => t.authUserId.equals(me),
    );
    await _admin.addStaffDetail(
      item,
      kind: kind,
      detail: text,
      email: account?.email ?? '$me',
    );
    return _afterDetailsChanged(item);
  }

  /// Records what staff found on the item about a detail the intake check
  /// could not confirm: [present] keeps it for questions, otherwise it is
  /// removed from them.
  Future<AdminItemView> decideDetail(
    int itemId,
    String source,
    int index,
    bool present,
  ) async {
    final item = await _found(itemId);
    final me = _session.authenticated!.authUserId;
    final account = await EmailAccount.db.findFirstRow(
      _session,
      where: (t) => t.authUserId.equals(me),
    );
    await _admin.decideDetailCheck(
      item,
      source: source,
      index: index,
      present: present,
      email: account?.email ?? '$me',
    );
    return _afterDetailsChanged(item);
  }

  /// Queues the intake check again for an item the photo analysis has read.
  /// Staff decisions already made are kept.
  Future<void> recheckDetails(int itemId) async {
    final item = await _found(itemId);
    await _admin.requireHoldingDesk(item);
    final sealed = (await _admin.sealedFor({itemId}))[itemId];
    if (sealed?.visionModel == null || item.purgedAt != null) {
      throw ClaimRejected(reason: 'There’s nothing recorded to check yet.');
    }
    await _session.serverpod.futureCallWithDelay(
      IntakeCheckCall.callName,
      IntakeJob(
        itemId: itemId,
        category: item.category,
        location: item.location,
        attempt: 0,
      ),
      Duration.zero,
    );
  }

  Future<AdminItemView> removePrivateDetail(int itemId, int detailId) async {
    final item = await _found(itemId);
    await _admin.removeStaffDetail(item, detailId);
    return _afterDetailsChanged(item);
  }

  /// Whether the item can be checked with questions follows from what is on
  /// record now. Claims already open keep the questions they were given.
  Future<AdminItemView> _afterDetailsChanged(Item item) async {
    final sealed = (await _admin.sealedFor({item.id!}))[item.id!];
    final features = challengeFeatures(
      attributes: sealed?.attributes,
      contentsInside: sealed?.contentsInside,
      added: staffAdded(sealed?.staffDetails ?? const []),
    );
    await _admin.setUnverifiable(
      item,
      selectChallenge(features).unverifiable,
    );
    return this.item(item.id!);
  }

  // ---- Loss reports ----

  /// Open loss reports, newest first, with how many items each was shown.
  Future<List<ReportView>> openReports() async {
    final reports = await _admin.openLossReports();
    final sets = await _admin.resultSetsFor({for (final r in reports) r.id!});
    final emails = await _emails({for (final r in reports) r.userId});
    return [
      for (final r in reports)
        _reportView(r, emails, [
          for (final s in sets)
            if (s.reportId == r.id) s,
        ]),
    ];
  }

  /// Loss report [reportId] and every item it was shown, each with match
  /// notes: the latest scored search's items closest first, then any others
  /// it was shown before. For staff only: the order and the notes say which
  /// of the seeker's words the record bears out, which would teach a false
  /// claimant the answers. Nothing here changes what the seeker sees.
  Future<ReportMatches> reportMatches(int reportId) async {
    final report = await _admin.lossReport(reportId);
    if (report == null) throw ClaimRejected(reason: 'No such report.');
    final sets = await _admin.resultSetsFor({reportId});
    final order = <int>{
      ..._closestFirst(sets),
      for (final s in sets) ...s.itemIds,
    };
    final items = {
      for (final i in await _admin.foundItemsById(order)) i.id!: i,
    };
    final sealed = await _admin.sealedFor(items.keys.toSet());
    final desks = await _admin.deskNames({
      for (final i in items.values) ?i.deskId,
    });
    final claims = {
      for (final c in await _admin.claimsFromReport(reportId)) c.itemId: c.id!,
    };
    final matches = <ReportMatch>[];
    for (final id in order) {
      final item = items[id];
      if (item == null) continue;
      final s = sealed[id];
      final public = await _admin.itemPublic(id);
      final key = public?.blurredImageKey;
      final url = key == null
          ? null
          : await _session.storage.getPublicUrl(storageId: 'public', path: key);
      matches.add(
        ReportMatch(
          itemId: id,
          category: item.category,
          status: item.status,
          location: item.location,
          heldAt: desks[item.deskId],
          intakeDate: item.dateLostFound,
          blurredImageUrl: url?.toString(),
          notes: compareFields(
            report.fields,
            itemRecord(
              tap: item.category,
              location: item.location,
              foundAt: item.dateLostFound,
              attributes: s?.attributes,
              contentsInside: s?.contentsInside ?? const [],
              added: staffAdded(s?.staffDetails ?? const []),
            ),
            lostAt: report.lostAt,
          ),
          claimId: claims[id],
        ),
      );
    }
    return ReportMatches(
      report: _reportView(report, await _emails({report.userId}), sets),
      items: matches,
    );
  }

  /// The items of the newest of [sets] that kept its scores, highest score
  /// first. [sets] are newest first.
  static List<int> _closestFirst(List<ResultSet> sets) {
    for (final s in sets) {
      final scores = s.scores;
      if (scores == null || scores.length != s.itemIds.length) continue;
      final ranked = [for (final (i, id) in s.itemIds.indexed) (id, scores[i])]
        ..sort((a, b) => b.$2.compareTo(a.$2));
      return [for (final (id, _) in ranked) id];
    }
    return const [];
  }

  ReportView _reportView(
    LossReport r,
    Map<UuidValue, String> emails,
    List<ResultSet> sets,
  ) => ReportView(
    reportId: r.id!,
    seeker: emails[r.userId] ?? '${r.userId}',
    text: r.text,
    fields: r.fields,
    lostAt: r.lostAt,
    filedAt: r.filedAt,
    alerted: r.alertedAt != null,
    shown: {for (final s in sets) ...s.itemIds}.length,
  );

  Future<Map<UuidValue, String>> _emails(Set<UuidValue> users) async {
    if (users.isEmpty) return {};
    return {
      for (final a in await EmailAccount.db.find(
        _session,
        where: (t) => t.authUserId.inSet(users),
      ))
        a.authUserId: a.email,
    };
  }

  Future<String> exportCsv() => exportItemsCsv(_admin);

  Future<RetentionReport> retention() async {
    // Only staff reach this; the purge itself is server-internal.
    await _admin.foundItems();
    return runRetention(_session);
  }

  Future<Item> _found(int itemId) async {
    final item = (await _admin.foundItems()).where((i) => i.id == itemId);
    if (item.isEmpty) throw ClaimRejected(reason: 'No such item.');
    return item.single;
  }

  Future<AdminItemView> _view(
    Item item,
    SealedSummary? sealed,
    DateTime now,
    ({Map<int, String> names, int? mine}) desks,
  ) async {
    final public = await _admin.itemPublic(item.id!);
    final key = public?.blurredImageKey;
    final url = key == null
        ? null
        : await _session.storage.getPublicUrl(storageId: 'public', path: key);
    return AdminItemView(
      id: item.id!,
      category: item.category,
      status: item.status,
      location: item.location,
      deskId: item.deskId,
      heldAt: desks.names[item.deskId],
      atMyDesk: item.deskId == null || item.deskId == desks.mine,
      bin: item.bin,
      flags: item.flags ?? const [],
      intakeDate: item.dateLostFound,
      firstPublicVisibility: item.firstPublicVisibility,
      blurredImageUrl: url?.toString(),
      features: [
        for (final f in challengeFeatures(
          attributes: sealed?.attributes,
          contentsInside: sealed?.contentsInside,
        ))
          for (final (i, d) in f.details.indexed)
            f.detailSources[i] == DetailSource.finderNote
                ? '$d (finder’s note)'
                : d,
      ],
      contentsInside: sealed?.contentsInside ?? const [],
      finderNote: sealed?.finderNote,
      finderEmail: sealed?.finderEmail,
      privateDetails: [
        for (final d in sealed?.staffDetails ?? const <StaffDetail>[])
          PrivateDetail(
            id: d.id!,
            kind: d.kind,
            question:
                questionTemplates[QuestionKind.values.asNameMap()[d.kind]] ??
                d.kind,
            detail: d.detail,
            addedBy: d.addedByEmail,
            addedAt: d.addedAt,
          ),
      ],
      analysis: _analysis(item, sealed),
      checks: sealed?.checks ?? const [],
      personalDetailsInFrames: sealed?.piiFrames ?? const [],
      unverifiable: sealed?.unverifiable ?? false,
      dueForDisposal: dueForDisposal(item, now),
      purged: item.purgedAt != null,
    );
  }

  /// How the photo analysis read [item], or null before it has run.
  static ItemAnalysis? _analysis(Item item, SealedSummary? sealed) {
    if (sealed == null || sealed.visionModel == null) return null;
    String? checked(String source, int index) {
      for (final c in sealed.checks) {
        if (c.source == source && c.index == index) return describeCheck(c);
      }
      return null;
    }

    VisionAttributes? read;
    try {
      read = VisionAttributes.fromModel(
        jsonDecode(sealed.allAttributes ?? '{}') as Map<String, dynamic>,
        frameCount: sealed.photoCount,
      );
    } catch (_) {
      // Attributes from before intake-vision v2.
    }
    return ItemAnalysis(
      model: sealed.visionModel,
      prompt: sealed.visionPrompt,
      skill: sealed.visionSkill,
      photos: sealed.photoCount,
      category: read?.category ?? const [],
      colours: [for (final c in read?.colours ?? const <Scored>[]) c.name],
      brand: read?.brand?.value,
      material: read?.material,
      seen: [
        for (final (i, d)
            in (read?.distinguishing ?? const <Feature>[]).indexed)
          SeenDetail(
            kind: d.kind,
            detail: '${d.feature}: ${d.detail}',
            photo: d.frame == null ? null : d.frame! + 1,
            visibility: d.visibility,
            checked: checked(markSource, i),
          ),
      ],
      writing: [
        for (final (i, t) in (read?.textVisible ?? const <SeenText>[]).indexed)
          [
            t.where.isEmpty ? '"${t.text}"' : '"${t.text}" (${t.where})',
            ?checked(writingSource, i),
          ].join(': '),
      ],
      contentsSeen: read?.contentsVisible ?? const [],
      fromFinder: [
        for (final d in read?.finderReported ?? const <ReportedDetail>[])
          '${d.feature}: ${d.detail}',
      ],
      uncertain: read?.uncertain ?? const [],
      searchText: searchText((
        itemId: item.id!,
        category: item.category,
        location: item.location,
        attributes: sealed.allAttributes,
      )),
      searchModel: sealed.embeddingModel,
      photoSearch: sealed.hasImageVector,
    );
  }
}
