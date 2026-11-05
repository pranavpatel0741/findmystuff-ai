import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:lost_and_found_client/lost_and_found_client.dart';

import '../main.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  /// Helper: Compress and convert photos to base64
  Future<List<String>> _convertPhotosToBase64(List<XFile> photos) async {
    List<String> photoBase64List = [];
    for (var i = 0; i < photos.length; i++) {
      print('📷 Compressing photo ${i + 1}/${photos.length}...');
      final bytes = await photos[i].readAsBytes();

      // Decode image
      img.Image? image = img.decodeImage(bytes);
      if (image == null) {
        print('❌ Failed to decode image ${i + 1}');
        continue;
      }

      // Resize if too large (max 1024px on longest side)
      if (image.width > 1024 || image.height > 1024) {
        image = img.copyResize(
          image,
          width: image.width > image.height ? 1024 : null,
          height: image.height > image.width ? 1024 : null,
        );
      }

      // Compress to JPEG with 85% quality
      final compressedBytes = img.encodeJpg(image, quality: 85);
      final base64Image = base64Encode(compressedBytes);
      photoBase64List.add(base64Image);

      print(
        '✅ Photo ${i + 1}: ${(bytes.length / 1024 / 1024).toStringAsFixed(2)} MB → ${(compressedBytes.length / 1024 / 1024).toStringAsFixed(2)} MB',
      );
    }
    return photoBase64List;
  }

  /// Hand in a FOUND item: photos, a category, one-tap flags and where it
  /// was found. Returns the receipt number; vision runs on the server
  /// afterwards.
  Future<int> submitFoundItem({
    required List<XFile> photos,
    required String category,
    required List<IntakeFlag> flags,
    required String location,
    required Duration timeTaken,
    XFile? contentsPhoto,
    String? finderNote,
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
    final smaller = img.copyResize(
      image,
      width: image.width >= image.height ? 2048 : null,
      height: image.height > image.width ? 2048 : null,
    )..exif = image.exif;
    return base64Encode(img.encodeJpg(smaller, quality: 85));
  }

  Future<List<ClaimView>> myClaims() => client.claim.myClaims();

  /// The questions of a claim still waiting for answers.
  Future<ChallengeView> myChallenge(int claimId) =>
      client.claim.myChallenge(claimId);

  // ---- Staff (admin scope only) ----

  Future<List<ClaimQueueEntry>> claimQueue() => client.admin.claimQueue();

  Future<EvidencePacket> evidencePacket(int claimId) =>
      client.admin.evidencePacket(claimId);

  Future<List<ReportView>> openReports() => client.admin.openReports();

  /// A loss report and the items it was shown, with match notes.
  Future<ReportMatches> reportMatches(int reportId) =>
      client.admin.reportMatches(reportId);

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

  Future<AdminOverview> adminOverview() => client.admin.overview();

  /// [filter]: "received", "flagged", "disposal", or "all".
  Future<List<AdminItemView>> adminItems(String filter) =>
      client.admin.items(filter);

  Future<AdminItemView> adminItem(int itemId) => client.admin.item(itemId);

  Future<AdminItemView> setBin(int itemId, String? bin) =>
      client.admin.setBin(itemId, bin);

  /// Records a detail staff wrote down from the item itself, asked about as
  /// a [kind] question.
  Future<AdminItemView> addPrivateDetail(
    int itemId,
    String kind,
    String detail,
  ) => client.admin.addPrivateDetail(itemId, kind, detail);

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

  Future<Map<String, dynamic>> createClaim({
    required int itemId,
    required String notes,
    List<XFile>? photos,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    return {
      'success': true,
      'claimId': DateTime.now().millisecondsSinceEpoch,
      'message': 'Claim submitted',
    };
  }

  /// Other users' reports come back as summaries: type, category, status
  /// and date only.
  Future<List<Map<String, dynamic>>> getMyReports() async {
    await Future.delayed(const Duration(seconds: 1));
    return List.generate(
      3,
      (index) => {
        'id': index,
        'type': index % 2 == 0 ? 'lost' : 'found',
        'title': index % 2 == 0 ? 'My Lost Item' : 'My Found Item',
        'category': 'Electronics',
        'location': 'Library',
        'date': DateTime.now()
            .subtract(Duration(days: index))
            .toIso8601String(),
        'photoUrl': null,
        'status': ['active', 'claimed', 'matched'][index % 3],
        'description': 'Item description',
      },
    );
  }

  Future<Map<String, dynamic>> getItemDetails(int itemId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return {
      'id': itemId,
      'title': 'Sample Item',
      'category': 'Electronics',
      'description': 'Detailed description',
      'location': 'Library - 2nd Floor',
      'date': DateTime.now()
          .subtract(const Duration(days: 2))
          .toIso8601String(),
      'photoUrls': [],
      'status': 'active',
      'contactInfo': 'Contact via app',
    };
  }
}
