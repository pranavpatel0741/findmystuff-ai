import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import '../seal/seal.dart';

/// Reports, as seen by a signed-in user. Their own reports come back whole;
/// anyone else's come back as an [ItemSummary] (I1). All item data goes
/// through a claimant-scoped [ScopedSession].
///
/// Found items are handed in through IntakeEndpoint; searching is
/// SearchEndpoint.
class ItemsEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static ScopedSession _claimant(Session session) =>
      ScopedSession(session, scope: SessionScope.claimant);

  /// Get a single item by ID
  Future<ItemSummary?> getById(Session session, int id) {
    return _claimant(session).summary(id);
  }

  /// Get all reports by current user
  Future<List<Item>> getMyReports(Session session) {
    return _claimant(session).ownItems();
  }

  /// Update item status
  Future<Item> updateStatus(
    Session session,
    int id,
    ItemStatus newStatus,
  ) async {
    final claimant = _claimant(session);
    final item = await _ownItemOrThrow(claimant, id);
    return claimant.updateOwnItem(item.copyWith(status: newStatus));
  }

  /// Delete an item (only by owner)
  Future<bool> deleteItem(Session session, int id) async {
    final claimant = _claimant(session);
    final item = await _ownItemOrThrow(claimant, id);
    await claimant.deleteOwnItem(item);
    return true;
  }

  /// The caller's own report [id]. Someone else's report looks the same as
  /// a missing one, so ids cannot be probed for existence.
  static Future<Item> _ownItemOrThrow(ScopedSession claimant, int id) async {
    final item = await claimant.ownItem(id);
    if (item == null) {
      throw Exception('Only the reporter can change this item');
    }
    return item;
  }
}
