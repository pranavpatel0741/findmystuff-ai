import 'dart:convert';
import 'dart:typed_data';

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
