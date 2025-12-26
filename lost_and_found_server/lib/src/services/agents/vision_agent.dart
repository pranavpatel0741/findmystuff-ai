import 'dart:convert';
import 'package:http/http.dart' as http;
import 'agent_types.dart';

class VisionAgent {
  final String apiKey;
  final http.Client _client;

  VisionAgent({required this.apiKey}) : _client = http.Client();

  /// Analyze multiple photos and extract comprehensive details
  Future<VisionAnalysis> analyzePhotos(List<String> photoBase64List) async {
    try {
      // // print('🔍 Vision Agent: Analyzing ${photoBase64List.length} photos...');

      // Build image content for Gemini (handle URLs and base64)
      final imageContents = <Map<String, dynamic>>[];
      for (var data in photoBase64List) {
        if (data.startsWith('http://') || data.startsWith('https://')) {
          // It's a URL - download and convert to base64
          // print('📥 Downloading image from URL...');
          final response = await _client.get(Uri.parse(data));
          if (response.statusCode == 200) {
            final base64Image = base64Encode(response.bodyBytes);
            // print('✅ Image downloaded (${response.bodyBytes.length} bytes)');
            imageContents.add({
              'inline_data': {
                'mime_type': 'image/jpeg',
                'data': base64Image,
              },
            });
          } else {
            throw Exception('Failed to download image: ${response.statusCode}');
          }
        } else {
          // It's already base64
          imageContents.add({
            'inline_data': {
              'mime_type': 'image/jpeg',
              'data': data,
            },
          });
        }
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
        Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash-exp:generateContent?key=$apiKey',
        ),
        headers: {'Content-Type': 'application/json'},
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

  /// Generate text embedding for semantic search
  Future<List<double>> generateEmbedding(String text) async {
    try {
      // print('🧠 Generating embedding...');

      final response = await _client.post(
        Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/text-embedding-004:embedContent?key=$apiKey',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'content': {
            'parts': [
              {'text': text},
            ],
          },
          'taskType': 'RETRIEVAL_DOCUMENT',
        }),
      );

      if (response.statusCode != 200) {
        // print('❌ Embedding API error: ${response.statusCode}');
        throw Exception('Embedding API error: ${response.statusCode}');
      }

      final data = jsonDecode(response.body);
      final embedding = data['embedding']['values'] as List;
      // print('✅ Embedding generated: ${embedding.length} dimensions');

      return embedding.map((v) => (v as num).toDouble()).toList();
    } catch (e) {
      // print('❌ Embedding generation failed: $e');
      throw Exception('Embedding generation failed: $e');
    }
  }

  void dispose() {
    _client.close();
  }
}
