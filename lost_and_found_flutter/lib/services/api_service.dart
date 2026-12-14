import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:lost_and_found_client/lost_and_found_client.dart';

import '../main.dart';

/// [image] at most [longest] pixels on its longest side, keeping its shape;
/// a smaller one as it is.
img.Image fitWithin(img.Image image, int longest) {
  if (image.width <= longest && image.height <= longest) return image;
  return image.width >= image.height
      ? img.copyResize(image, width: longest)
      : img.copyResize(image, height: longest);
}

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _fake ?? _instance;
  ApiService._internal();

  /// What [ApiService.new] returns in a test, instead of the one that talks
  /// to the server. Null, as in the app, for the real one.
  static ApiService? _fake;
  @visibleForTesting
  static set fake(ApiService? fake) => _fake = fake;

  /// A photo the picker already made small enough is sent as it is.
  static const _smallEnough = 600 * 1024;

  /// Photos as base64, at most 1024 pixels on their longest side. The
  /// picker already shrinks them (natively, and fast); only a photo that
  /// came back larger is decoded and shrunk here, which runs on the UI
  /// thread on the web.
  Future<List<String>> _convertPhotosToBase64(List<XFile> photos) async {
    List<String> photoBase64List = [];
    for (var i = 0; i < photos.length; i++) {
      final bytes = await photos[i].readAsBytes();
      if (bytes.length <= _smallEnough) {
        photoBase64List.add(base64Encode(bytes));
        continue;
      }

      // Decode image
      final image = img.decodeImage(bytes);
      if (image == null) {
        debugPrint('Photo ${i + 1} couldn’t be read.');
        continue;
      }

      // At most 1024 pixels on the longest side, as a JPEG at quality 85.
      final compressedBytes = img.encodeJpg(
        fitWithin(image, 1024),
        quality: 85,
      );
      final base64Image = base64Encode(compressedBytes);
      photoBase64List.add(base64Image);
    }
    return photoBase64List;
  }

  /// Log a found item someone brought to the signed-in staff member's desk:
  /// photos, a category, one-tap flags, where it was found, and what the
  /// finder said. Returns the item number; vision runs on the server
  /// afterwards.
  Future<int> submitFoundItem({
    required List<XFile> photos,
    required String category,
    required List<IntakeFlag> flags,
    required String location,
    required Duration timeTaken,
    XFile? contentsPhoto,
    String? finderNote,
    String? finderEmail,
  }) async {
    final contents = contentsPhoto == null
        ? <String>[]
        : await _convertPhotosToBase64([contentsPhoto]);
    return client.intake.submitFound(
      photos: await _convertPhotosToBase64(photos),
      category: category,
      flags: flags,
      location: location,
      intakeMillis: timeTaken.inMilliseconds,
      contentsPhoto: contents.firstOrNull,
      finderNote: finderNote == null || finderNote.isEmpty ? null : finderNote,
      finderEmail: finderEmail == null || finderEmail.isEmpty
          ? null
          : finderEmail,
    );
  }

  /// Describe what you lost and search: your own words, details each marked
  /// sure or not sure, and optionally a photo of one like it. Returns the
  /// published found items that could be it, newest first, with no scores.
  Future<LossReportResult> fileLossReport({
    required String text,
    required List<LossField> fields,
    XFile? photo,
    DateTime? lostAt,
  }) async {
    final photos = photo == null
        ? <String>[]
        : await _convertPhotosToBase64([photo]);
    return client.search.fileLossReport(
      text: text,
      fields: fields,
      photo: photos.firstOrNull,
      lostAt: lostAt,
    );
  }

  /// Runs one of your reports again against what is listed now.
  Future<LossReportResult> searchAgain(int reportId) =>
      client.search.searchAgain(reportId);

  Future<List<LossReport>> myLossReports() => client.search.myLossReports();

  /// Stops re-matching one of your reports: you found it, or gave up.
  Future<void> closeLossReport(int reportId) =>
      client.search.closeLossReport(reportId);

  /// Starts a claim on an item from one of your searches. Returns the
  /// questions to answer.
  Future<ChallengeView> openClaim(int reportId, int itemId) =>
      client.claim.openClaim(reportId, itemId);

  Future<ClaimView> answerChallenge(int claimId, List<String> answers) =>
      client.claim.answerChallenge(claimId, answers);

  /// Adds the claimant's own old photo of the item to their claim. Only
  /// staff see what it showed.
  Future<void> addOwnerPhoto(int claimId, XFile photo) async =>
      client.claim.addOwnerPhoto(claimId, await _ownerPhotoBase64(photo));

  /// The largest photo the server takes.
  static const _maxPhotoBytes = 4 * 1024 * 1024;

  /// The original file when it fits, so it keeps the date it was taken;
  /// otherwise a smaller copy that keeps the photo's own data.
  Future<String> _ownerPhotoBase64(XFile photo) async {
    final bytes = await photo.readAsBytes();
    if (bytes.length <= _maxPhotoBytes) return base64Encode(bytes);
    final image = img.decodeImage(bytes);
    if (image == null) {
      throw ClaimRejected(reason: 'That photo couldn’t be read.');
    }
    final smaller = fitWithin(image, 2048)..exif = image.exif;
    return base64Encode(img.encodeJpg(smaller, quality: 85));
  }

  Future<List<ClaimView>> myClaims() => client.claim.myClaims();

  /// The questions of a claim still waiting for answers.
  Future<ChallengeView> myChallenge(int claimId) =>
      client.claim.myChallenge(claimId);

  /// Every lost-and-found desk, where it is and when it is open. Anyone
  /// may ask, signed in or not; fetched once.
  Future<List<DeskInfo>> deskList() =>
      _deskList ??= client.desks.list().catchError((Object e) {
        _deskList = null;
        throw e;
      });
  Future<List<DeskInfo>>? _deskList;

  /// The desk called [name], if it is listed.
  Future<DeskInfo?> desk(String? name) async {
    if (name == null) return null;
    try {
      return (await deskList()).where((d) => d.name == name).firstOrNull;
    } catch (_) {
      return null;
    }
  }

  // ---- Staff (admin scope only) ----

  /// Claims on items at the caller's desk.
  Future<List<ClaimQueueEntry>> claimQueue() => client.admin.claimQueue();

  /// The desks staff can pick from, and the caller's own.
  Future<StaffDesks> desks() => client.admin.desks();

  /// Every open desk and the accounts with their roles, read-only.
  Future<PeopleView> people() => client.admin.people();

  /// Sends an item to another desk; only its holding desk can.
  Future<AdminItemView> moveItem(int itemId, int deskId) =>
      client.admin.moveItem(itemId, deskId);

  Future<EvidencePacket> evidencePacket(int claimId) =>
      client.admin.evidencePacket(claimId);

  Future<List<ReportView>> openReports() => client.admin.openReports();

  /// A loss report and the items it was shown, with match notes.
  Future<ReportMatches> reportMatches(int reportId) =>
      client.admin.reportMatches(reportId);

  /// The open loss reports that may be for item [itemId].
  Future<List<ReportView>> itemReports(int itemId) =>
      client.admin.itemReports(itemId);

  Future<void> releaseClaim(
    int claimId, {
    required bool possessionProof,
    String? reason,
  }) => client.admin.release(
    claimId,
    possessionProof: possessionProof,
    reason: reason,
  );

  Future<void> rejectClaim(int claimId, {String? reason}) =>
      client.admin.reject(claimId, reason: reason);

  Future<void> allowRetry(int claimId) => client.admin.allowRetry(claimId);

  /// The item waiting for the pickup code someone shows at the counter.
  Future<PickupView?> pickup(String code) => client.admin.pickup(code);

  /// Hands over the item waiting for [code].
  Future<PickupView> handOver(String code) => client.admin.handOver(code);

  /// Counts for the caller's desk.
  Future<AdminOverview> adminOverview() => client.admin.overview();

  /// Items at the caller's desk. [filter]: "received", "check",
  /// "flagged", "disposal", or "all".
  Future<List<AdminItemView>> adminItems(String filter) =>
      client.admin.items(filter);

  Future<AdminItemView> adminItem(int itemId) => client.admin.item(itemId);

  /// Asks the owner of a loss report to come to the desk about an item it
  /// was shown and this desk holds.
  Future<ReportMatches> inviteToDesk(int reportId, int itemId) =>
      client.admin.inviteToDesk(reportId, itemId);

  /// What someone at the counter said about an item, set against the
  /// desk's record.
  Future<List<MatchNote>> checkDescription(int itemId, String text) =>
      client.admin.checkDescription(itemId, text);

  /// Hands an item to its owner at the counter, signed by the staff member.
  Future<AdminItemView> returnInPerson(
    int itemId, {
    required String ownerName,
    String? ownerContact,
    required String described,
    required bool idChecked,
  }) => client.admin.returnInPerson(
    itemId,
    ownerName: ownerName,
    ownerContact: ownerContact,
    described: described,
    idChecked: idChecked,
  );

  /// Puts an item nobody collected by its date back on the shelf.
  Future<void> putBackOnShelf(int claimId) =>
      client.admin.putBackOnShelf(claimId);

  /// Desks that think they may have the signed-in student's item.
  Future<List<DeskInviteView>> deskInvites() => client.claim.deskInvites();

  /// Searches every desk's inventory by words, then by AI for the words or
  /// a photo of one like it.
  Future<InventorySearch> searchInventory(String text, {XFile? photo}) async =>
      client.admin.searchInventory(
        text,
        photo: photo == null
            ? null
            : (await _convertPhotosToBase64([photo])).firstOrNull,
      );

  /// The sharp photos of an item, for the desk holding it.
  Future<ItemPhotos> itemPhotos(int itemId) => client.admin.itemPhotos(itemId);

  /// What a claimant sent with their claim: their own photo and their loss
  /// report's photo. For the desk holding the item.
  Future<ClaimPhotos> claimPhotos(int claimId) =>
      client.admin.claimPhotos(claimId);

  /// The photo on a loss report, for a desk it was shown an item from.
  Future<String?> reportPhoto(int reportId) =>
      client.admin.reportPhoto(reportId);

  Future<AdminItemView> setBin(int itemId, String? bin) =>
      client.admin.setBin(itemId, bin);

  /// Records a detail staff wrote down from the item itself, asked about as
  /// a [kind] question.
  Future<AdminItemView> addPrivateDetail(
    int itemId,
    String kind,
    String detail,
  ) => client.admin.addPrivateDetail(itemId, kind, detail);

  /// Records what staff found on the item about a detail the intake check
  /// could not confirm.
  Future<AdminItemView> decideDetail(
    int itemId,
    String source,
    int index, {
    required bool present,
  }) => client.admin.decideDetail(itemId, source, index, present);

  /// Runs the intake check on an item again, in the background.
  Future<void> recheckDetails(int itemId) =>
      client.admin.recheckDetails(itemId);

  Future<AdminItemView> removePrivateDetail(int itemId, int detailId) =>
      client.admin.removePrivateDetail(itemId, detailId);

  Future<void> retryPipeline(int itemId) => client.admin.retryPipeline(itemId);

  Future<void> disposeItem(int itemId, {String? note}) =>
      client.admin.disposeItem(itemId, note: note);

  Future<String> exportItemsCsv() => client.admin.exportItemsCsv();

  Future<RetentionReport> runRetention() => client.admin.runRetention();

  // ---- AI assistant access ----

  Future<AgentTokenCreated> createAgentToken(
    AgentKind kind,
    String label,
    int days,
  ) => client.agentAccess.createToken(kind, label, days);

  Future<List<AgentToken>> myAgentTokens() => client.agentAccess.myTokens();

  Future<void> revokeAgentToken(UuidValue id) =>
      client.agentAccess.revokeToken(id);

  Future<bool> isAdmin() async {
    try {
      return await client.claim.isAdmin();
    } catch (_) {
      return false;
    }
  }
}
