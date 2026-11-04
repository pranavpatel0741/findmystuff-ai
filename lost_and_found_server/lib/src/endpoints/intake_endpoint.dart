import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../seal/seal.dart';
import '../services/categories.dart';
import '../services/intake_vision_call.dart';
import '../services/photo.dart';
import '../services/agent_access.dart';

/// Finder intake: photos, a category tap, one-tap flags and where it was
/// found. The location is the only typed field, and the finder gets back a
/// receipt number and nothing else. Vision, blur and publication run
/// afterwards in the background (IntakeVisionCall), so the finder never
/// waits for them; until then the item is `received` and invisible to
/// others.
class IntakeEndpoint extends Endpoint {
  static const minPhotos = 3;
  static const maxPhotos = 5;
  static const maxLocationLength = 200;
  static const maxNoteLength = 500;

  @override
  bool get requireLogin => true;

  /// People signed in to the app only; agent tokens are turned away.
  @override
  Set<Scope> get requiredScopes => {AgentAccess.person};

  Future<int> submitFound(
    Session session, {
    required List<String> photos,
    required String category,
    required List<IntakeFlag> flags,
    required String location,
    int? intakeMillis,
    String? contentsPhoto,
    // Optional: what the photos can't show. Sealed; only staff see it.
    String? finderNote,
  }) async {
    if (photos.length < minPhotos || photos.length > maxPhotos) {
      throw IntakeRejected(reason: 'Add $minPhotos to $maxPhotos photos.');
    }
    final place = location.trim();
    if (place.isEmpty) {
      throw IntakeRejected(reason: 'Add where you found it.');
    }
    if (place.length > maxLocationLength) {
      throw IntakeRejected(reason: 'Keep the location short.');
    }
    final note = finderNote?.trim();
    if (note != null && note.length > maxNoteLength) {
      throw IntakeRejected(reason: 'Keep the note shorter.');
    }
    // Only the listed categories: each has its intake-vision skill.
    if (!foundCategories.contains(category.trim())) {
      throw IntakeRejected(reason: 'Pick what kind of item it is.');
    }

    final images = [for (final photo in photos) _image(photo)];
    // A photo of what is inside: never published, and the source of the
    // hardest question to fake.
    final contents = contentsPhoto == null ? null : _image(contentsPhoto);

    final item = await ScopedSession(session, scope: SessionScope.claimant)
        .insertOwnItem(
          Item(
            type: ItemType.found,
            title: category.trim(),
            description: '',
            category: category.trim(),
            location: place,
            dateLostFound: DateTime.now().toUtc(),
            status: ItemStatus.received,
            flags: flags.toSet().toList(),
            intakeMillis: intakeMillis,
          ),
          sharpImages: images,
          contentsImage: contents,
          finderNote: note == null || note.isEmpty ? null : note,
        );

    await session.serverpod.futureCallWithDelay(
      IntakeVisionCall.callName,
      IntakeJob(
        itemId: item.id!,
        category: item.category,
        location: item.location,
        attempt: 0,
      ),
      Duration.zero,
    );
    return item.id!;
  }

  static Uint8List _image(String base64Photo) {
    try {
      return decodePhoto(base64Photo);
    } on PhotoProblem catch (p) {
      throw IntakeRejected(reason: p.reason);
    }
  }
}
