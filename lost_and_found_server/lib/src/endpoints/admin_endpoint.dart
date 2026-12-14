import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/claims.dart';
import '../services/console.dart';
import '../services/admins.dart';
import '../services/agent_access.dart';
import '../services/people.dart';
import '../services/photo.dart';

/// Claim review for lost-and-found staff. Only accounts with the admin scope
/// (granted from the admin email list) can call any of this.
class AdminEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Staff signed in to the app; a staff AI assistant uses
  /// StaffAgentEndpoint, which has no release, disposal or export.
  @override
  Set<Scope> get requiredScopes => {Scope.admin, AgentAccess.person};

  /// Claims on items at the caller's desk, or every desk with [allDesks].
  Future<List<ClaimQueueEntry>> claimQueue(
    Session session, {
    bool? allDesks,
  }) => Claims(session).queue(allDesks: allDesks ?? false);

  /// Everything about a claim, for the desk holding its item.
  Future<EvidencePacket> evidencePacket(Session session, int claimId) =>
      Claims(session).packet(claimId);

  /// The claimant's own photo and their loss report's photo, for the desk
  /// holding the item.
  Future<ClaimPhotos> claimPhotos(Session session, int claimId) =>
      Claims(session).photos(claimId);

  /// Signs a release. [possessionProof]: the claimant showed it was theirs
  /// in person (the device unlocked, the serial matched a receipt).
  Future<void> release(
    Session session,
    int claimId, {
    required bool possessionProof,
    String? reason,
  }) => Claims(session).decide(
    claimId,
    release: true,
    possessionProof: possessionProof,
    reason: reason,
  );

  Future<void> reject(Session session, int claimId, {String? reason}) =>
      Claims(session).decide(claimId, release: false, reason: reason);

  /// The item waiting for the pickup code the person at the counter shows,
  /// or null. Never the code of any item.
  Future<PickupView?> pickup(Session session, String code) =>
      Claims(session).pickup(code);

  /// Hands over the item waiting for [code]: the owner showed it at the
  /// desk holding the item.
  Future<PickupView> handOver(Session session, String code) =>
      Claims(session).handOver(code);

  /// Lets the claimant try once more, started in person.
  Future<void> allowRetry(Session session, int claimId) =>
      Claims(session).allowRetry(claimId);

  // ---- Loss reports ----

  /// Open loss reports, newest first. People only, like everything here.
  Future<List<ReportView>> openReports(Session session) =>
      Console(session).openReports();

  /// A loss report and the items it was shown, with match notes: which of
  /// the seeker's words each item's record agrees with. Staff-only.
  Future<ReportMatches> reportMatches(Session session, int reportId) =>
      Console(session).reportMatches(reportId);

  /// The open loss reports that may be for item [itemId]: whether the desk
  /// has a match for what it logged. Staff who see the item only.
  Future<List<ReportView>> itemReports(Session session, int itemId) =>
      Console(session).itemReports(itemId);

  // ---- Items ----

  /// The desks staff can pick from, and the one the caller works at.
  Future<StaffDesks> desks(Session session) => Console(session).desks();

  /// Every open desk and the accounts with their roles, read-only: the
  /// People & desks page. Accounts and roles come from the server's
  /// settings; nobody can change them from the app.
  Future<PeopleView> people(Session session) => listPeople(
    session,
    admins: adminEmailsFrom(session.passwords['adminEmails']),
  );

  /// Counts for the caller's desk, or every desk with [allDesks]. Open loss
  /// reports are counted across every desk.
  Future<AdminOverview> overview(Session session, {bool? allDesks}) =>
      Console(session).overview(allDesks: allDesks ?? false);

  /// [filter]: "received", "flagged", "disposal", or "all". Items at the
  /// caller's desk, or every desk with [allDesks].
  Future<List<AdminItemView>> items(
    Session session,
    String filter, {
    bool? allDesks,
  }) => Console(session).items(filter, allDesks: allDesks ?? false);

  Future<AdminItemView> item(Session session, int itemId) =>
      Console(session).item(itemId);

  /// The sharp photos of an item, for the desk holding it. An assistant
  /// never gets them: it cannot call this endpoint.
  Future<ItemPhotos> itemPhotos(Session session, int itemId) =>
      Console(session).photos(itemId);

  /// Searches every desk's inventory by words (keys, black wallet, #12),
  /// then by AI for the words or a [photo] (base64 JPEG) of one like it.
  Future<InventorySearch> searchInventory(
    Session session,
    String text, {
    String? photo,
  }) {
    Uint8List? bytes;
    if (photo != null) {
      try {
        bytes = decodePhoto(photo);
      } on PhotoProblem catch (e) {
        throw ClaimRejected(reason: e.reason);
      }
    }
    return Console(session).inventory(text, photo: bytes);
  }

  /// Asks the owner of a loss report to come to the desk about an item it
  /// was shown and the desk holds. They see which item and desk, nothing
  /// from the record.
  Future<ReportMatches> inviteToDesk(
    Session session,
    int reportId,
    int itemId,
  ) => Console(session).invite(reportId, itemId);

  /// What someone at the counter said about an item, set against the
  /// desk's record before staff show them anything.
  Future<List<MatchNote>> checkDescription(
    Session session,
    int itemId,
    String text,
  ) => Console(session).checkDescription(itemId, text);

  /// Hands an item to its owner at the counter with no claim in the app,
  /// signed by the staff member: they described it first and staff checked
  /// their photo ID.
  Future<AdminItemView> returnInPerson(
    Session session,
    int itemId, {
    required String ownerName,
    String? ownerContact,
    required String described,
    required bool idChecked,
  }) => Console(session).returnInPerson(
    itemId,
    ownerName: ownerName,
    ownerContact: ownerContact,
    described: described,
    idChecked: idChecked,
  );

  /// Puts an item nobody collected by its date back on the shelf.
  Future<void> putBackOnShelf(Session session, int claimId) =>
      Claims(session).putBack(claimId);

  /// The photo on a loss report, for a desk it was shown an item from.
  Future<String?> reportPhoto(Session session, int reportId) =>
      Console(session).reportPhoto(reportId);

  Future<AdminItemView> setBin(Session session, int itemId, String? bin) =>
      Console(session).setBin(itemId, bin);

  /// Sends an item to another desk, which then holds it. Only staff at the
  /// desk holding it can.
  Future<AdminItemView> moveItem(Session session, int itemId, int deskId) =>
      Console(session).moveItem(itemId, deskId);

  /// Records a detail staff wrote down from the item itself, asked about as
  /// a [kind] question (contents, marking, attachment, damage, writing,
  /// brand or other). People only: no assistant can change what proves
  /// ownership.
  Future<AdminItemView> addPrivateDetail(
    Session session,
    int itemId,
    String kind,
    String detail,
  ) => Console(session).addPrivateDetail(itemId, kind, detail);

  /// Records what staff found on the item about a detail the intake check
  /// could not confirm ([source] "mark" or "writing", its [index]):
  /// [present] keeps it for ownership questions, otherwise it is removed
  /// from them. Only the desk holding the item can.
  Future<AdminItemView> decideDetail(
    Session session,
    int itemId,
    String source,
    int index,
    bool present,
  ) => Console(session).decideDetail(itemId, source, index, present);

  /// Runs the intake check on an item again, in the background.
  Future<void> recheckDetails(Session session, int itemId) =>
      Console(session).recheckDetails(itemId);

  Future<AdminItemView> removePrivateDetail(
    Session session,
    int itemId,
    int detailId,
  ) => Console(session).removePrivateDetail(itemId, detailId);

  /// Runs the intake pipeline again for an item stuck in received.
  Future<void> retryPipeline(Session session, int itemId) =>
      Console(session).retryPipeline(itemId);

  /// Records that staff disposed of an item, and purges its photos and
  /// sealed detail.
  Future<void> disposeItem(Session session, int itemId, {String? note}) =>
      Console(session).dispose(itemId, note: note);

  /// Items as CSV: the export allow-list's columns only.
  Future<String> exportItemsCsv(Session session) =>
      Console(session).exportCsv();

  /// Runs the retention policy now instead of waiting for the daily run.
  Future<RetentionReport> runRetention(Session session) =>
      Console(session).retention();
}
