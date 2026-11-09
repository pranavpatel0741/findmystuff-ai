import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../seal/seal.dart';
import '../services/categories.dart';
import '../services/intake_vision_call.dart';
import '../services/photo.dart';
import '../services/agent_access.dart';

/// Desk intake: someone brings a found item to a lost-and-found desk, and
/// staff there log it with photos, a category tap, one-tap flags and where
/// it was found, plus anything the finder told them. The desk then holds
/// the item. Vision, blur and publication run afterwards in the background
/// (IntakeVisionCall), so the desk never waits for them; until then the
/// item is `received` and invisible to seekers.
class IntakeEndpoint extends Endpoint {
  static const minPhotos = 3;
  static const maxPhotos = 5;
  static const maxLocationLength = 200;
  static const maxNoteLength = 500;
  static const maxEmailLength = 200;

  @override
  bool get requireLogin => true;

  /// Desk staff signed in to the app only; agent tokens are turned away.
  @override
  Set<Scope> get requiredScopes => {Scope.admin, AgentAccess.person};

  Future<int> submitFound(
    Session session, {
    required List<String> photos,
    required String category,
    required List<IntakeFlag> flags,
    required String location,
    int? intakeMillis,
    String? contentsPhoto,
    // Optional: what the finder told the desk that the photos can't show.
    // Sealed; only staff see it.
    String? finderNote,
    // Optional: the finder's email. Sealed; that account can't claim it.
    String? finderEmail,
  }) async {
    if (photos.length < minPhotos || photos.length > maxPhotos) {
      throw IntakeRejected(reason: 'Add $minPhotos to $maxPhotos photos.');
    }
    final place = location.trim();
    if (place.isEmpty) {
      throw IntakeRejected(reason: 'Add where it was found.');
    }
    if (place.length > maxLocationLength) {
      throw IntakeRejected(reason: 'Keep the location short.');
    }
    final note = finderNote?.trim();
    if (note != null && note.length > maxNoteLength) {
      throw IntakeRejected(reason: 'Keep the note shorter.');
    }
    final email = finderEmail?.trim();
    if (email != null &&
        email.isNotEmpty &&
        (email.length > maxEmailLength ||
            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email))) {
      throw IntakeRejected(reason: 'Check the finder’s email.');
    }
    // Only the listed categories: each has its intake-vision skill.
    if (!foundCategories.contains(category.trim())) {
      throw IntakeRejected(reason: 'Pick what kind of item it is.');
    }

    final images = [for (final photo in photos) _image(photo)];
    // A photo of what is inside: never published, and the source of the
    // hardest question to fake.
    final contents = contentsPhoto == null ? null : _image(contentsPhoto);

    final item = await ScopedSession(session, scope: SessionScope.admin)
        .logFoundItem(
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
          finderEmail: email == null || email.isEmpty ? null : email,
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
