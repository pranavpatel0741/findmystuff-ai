import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:lost_and_found_server/src/services/photo.dart';
import 'package:test/test.dart';

/// A real JPEG whose header says it is [width] by [height]. Only the
/// header changes, so the file stays tiny, as a decompression bomb's would.
Uint8List jpegClaiming(int width, int height) {
  final jpeg = Uint8List.fromList(
    img.encodeJpg(img.Image(width: 8, height: 8)),
  );
  for (var i = 0; i < jpeg.length - 8; i++) {
    // The baseline frame header: marker, length, precision, height, width.
    if (jpeg[i] == 0xFF && jpeg[i + 1] == 0xC0) {
      ByteData.sublistView(jpeg)
        ..setUint16(i + 5, height)
        ..setUint16(i + 7, width);
      return jpeg;
    }
  }
  throw StateError('no frame header');
}

void main() {
  test('a phone-sized photo is taken', () {
    final photo = base64Encode(img.encodeJpg(img.Image(width: 64, height: 48)));
    expect(decodePhoto(photo), isNotEmpty);
    // 48 megapixels, as a phone camera takes, fits.
    expect(decodePhoto(base64Encode(jpegClaiming(8000, 6000))), isNotEmpty);
  });

  test('a small file that would decode to too many pixels is refused', () {
    expect(
      () => decodePhoto(base64Encode(jpegClaiming(9000, 9000))),
      throwsA(
        isA<PhotoProblem>().having(
          (p) => p.reason,
          'reason',
          'One of the photos has too many pixels.',
        ),
      ),
    );
  });

  test('something that is not a JPEG or PNG is refused', () {
    expect(
      () => decodePhoto(base64Encode(utf8.encode('GIF89a not this'))),
      throwsA(isA<PhotoProblem>()),
    );
  });
}
