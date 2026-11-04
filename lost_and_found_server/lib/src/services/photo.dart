import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Why an uploaded photo was refused.
class PhotoProblem implements Exception {
  PhotoProblem(this.reason);
  final String reason;
}

const maxPhotoBytes = 4 * 1024 * 1024;

/// Decodes one base64 photo and checks it really is a JPEG or PNG.
Uint8List decodePhoto(String base64Photo) {
  final Uint8List bytes;
  try {
    bytes = base64Decode(base64Photo);
  } on FormatException {
    throw PhotoProblem('One of the photos could not be read.');
  }
  if (bytes.length > maxPhotoBytes) {
    throw PhotoProblem('One of the photos is too large.');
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
  if (!jpeg && !png) throw PhotoProblem('One of the photos is not an image.');
  return bytes;
}

/// When [photo]'s own data (EXIF) says it was taken, or null. Whatever the
/// camera wrote, or anyone who edited the file: a hint for staff, never
/// proof. A camera clock has no time zone, so it is kept as written.
DateTime? photoTakenAt(Uint8List photo) {
  try {
    final exif = img.decodeJpgExif(photo);
    if (exif == null) return null;
    final raw = exif.exifIfd[0x9003] ?? exif.imageIfd[0x0132];
    final m = RegExp(
      r'^(\d{4}):(\d{2}):(\d{2}) (\d{2}):(\d{2}):(\d{2})',
    ).firstMatch('${raw ?? ''}'.trim());
    if (m == null) return null;
    final [year, month, day, hour, minute, second] = [
      for (var i = 1; i <= 6; i++) int.parse(m[i]!),
    ];
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    return DateTime.utc(year, month, day, hour, minute, second);
  } catch (_) {
    return null;
  }
}
