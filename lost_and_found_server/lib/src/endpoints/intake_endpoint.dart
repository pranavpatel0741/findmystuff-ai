import 'dart:convert';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../seal/seal.dart';
import '../services/intake_vision_call.dart';

/// Finder intake: photos, a category tap, one-tap flags and where it was
/// found. The location is the only typed field, and the finder gets back a
/// receipt number and nothing else. Vision, blur and publication run
/// afterwards in the background (IntakeVisionCall), so the finder never
/// waits for them; until then the item is `received` and invisible to
/// others.
class IntakeEndpoint extends Endpoint {
  static const minPhotos = 3;
  static const maxPhotos = 5;
  static const maxPhotoBytes = 4 * 1024 * 1024;
  static const maxLocationLength = 200;

  @override
  bool get requireLogin => true;

  Future<int> submitFound(
    Session session, {
    required List<String> photos,
    required String category,
    required List<IntakeFlag> flags,
    required String location,
    int? intakeMillis,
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
    if (category.trim().isEmpty) {
      throw IntakeRejected(reason: 'Pick what kind of item it is.');
    }

    final images = [for (final photo in photos) _image(photo)];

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
        );

    await session.serverpod.futureCallWithDelay(
      IntakeVisionCall.callName,
      IntakeJob(itemId: item.id!, category: item.category, attempt: 0),
      Duration.zero,
    );
    return item.id!;
  }

  /// Decodes one photo and checks it really is a JPEG or PNG.
  static Uint8List _image(String base64Photo) {
    final Uint8List bytes;
    try {
      bytes = base64Decode(base64Photo);
    } on FormatException {
      throw IntakeRejected(reason: 'One of the photos could not be read.');
    }
    if (bytes.length > maxPhotoBytes) {
      throw IntakeRejected(reason: 'One of the photos is too large.');
    }
    final jpeg =
        bytes.length > 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF;
    final png =
        bytes.length > 4 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47;
    if (!jpeg && !png) {
      throw IntakeRejected(reason: 'One of the photos is not an image.');
    }
    return bytes;
  }
}
