import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:lost_and_found_server/src/services/blur_view.dart';
import 'package:test/test.dart';

/// Blur-view's job: silhouette and colour survive, small detail does not,
/// and nothing about the original photo leaks through metadata.
void main() {
  test('the blur strength is fixed, not a setting', () {
    // Changing these should be a deliberate act, tuned against the M3
    // human blur test, so they are pinned here.
    expect(maxPublicEdge, 800);
    expect(blurRadiusFraction, 0.02);
  });

  test('downscales to at most 800px on the long edge', () {
    final out = img.decodeJpg(
      blurForPublic(_jpg(img.Image(width: 2000, height: 1000))),
    )!;
    expect(out.width, 800);
    expect(out.height, 400);
  });

  test('strips EXIF such as camera and GPS', () {
    final photo = img.Image(width: 400, height: 300);
    photo.exif.imageIfd['Make'] = 'CanonSecretCam';
    photo.exif.gpsIfd['GPSLatitudeRef'] = 'N';
    final original = _jpg(photo);
    expect(latin1.decode(original), contains('CanonSecretCam'));

    final blurred = latin1.decode(blurForPublic(original));
    expect(blurred, isNot(contains('CanonSecretCam')));
    expect(blurred, isNot(contains('Exif')));
  });

  test('erases fine detail but keeps the silhouette', () {
    // Left half: 6px bars, about the stroke width of small text or a logo
    // at 800px (1px lines are too easy: any blur removes them). Right half:
    // a large dark square on white, like the outline of a bag.
    final photo = img.Image(width: 800, height: 800);
    img.fill(photo, color: img.ColorRgb8(255, 255, 255));
    for (var x = 0; x < 400; x++) {
      if ((x ~/ 6).isEven) {
        img.drawLine(
          photo,
          x1: x,
          y1: 0,
          x2: x,
          y2: 799,
          color: img.ColorRgb8(0, 0, 0),
        );
      }
    }
    img.fillRect(
      photo,
      x1: 450,
      y1: 250,
      x2: 750,
      y2: 550,
      color: img.ColorRgb8(0, 0, 0),
    );

    final out = img.decodeJpg(blurForPublic(_jpg(photo)))!;

    final stripes = [
      for (var x = 100; x < 300; x++) out.getPixel(x, 400).luminance,
    ];
    final spread =
        stripes.reduce((a, b) => a > b ? a : b) -
        stripes.reduce((a, b) => a < b ? a : b);
    expect(spread, lessThan(40), reason: 'stripes should be a flat grey');

    expect(
      out.getPixel(600, 400).luminance,
      lessThan(60),
      reason: 'inside the square stays dark',
    );
    expect(
      out.getPixel(780, 100).luminance,
      greaterThan(200),
      reason: 'the background stays light',
    );
  });
}

Uint8List _jpg(img.Image image) => img.encodeJpg(image, quality: 95);
