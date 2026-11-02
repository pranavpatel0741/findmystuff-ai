import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../seal/seal.dart';
import 'challenge.dart';
import 'export.dart';
import 'intake_vision_call.dart';
import 'retention.dart';

/// The staff console: what needs attention, each item's sealed record, bins,
/// disposal, exports and retention. Staff see sealed text but never the
/// sharp photos, which do not leave the server (I5).
class Console {
  Console(this._session);

  final Session _session;

  ScopedSession get _admin =>
      ScopedSession(_session, scope: SessionScope.admin);

  Future<AdminOverview> overview() async {
    final now = DateTime.now().toUtc();
    final items = await _admin.foundItems();
    final sealed = await _admin.sealedFor({for (final i in items) i.id!});
    final claims = await _admin.allClaims();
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
  /// listed), "flagged" (personal details or unverifiable), "disposal"
  /// (held past the retention period), or everything.
  Future<List<AdminItemView>> items(String filter) async {
    final now = DateTime.now().toUtc();
    final items = await _admin.foundItems();
    final sealed = await _admin.sealedFor({for (final i in items) i.id!});
    final views = [for (final i in items) await _view(i, sealed[i.id], now)];
    return switch (filter) {
      'received' => [
        for (final v in views)
          if (v.status == ItemStatus.received) v,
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
    return _view(item, sealed, DateTime.now().toUtc());
  }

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
  ) async {
    final public = await _admin.itemPublic(item.id!);
    final url = public == null
        ? null
        : await _session.storage.getPublicUrl(
            storageId: 'public',
            path: public.blurredImageKey,
          );
    return AdminItemView(
      id: item.id!,
      category: item.category,
      status: item.status,
      location: item.location,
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
          for (final d in f.details) d,
      ],
      contentsInside: sealed?.contentsInside ?? const [],
      personalDetailsInFrames: sealed?.piiFrames ?? const [],
      unverifiable: sealed?.unverifiable ?? false,
      dueForDisposal: dueForDisposal(item, now),
      purged: item.purgedAt != null,
    );
  }
}
