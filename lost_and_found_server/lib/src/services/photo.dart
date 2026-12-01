import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Why an uploaded photo was refused.
class PhotoProblem implements Exception {
  PhotoProblem(this.reason);
  final String reason;
}

const maxPhotoBytes = 4 * 1024 * 1024;

/// The most pixels a photo may have: a 48-megapixel phone camera fits.
/// Past it, decoding one could take gigabytes, whatever its file size.
const maxPhotoPixels = 50 * 1000 * 1000;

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
  if (_pixels(bytes, jpeg: jpeg) case final pixels?
      when pixels > maxPhotoPixels) {
    throw PhotoProblem('One of the photos has too many pixels.');
  }
  return bytes;
}

/// Width times height from [bytes]' header, without decoding the image, or
/// null when the header can't be read: the later steps that decode it
/// refuse those, and the image library refuses anything over 256 million.
int? _pixels(Uint8List bytes, {required bool jpeg}) {
  try {
    final decoder = jpeg ? img.JpegDecoder() : img.PngDecoder();
    final info = decoder.startDecode(bytes);
    return info == null ? null : info.width * info.height;
  } catch (_) {
    return null;
  }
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
