import 'dart:typed_data';

import 'gemini_client.dart';

/// Agent 3, embed: turns text and photos into vectors for matching. Search
/// depends on this interface so tests can use an offline embedder.
abstract interface class Embedder {
  /// Stored with every vector; vectors from different models never meet.
  String get model;
  int get dimensions;

  /// Set [query] when embedding a search rather than an item being indexed.
  Future<List<double>> text(String text, {bool query = false});

  Future<List<double>> image(Uint8List photo);
}

class GeminiEmbedder implements Embedder {
  GeminiEmbedder(this._gemini);

  /// Pinned. Multimodal, so text and images share one vector space.
  static const modelId = 'gemini-embedding-2';
  static const size = 768;

  final GeminiClient _gemini;

  @override
  String get model => modelId;

  @override
  int get dimensions => size;

  @override
  Future<List<double>> text(String text, {bool query = false}) =>
      _gemini.embed(model: modelId, text: text, dimensions: size, query: query);

  @override
  Future<List<double>> image(Uint8List photo) =>
      _gemini.embedImage(model: modelId, image: photo, dimensions: size);
}
