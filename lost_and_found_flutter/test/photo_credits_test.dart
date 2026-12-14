import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_flutter/screens/photo_credits_page.dart';

/// The app's Photo credits page and docs/PHOTO-CREDITS.md name the same
/// photos and authors, so neither can drop a credit the other still gives.
void main() {
  test('the page credits every photo docs/PHOTO-CREDITS.md does', () {
    final doc = File('../docs/PHOTO-CREDITS.md').readAsStringSync();
    final rows = RegExp(
      r'\[[^\]]+\]\(https://commons\.wikimedia\.org/wiki/File:(.+?\.jpg)\)'
      r' \| (\w+) \|',
    ).allMatches(doc);
    final documented = {
      for (final m in rows)
        '${Uri.decodeComponent(m[1]!).replaceAll('_', ' ')} by ${m[2]}',
    };
    final shown = {
      for (final (_, file, author) in PhotoCredits.photos) '$file by $author',
    };
    expect(documented, hasLength(7));
    expect(shown, documented);
  });

  test('each link is the photo\'s own page on Wikimedia Commons', () {
    final doc = File('../docs/PHOTO-CREDITS.md').readAsStringSync();
    for (final (_, file, _) in PhotoCredits.photos) {
      expect(doc, contains(PhotoCredits.pageUrl(file)), reason: file);
    }
  });
}
