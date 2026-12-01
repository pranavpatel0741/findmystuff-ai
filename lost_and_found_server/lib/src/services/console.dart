import 'dart:convert';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart'
    show AuthenticationInfoAuthUserId;
import 'package:serverpod_auth_idp_server/providers/email.dart'
    show EmailAccount;

import '../generated/protocol.dart';
import '../seal/seal.dart';
import 'challenge.dart';
import 'claims.dart' show Claims;
import 'detail_checks.dart';
import 'intake_check_call.dart';
import 'agents/gemini_client.dart';
import 'agents/intake_vision/attributes.dart';
import 'export.dart';
import 'intake_vision_call.dart';
import 'inventory.dart';
import 'loss_search.dart';
import 'match_notes.dart';
import 'notify.dart';
import 'reembed.dart';
import 'retention.dart';

/// The staff console: what needs attention, each item's sealed record, bins,
/// disposal, exports and retention. A desk works on its own items: their
/// sealed record and sharp photos, and the loss reports they were shown
/// to. Other desks' items show only where they are.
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
    final desk = await _deskFilter(allDesks);
    final items = await _admin.foundItems(atDesk: desk);
    final ids = {for (final i in items) i.id!};
    final sealed = await _admin.sealedFor(ids);
    final claims = [
      for (final c in await _admin.allClaims())
        if (ids.contains(c.itemId)) c,
    ];
    final (reports, _) = await _reportsAt(desk);
    int claimsIn(ClaimStatus s) => claims.where((c) => c.status == s).length;
    // Released with a pickup code and not yet collected. Claims released
    // before pickup codes have nothing to hand over against.
    final waiting = [
      for (final c in claims)
        if (c.status == ClaimStatus.released &&
            c.pickupCode != null &&
            c.collectedAt == null)
          c,
    ];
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
      readyForPickup: waiting.length,
      pickupOverdue: waiting
          .where((c) => c.collectBy != null && c.collectBy!.isBefore(now))
          .length,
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
    // With [allDesks], other desks' items show only where they are and
    // their public view, as in [item].
    final seen = {
      for (final i in items)
        if (await _admin.seesItem(i)) i.id!,
    };
    final sealed = await _admin.sealedFor(seen);
    final desks = await _desks(items);
    final views = [
      for (final i in items)
        await _view(i, sealed[i.id], now, desks, sees: seen.contains(i.id)),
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

  /// Item [itemId]: everything for the staff who see it, only where it is
  /// and its public view for other desks.
  Future<AdminItemView> item(int itemId) async {
    final item = await _found(itemId);
    final sees = await _admin.seesItem(item);
    final sealed = sees ? (await _admin.sealedFor({itemId}))[itemId] : null;
    return _view(
      item,
      sealed,
      DateTime.now().toUtc(),
      await _desks([item]),
      sees: sees,
    );
  }

  /// The desk's inventory: items still at any desk with every word of
  /// [text] in what is written down about them, then the ones an AI search
  /// for [text] or [photo] finds closest, unless [text] is an item number.
  /// A desk searches the whole record
  /// of the items it sees, and other desks' items by what any desk sees of
  /// them. [search] is for tests; the app's runs on Gemini.
  Future<InventorySearch> inventory(
    String text, {
    Uint8List? photo,
    LossSearch? search,
  }) async {
    final words = text.trim();
    if (words.length > LossSearch.maxTextLength) {
      throw ClaimRejected(reason: 'Keep the search shorter.');
    }
    final now = DateTime.now().toUtc();
    final held = [
      for (final i in await _admin.foundItems())
        if (i.status != ItemStatus.closed && i.status != ItemStatus.disposed) i,
    ];
    final seen = {
      for (final i in held)
        if (await _admin.seesItem(i)) i.id!,
    };
    final sealed = await _admin.sealedFor(seen);
    final desks = await _desks(held);
    final views = {
      for (final i in held)
        i.id!: await _view(
          i,
          sealed[i.id],
          now,
          desks,
          sees: seen.contains(i.id),
        ),
    };

    final wanted = searchWords(words);
    final byWords = [
      for (final v in views.values)
        if (hasEveryWord(wanted, _recorded(v))) v,
    ]..sort(_mineFirst);

    var closest = const <int>[];
    String? note;
    if (photo != null || (words.isNotEmpty && !isItemNumber(words))) {
      Future<List<int>> run(LossSearch s) => s.closest(_session, words, photo);
      try {
        closest = search == null
            ? await LossSearch.withGemini(_session, run)
            : await run(search);
      } on LossReportRejected {
        note = _noAi;
      } on GeminiException {
        note = _noAi;
      }
    }
    final listed = {for (final v in byWords) v.id};
    final byAi = [
      for (final id in closest)
        if (!listed.contains(id) && views[id] != null) views[id]!,
    ];
    return InventorySearch(
      items: [...byWords, ...byAi],
      byAi: [for (final v in byAi) v.id],
      note: note,
    );
  }

  static const _noAi =
      'The AI search isn’t available right now: these are word matches only.';

  /// Everything written down about [v] that a word search looks through.
  /// Blank for what the caller does not see.
  static List<String> _recorded(AdminItemView v) => [
    '#${v.id}',
    v.category,
    ?v.colour,
    v.location,
    ?v.heldAt,
    ?v.bin,
    ...v.features,
    ...v.contentsInside,
    ?v.finderNote,
    for (final d in v.privateDetails) d.detail,
    if (v.analysis case final a?) ...[
      ...a.category,
      ...a.colours,
      ?a.brand,
      ?a.material,
      for (final s in a.seen) s.detail,
      ...a.writing,
      ...a.contentsSeen,
      ...a.fromFinder,
      a.searchText,
    ],
  ];

  /// The caller's own desk first, then the newest in.
  static int _mineFirst(AdminItemView a, AdminItemView b) {
    if (a.atMyDesk != b.atMyDesk) return a.atMyDesk ? -1 : 1;
    final byDate = b.intakeDate.compareTo(a.intakeDate);
    return byDate != 0 ? byDate : b.id.compareTo(a.id);
  }

  /// The sharp photos of item [itemId], for the staff who see it.
  Future<ItemPhotos> photos(int itemId) async {
    final (:photos, :contents) = await _admin.staffPhotos(
      await _found(itemId),
    );
    return ItemPhotos(
      photos: [for (final p in photos) base64Encode(p)],
      contents: contents == null ? null : base64Encode(contents),
    );
  }

  /// The names of the desks holding [items], and the caller's own desk.
  Future<({Map<int, String> names, int? mine})> _desks(
    List<Item> items,
  ) async => (
    names: await _admin.deskNames({for (final i in items) ?i.deskId}),
    mine: (await _admin.myDesk())?.id,
  );

  /// The longest bin label, a shelf code like "M-12".
  static const maxBinLength = 40;

  Future<AdminItemView> setBin(int itemId, String? bin) async {
    final trimmed = bin?.trim();
    if (trimmed != null && trimmed.length > maxBinLength) {
      throw ClaimRejected(reason: 'Keep the bin label shorter.');
    }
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

  Future<void> dispose(int itemId, {String? note}) async {
    if (note != null && note.length > Claims.maxNoteLength) {
      throw ClaimRejected(reason: 'Keep the note shorter.');
    }
    final item = await _found(itemId);
    final ended = await _admin.disposeItem(item, note: note);
    final desk = await deskOf(_session, item.deskId);
    await tellEnded(
      _session,
      ended,
      because: ClaimEnd.disposed,
      where: deskLine(desk?.name, hours: desk?.hours),
    );
  }

  /// Longest name and contact staff take at the counter, and longest
  /// description.
  static const maxOwnerName = 120;
  static const maxOwnerContact = 200;
  static const maxDescription = 2000;

  /// What someone at the counter said about item [itemId], set against the
  /// desk's record word by word, before staff show them anything. No AI.
  Future<List<MatchNote>> checkDescription(int itemId, String text) async {
    final item = await _found(itemId);
    await _admin.requireDeskView(item);
    final words = text.trim();
    if (words.length > maxDescription) {
      throw ClaimRejected(reason: 'Keep the description shorter.');
    }
    final sealed = (await _admin.sealedFor({itemId}))[itemId];
    return compareText(words, _recordOf(item, sealed));
  }

  /// Hands item [itemId] to its owner at the counter, with no claim in the
  /// app: they described it first and staff checked their photo ID. Anyone
  /// whose claim it ends is told.
  Future<AdminItemView> returnInPerson(
    int itemId, {
    required String ownerName,
    String? ownerContact,
    required String described,
    required bool idChecked,
  }) async {
    final name = ownerName.trim();
    final contact = ownerContact?.trim();
    final words = described.trim();
    if (!idChecked) {
      throw ClaimRejected(reason: 'Check their photo ID first.');
    }
    if (name.isEmpty || words.isEmpty) {
      throw ClaimRejected(
        reason: 'Write down their name and how they described it.',
      );
    }
    if (name.length > maxOwnerName ||
        (contact?.length ?? 0) > maxOwnerContact ||
        words.length > maxDescription) {
      throw ClaimRejected(reason: 'Keep it shorter.');
    }
    final item = await _found(itemId);
    final ended = await _admin.returnInPerson(
      item,
      ownerName: name,
      ownerContact: contact == null || contact.isEmpty ? null : contact,
      described: words,
    );
    final desk = await deskOf(_session, item.deskId);
    await tellEnded(
      _session,
      ended,
      because: ClaimEnd.returnedInPerson,
      where: deskLine(desk?.name, hours: desk?.hours),
    );
    return this.item(itemId);
  }

  /// [item]'s record, as match notes compare it.
  static ItemRecord _recordOf(Item item, SealedSummary? sealed) => itemRecord(
    tap: item.category,
    location: item.location,
    foundAt: item.dateLostFound,
    attributes: sealed?.attributes,
    contentsInside: sealed?.contentsInside ?? const [],
    added: staffAdded(sealed?.staffDetails ?? const []),
  );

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

  /// Open loss reports shown an item at the caller's desk, newest first,
  /// with how many items each was shown. Staff at no desk see them all.
  Future<List<ReportView>> openReports() async {
    final (reports, sets) = await _reportsAt((await _admin.myDesk())?.id);
    final emails = await _emails({for (final r in reports) r.userId});
    return [
      for (final r in reports)
        _reportView(r, emails, [
          for (final s in sets)
            if (s.reportId == r.id) s,
        ]),
    ];
  }

  /// Open loss reports that may be for item [itemId], newest first: those
  /// whose latest search showed it, and those it flagged when it was listed
  /// whose seeker has not searched since. Only for staff who see the item
  /// fully: its own desk's, or staff at no desk.
  Future<List<ReportView>> itemReports(int itemId) async {
    final item = await _found(itemId);
    await _admin.requireDeskView(item);
    final reports = await _admin.openLossReports();
    final sets = await _admin.resultSetsFor({for (final r in reports) r.id!});
    final latest = <int, ResultSet>{};
    for (final s in sets) {
      latest.putIfAbsent(s.reportId, () => s);
    }
    final flagged = await _admin.alertsOf(itemId);
    final matching = [
      for (final r in reports)
        if (latest[r.id]?.itemIds.contains(itemId) ?? false)
          r
        else if (flagged[r.id] case final at?
            when latest[r.id] == null || at.isAfter(latest[r.id]!.shownAt))
          r,
    ];
    final emails = await _emails({for (final r in matching) r.userId});
    return [
      for (final r in matching)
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
  ///
  /// Only for a report shown an item at the caller's desk; another desk's
  /// items in it show where they are, without notes.
  Future<ReportMatches> reportMatches(int reportId) async {
    final (report, sets, items, mine) = await _reportForDesk(reportId);
    final seen = {for (final s in sets) ...s.itemIds};
    // What was listed since their last search first: they haven't seen it.
    final order = <int>{
      for (final id in items.keys)
        if (!seen.contains(id)) id,
      ..._closestFirst(sets),
      ...seen,
    };
    final sealed = await _admin.sealedFor(items.keys.toSet());
    final desks = await _admin.deskNames({
      for (final i in items.values) ?i.deskId,
    });
    final claims = {
      for (final c in await _admin.claimsFromReport(reportId)) c.itemId: c.id!,
    };
    final invited = await _admin.invitesFor(reportId);
    final matches = <ReportMatch>[];
    for (final id in order) {
      final item = items[id];
      if (item == null) continue;
      final s = sealed[id];
      final ours = mine == null || item.deskId == null || item.deskId == mine;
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
          atMyDesk: mine != null && item.deskId == mine,
          invitedAt: invited[id],
          newSinceSearch: !seen.contains(id),
          intakeDate: item.dateLostFound,
          blurredImageUrl: url?.toString(),
          notes: ours
              ? reportNotes(
                  report.text,
                  report.fields,
                  _recordOf(item, s),
                  lostAt: report.lostAt,
                )
              : const [],
          claimId: claims[id],
        ),
      );
    }
    return ReportMatches(
      report: _reportView(report, await _emails({report.userId}), sets),
      items: matches,
    );
  }

  /// Asks the owner of loss report [reportId] to come to the desk about
  /// item [itemId]: one their report was shown, held at the caller's desk.
  Future<ReportMatches> invite(int reportId, int itemId) async {
    final (report, _, items, _) = await _reportForDesk(reportId);
    final item = items[itemId];
    if (item == null) {
      throw ClaimRejected(reason: 'That report was never shown this item.');
    }
    await _admin.inviteToDesk(report, item);
    final desk = await deskOf(_session, item.deskId);
    await tellStudent(
      _session,
      report.userId,
      kind: NoticeKind.deskInvite,
      reportId: report.id,
      itemId: item.id,
      dedupeKey: 'invite:${report.id}:${item.id}',
      subject: '${desk?.name ?? 'A lost-and-found desk'} may have your item',
      text:
          '${deskLine(desk?.name, hours: desk?.hours)} may have the item you '
          'reported lost. Open the app to see it and claim it.'
          '${desk?.location == null ? '' : ' The desk is at ${desk!.location}.'}',
    );
    return reportMatches(reportId);
  }

  /// The photo the seeker added to loss report [reportId], for staff at a
  /// desk it was shown an item from. Null when there is none.
  Future<String?> reportPhoto(int reportId) async {
    final (report, _, _, _) = await _reportForDesk(reportId);
    final photo = await lossReportPhoto(_session, report);
    return photo == null ? null : base64Encode(photo);
  }

  /// Open loss reports shown at least one item held at [desk], with their
  /// result sets; every open report when [desk] is null. A report is a
  /// desk's work once it has been shown one of the desk's items.
  Future<(List<LossReport>, List<ResultSet>)> _reportsAt(int? desk) async {
    final reports = await _admin.openLossReports();
    final ids = {for (final r in reports) r.id!};
    final sets = await _admin.resultSetsFor(ids);
    if (desk == null) return (reports, sets);
    final alerts = await _admin.alertsFor(ids);
    final ours = {
      for (final i in await _admin.foundItemsById({
        for (final s in sets) ...s.itemIds,
        for (final a in alerts.values) ...a,
      }))
        if (i.deskId == desk) i.id!,
    };
    // Shown one of the desk's items, or flagged by one when it was listed.
    final shown = {
      for (final s in sets)
        if (s.itemIds.any(ours.contains)) s.reportId,
      for (final MapEntry(key: report, value: items) in alerts.entries)
        if (items.any(ours.contains)) report,
    };
    return (
      [
        for (final r in reports)
          if (shown.contains(r.id)) r,
      ],
      [
        for (final s in sets)
          if (shown.contains(s.reportId)) s,
      ],
    );
  }

  /// Loss report [reportId], its result sets, the items it was shown or
  /// flagged by, and the caller's desk; refused unless one of those is at
  /// that desk.
  Future<(LossReport, List<ResultSet>, Map<int, Item>, int?)> _reportForDesk(
    int reportId,
  ) async {
    final report = await _admin.lossReport(reportId);
    if (report == null) throw ClaimRejected(reason: 'No such report.');
    final sets = await _admin.resultSetsFor({reportId});
    final flagged = (await _admin.alertsFor({reportId}))[reportId] ?? {};
    final items = {
      for (final i in await _admin.foundItemsById({
        for (final s in sets) ...s.itemIds,
        ...flagged,
      }))
        i.id!: i,
    };
    final mine = (await _admin.myDesk())?.id;
    if (mine != null && !items.values.any((i) => i.deskId == mine)) {
      throw ClaimRejected(reason: 'That report has no match at your desk.');
    }
    return (report, sets, items, mine);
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
    hasPhoto: r.photoKey != null,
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

  /// Who [item] was handed to at the counter, when and by whom.
  Future<String?> _handedOver(Item item) async {
    if (item.status != ItemStatus.closed) return null;
    final r = await _admin.inPersonReturn(item.id!);
    if (r == null) return null;
    final staff = (await _emails({r.handedOverBy}))[r.handedOverBy];
    return 'To ${r.ownerName}${r.ownerContact == null ? '' : ' (${r.ownerContact})'} '
        'at the counter, ${r.at.toIso8601String().substring(0, 10)}'
        '${staff == null ? '' : ', by $staff'}. They described it as: '
        '“${r.described}”';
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

  /// [sealed] is null for a caller who does not [sees] the item.
  Future<AdminItemView> _view(
    Item item,
    SealedSummary? sealed,
    DateTime now,
    ({Map<int, String> names, int? mine}) desks, {
    required bool sees,
  }) async {
    final public = await _admin.itemPublic(item.id!);
    final key = public?.blurredImageKey;
    final url = key == null
        ? null
        : await _session.storage.getPublicUrl(storageId: 'public', path: key);
    return AdminItemView(
      id: item.id!,
      category: item.category,
      colour: public?.coarseAttrs['colour'],
      status: item.status,
      location: item.location,
      deskId: item.deskId,
      heldAt: desks.names[item.deskId],
      atMyDesk: item.deskId == null || item.deskId == desks.mine,
      seesDetails: sees,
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
      handedOverInPerson: await _handedOver(item),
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
