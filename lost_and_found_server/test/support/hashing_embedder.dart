import 'dart:math' as math;
import 'dart:typed_data';

import 'package:lost_and_found_server/src/services/agents/embedder.dart';

/// An offline stand-in for Gemini: hashes words and word pairs into a fixed
/// number of buckets. Similar descriptions share words, so they land close
/// together, which is enough to test the matching mechanism without
/// network calls or credits. It says nothing about where the real floor
/// should be; bin/eval_match.dart does that with Gemini.
class HashingEmbedder implements Embedder {
  HashingEmbedder({this.dimensions = 256});

  @override
  final int dimensions;

  @override
  String get model => 'hashing-test';

  @override
  Future<List<double>> text(String text, {bool query = false}) async {
    final words = text
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((w) => w.length > 1)
        .toList();
    final v = List<double>.filled(dimensions, 0);
    for (var i = 0; i < words.length; i++) {
      v[_bucket(words[i])] += 1;
      if (i + 1 < words.length) {
        v[_bucket('${words[i]} ${words[i + 1]}')] += 0.5;
      }
    }
    final norm = math.sqrt(v.fold(0.0, (s, x) => s + x * x));
    return norm == 0 ? v : [for (final x in v) x / norm];
  }

  @override
  Future<List<double>> image(Uint8List photo) async {
    // Colour of the first pixel bytes, enough to tell test photos apart.
    final v = List<double>.filled(dimensions, 0);
    for (var i = 0; i < photo.length; i++) {
      v[photo[i] % dimensions] += 1;
    }
    final norm = math.sqrt(v.fold(0.0, (s, x) => s + x * x));
    return norm == 0 ? v : [for (final x in v) x / norm];
  }

  int _bucket(String s) {
    // FNV-1a, so buckets are stable across runs.
    var h = 0x811c9dc5;
    for (final c in s.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0xffffffff;
    }
    return h % dimensions;
  }
}
