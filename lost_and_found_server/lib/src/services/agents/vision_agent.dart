import 'dart:convert';
import 'package:http/http.dart' as http;
import 'agent_types.dart';

class VisionAgent {
  /// Pinned model ids. Bump deliberately: stored embeddings are only
  /// comparable with vectors from the same [embeddingModel].
  static const visionModel = 'gemini-3.7-flash';
  static const embeddingModel = 'gemini-embedding-2';
  static const embeddingDimensions = 768;

  static const _api = 'https://generativelanguage.googleapis.com/v1beta/models';

  final String apiKey;
  final http.Client _client;

  VisionAgent({required this.apiKey}) : _client = http.Client();

  /// Analyze multiple photos and extract comprehensive details
  Future<VisionAnalysis> analyzePhotos(List<String> photoBase64List) async {
    try {
      // // print('🔍 Vision Agent: Analyzing ${photoBase64List.length} photos...');

      // Photos arrive as base64 image data. URLs are refused: fetching
      // caller-supplied URLs would let anyone make the server request them.
      final imageContents = <Map<String, dynamic>>[];
      for (var data in photoBase64List) {
        if (data.startsWith('http://') || data.startsWith('https://')) {
          throw ArgumentError('Photos must be image data, not URLs');
        }
        imageContents.add({
          'inline_data': {
            'mime_type': 'image/jpeg',
            'data': data,
          },
        });
      }

      final prompt = '''
Analyze these photos of a lost item in EXTREME detail.

Extract the following information in JSON format:

{
  "itemType": "e.g., backpack, phone, laptop, water bottle",
  "brand": "visible brand/logo (e.g., Nike, Apple, etc.)",
  "color": "exact color description",
  "material": "material type (leather, plastic, fabric, etc.)",
  "uniqueFeatures": [
    "stickers, keychains, custom modifications",
    "wear patterns, scratches, dents with locations",
    "anything unique to THIS item"
  ],
  "damageMarks": [
    "damage, repairs, stains with exact locations"
  ],
  "hiddenDetails": {
    "contents": "visible items inside if open",
    "serialNumbers": "any visible codes/numbers",
    "customizations": "personalized elements"
  }
}

Be thorough. Every detail helps verify ownership.
Return ONLY valid JSON, no markdown.
''';

      final response = await _client.post(
        Uri.parse('$_api/$visionModel:generateContent'),
        headers: _headers,
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt},
                ...imageContents,
              ],
            },
          ],
          'generationConfig': {
            'responseMimeType': 'application/json',
            'temperature': 0.4,
            'maxOutputTokens': 2048,
          },
        }),
      );

      if (response.statusCode != 200) {
        // print('❌ Gemini API error: ${response.statusCode}');
        // print('Response: ${response.body}');
        throw Exception('Gemini API error: ${response.statusCode}');
      }

      final data = jsonDecode(response.body);
      final text = data['candidates'][0]['content']['parts'][0]['text'];

      // Clean JSON (remove markdown if present)
      String cleanJson = text.trim();
      if (cleanJson.startsWith('```json')) {
        cleanJson = cleanJson.substring(7);
      }
      if (cleanJson.startsWith('```')) {
        cleanJson = cleanJson.substring(3);
      }
      if (cleanJson.endsWith('```')) {
        cleanJson = cleanJson.substring(0, cleanJson.length - 3);
      }
      cleanJson = cleanJson.trim();

      // print('📊 Analysis JSON: $cleanJson');

      final analysisJson = jsonDecode(cleanJson);

      final analysis = VisionAnalysis(
        itemType: analysisJson['itemType'] ?? 'unknown',
        brand: analysisJson['brand'] ?? 'unknown',
        color: analysisJson['color'] ?? 'unknown',
        material: analysisJson['material'] ?? 'unknown',
        uniqueFeatures: List<String>.from(analysisJson['uniqueFeatures'] ?? []),
        damageMarks: List<String>.from(analysisJson['damageMarks'] ?? []),
        hiddenDetails: Map<String, dynamic>.from(
          analysisJson['hiddenDetails'] ?? {},
        ),
      );

      // print('✅ Vision analysis complete: ${analysis.itemType}');
      return analysis;
    } catch (e) {
      // print('❌ Vision analysis failed: $e');
      throw Exception('Vision analysis failed: $e');
    }
  }

  /// Generate text embedding for semantic search. Set [query] when embedding
  /// a search rather than an item being indexed.
  Future<List<double>> generateEmbedding(
    String text, {
    bool query = false,
  }) async {
    try {
      // print('🧠 Generating embedding...');

      final response = await _client.post(
        Uri.parse('$_api/$embeddingModel:embedContent'),
        headers: _headers,
        body: jsonEncode({
          'content': {
            'parts': [
              {'text': text},
            ],
          },
          'taskType': query ? 'RETRIEVAL_QUERY' : 'RETRIEVAL_DOCUMENT',
          'outputDimensionality': embeddingDimensions,
        }),
      );

      if (response.statusCode != 200) {
        // print('❌ Embedding API error: ${response.statusCode}');
        throw Exception('Embedding API error: ${response.statusCode}');
      }

      final data = jsonDecode(response.body);
      final embedding = data['embedding']['values'] as List;
      if (embedding.length != embeddingDimensions) {
        throw StateError(
          'Expected $embeddingDimensions dimensions, got ${embedding.length}',
        );
      }

      return embedding.map((v) => (v as num).toDouble()).toList();
    } catch (e) {
      // print('❌ Embedding generation failed: $e');
      throw Exception('Embedding generation failed: $e');
    }
  }

  /// Analyses [photos] and builds the search vector from the result.
  Future<(VisionAnalysis, List<double>)> analyzeForIndex(
    List<String> photos,
  ) async {
    final analysis = await analyzePhotos(photos);
    final embedding = await generateEmbedding(
      '${analysis.itemType} ${analysis.brand} ${analysis.color} '
      '${analysis.uniqueFeatures.join(' ')}',
    );
    return (analysis, embedding);
  }

  /// The key goes in a header, never the URL, so it stays out of logs.
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'x-goog-api-key': apiKey,
  };

  void dispose() {
    _client.close();
  }
}
