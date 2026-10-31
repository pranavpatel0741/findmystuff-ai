import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Agent 2, blur-view. Not a model: deterministic image processing that
/// makes the one image a seeker may see (I5).
///
/// The owner recognises their item from shape and colour; nobody can read a
/// brand, count scratches or spot a sticker. These are constants on purpose:
/// there is no per-item setting an admin could lower.
const maxPublicEdge = 800;
const blurRadiusFraction = 0.02;

/// Returns a downscaled, blurred JPEG of [original] with no metadata.
///
/// Downscaling comes first so no fine detail survives anywhere in the file,
/// and the output is a fresh image, so EXIF (GPS, camera serial, time) from
/// the original cannot carry over.
Uint8List blurForPublic(Uint8List original) {
  final decoded = img.decodeImage(original);
  if (decoded == null) throw ArgumentError('Not an image');

  var image = img.bakeOrientation(decoded);
  final longEdge = math.max(image.width, image.height);
  if (longEdge > maxPublicEdge) {
    final landscape = image.width >= image.height;
    image = img.copyResize(
      image,
      width: landscape ? maxPublicEdge : null,
      height: landscape ? null : maxPublicEdge,
      interpolation: img.Interpolation.average,
    );
  }

  final radius = math.max(
    1,
    (blurRadiusFraction * math.max(image.width, image.height)).round(),
  );
  final blurred = img.gaussianBlur(image, radius: radius);

  final clean = img.Image(
    width: blurred.width,
    height: blurred.height,
    numChannels: 3,
  );
  img.compositeImage(clean, blurred);
  return img.encodeJpg(clean, quality: 80);
}
