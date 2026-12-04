import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:lost_and_found_flutter/services/api_service.dart';

void main() {
  (int, int) size(int width, int height, int longest) {
    final fitted = fitWithin(img.Image(width: width, height: height), longest);
    return (fitted.width, fitted.height);
  }

  test('a square photo is shrunk too', () {
    expect(size(2000, 2000, 1024), (1024, 1024));
  });

  test('the longest side is the one shrunk, keeping the shape', () {
    expect(size(3000, 1500, 1024), (1024, 512));
    expect(size(1500, 3000, 1024), (512, 1024));
  });

  test('a photo that fits is left as it is', () {
    expect(size(800, 600, 1024), (800, 600));
    expect(size(1024, 1024, 1024), (1024, 1024));
  });
}
