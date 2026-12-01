import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// A model that answers with JSON shaped by a schema. Agents depend on this,
/// not on Gemini, so tests can hand them a fake.
abstract interface class JsonModel {
  Future<Map<String, dynamic>> generateJson({
    required String model,
    required String system,
    required List<Map<String, dynamic>> parts,
    required Map<String, dynamic> schema,
    double temperature,
    ThinkingLevel? thinking,
  });
}

/// A failed Gemini call. [statusCode] is the HTTP status, or null when the
/// response arrived but was not usable.
class GeminiException implements Exception {
  GeminiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() =>
      'GeminiException(${statusCode ?? 'bad response'}): $message';
}

/// How much detail Gemini sees in a photo, and what it bills for it: about
/// 270, 540 or 1070 prompt tokens a photo, whatever its pixel size (measured
/// with `countTokens` on Gemini 3 models, Nov 2026).
enum MediaResolution {
  low('MEDIA_RESOLUTION_LOW'),
  medium('MEDIA_RESOLUTION_MEDIUM'),
  high('MEDIA_RESOLUTION_HIGH');

  const MediaResolution(this.apiValue);

  final String apiValue;
}

/// [photo] as a request part, seen at [resolution].
Map<String, dynamic> imagePart(Uint8List photo, MediaResolution resolution) => {
  'inline_data': {
    'mime_type': photo.length > 1 && photo[0] == 0x89 && photo[1] == 0x50
        ? 'image/png'
        : 'image/jpeg',
    'data': base64Encode(photo),
  },
  'media_resolution': {'level': resolution.apiValue},
};

/// How long a Gemini 3 model may think before it answers. Thinking is billed
/// at the output price. Left unset, gemini-3.8-flash thinks on every call
/// (about 1,000 tokens for an item's photos, more than the photos cost);
/// the flash-lite models don't. Not every model takes every level:
/// gemini-3.8-flash refuses `minimal`.
enum ThinkingLevel { minimal, low, medium, high }

/// Which Gemini models the agents use. Read from the server's passwords
/// (`config/passwords.yaml` or `SERVERPOD_PASSWORD_<name>`), so a model
/// Google retires can be replaced without a code change.
/// `dart run bin/check_gemini.dart` says whether each one is available.
/// The Gemini API key from the server's passwords (`geminiApiKey`, or
/// `GEMINI_API_KEY`), or null when none is set: the AI steps then wait for
/// one, or say they aren't available.
String? geminiKeyFrom(Map<String, String> passwords) {
  final key = passwords['geminiApiKey'] ?? passwords['GEMINI_API_KEY'];
  return key == null || key.isEmpty ? null : key;
}

class GeminiModels {
  const GeminiModels({
    this.vision = defaultVision,
    this.grade = defaultGrade,
    this.embedding = defaultEmbedding,
    this.visionResolution = defaultVisionResolution,
    this.visionThinking = defaultVisionThinking,
  });

  factory GeminiModels.from(Map<String, String> passwords) => GeminiModels(
    vision: passwords['geminiVisionModel'] ?? defaultVision,
    grade: passwords['geminiGradeModel'] ?? defaultGrade,
    embedding: passwords['geminiEmbeddingModel'] ?? defaultEmbedding,
    visionResolution:
        MediaResolution.values
            .asNameMap()[passwords['geminiVisionResolution']] ??
        defaultVisionResolution,
    visionThinking:
        ThinkingLevel.values.asNameMap()[passwords['geminiVisionThinking']] ??
        defaultVisionThinking,
  );

  static const defaultVision = 'gemini-3.8-flash';

  /// Same 22/22 on the grade eval as gemini-3.8-flash at about a third of
  /// the price, and it doesn't spend tokens thinking by default.
  static const defaultGrade = 'gemini-3.1-flash-lite';

  /// Multimodal, so text and images share one vector space. Changing it
  /// makes every stored vector stale until re-embedded.
  static const defaultEmbedding = 'gemini-embedding-2';

  static const defaultVisionResolution = MediaResolution.medium;
  static const defaultVisionThinking = ThinkingLevel.low;

  final String vision;
  final String grade;
  final String embedding;

  /// Detail intake-vision sees in each of the finder's photos.
  final MediaResolution visionResolution;

  /// How long intake-vision may think about them.
  final ThinkingLevel visionThinking;
}

/// Tokens used by a [GeminiClient], so cost per item can be measured.
class GeminiUsage {
  int calls = 0;
  int promptTokens = 0;
  int outputTokens = 0;

  /// Billed at the output price, though not part of the answer.
  int thoughtTokens = 0;

  void _add(Map<String, dynamic>? metadata) {
    int count(String name) => (metadata?[name] as num?)?.toInt() ?? 0;
    calls++;
    promptTokens += count('promptTokenCount');
    outputTokens += count('candidatesTokenCount');
    thoughtTokens += count('thoughtsTokenCount');
  }

  @override
  String toString() =>
      '$calls calls, $promptTokens prompt + $outputTokens output + '
      '$thoughtTokens thinking tokens';
}

/// A model Gemini offers, and what it can do.
class GeminiModelInfo {
  GeminiModelInfo(this.id, this.methods);

  /// Without the `models/` prefix, as the agents name it.
  final String id;
  final Set<String> methods;
}

/// The one place the server talks to Gemini.
class GeminiClient implements JsonModel {
  GeminiClient({
    required String apiKey,
    http.Client? httpClient,
    this.retryDelays = const [Duration(seconds: 1), Duration(seconds: 4)],
  }) : _apiKey = apiKey,
       _http = httpClient ?? http.Client();

  static const _api = 'https://generativelanguage.googleapis.com/v1beta/models';

  final String _apiKey;
  final http.Client _http;

  /// Waits between attempts. Only rate limits, server errors and no answer
  /// at all are retried; a billing or request error will not fix itself.
  final List<Duration> retryDelays;

  /// How long one request may take before it counts as no answer.
  static const requestTimeout = Duration(seconds: 60);

  /// Tokens used by [generateJson] calls so far.
  final usage = GeminiUsage();

  @override
  Future<Map<String, dynamic>> generateJson({
    required String model,
    required String system,
    required List<Map<String, dynamic>> parts,
    required Map<String, dynamic> schema,
    double temperature = 0.2,
    ThinkingLevel? thinking,
  }) async {
    final body = await _post('$model:generateContent', {
      'systemInstruction': {
        'parts': [
          {'text': system},
        ],
      },
      'contents': [
        {'role': 'user', 'parts': parts},
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
        'responseSchema': schema,
        'temperature': temperature,
        if (thinking != null)
          'thinkingConfig': {'thinkingLevel': thinking.name},
      },
    });
    usage._add(body['usageMetadata'] as Map<String, dynamic>?);
    try {
      final text = body['candidates'][0]['content']['parts'][0]['text'];
      return jsonDecode(text as String) as Map<String, dynamic>;
    } catch (e) {
      throw GeminiException('Response was not the expected JSON: $e');
    }
  }

  /// Every model this key can use.
  Future<List<GeminiModelInfo>> listModels() async {
    final response = await _http
        .get(
          Uri.parse('$_api?pageSize=1000'),
          headers: {'x-goog-api-key': _apiKey},
        )
        .timeout(requestTimeout);
    if (response.statusCode != 200) {
      throw GeminiException(
        _errorMessage(response.body),
        statusCode: response.statusCode,
      );
    }
    return [
      for (final m in (jsonDecode(response.body)['models'] as List? ?? []))
        GeminiModelInfo(
          '${m['name']}'.replaceFirst('models/', ''),
          {
            for (final x in (m['supportedGenerationMethods'] as List? ?? []))
              '$x',
          },
        ),
    ];
  }

  /// Embeds [text] with [model] at [dimensions].
  Future<List<double>> embed({
    required String model,
    required String text,
    required int dimensions,
    bool query = false,
  }) => _embed(
    model,
    {'text': text},
    dimensions,
    query ? 'RETRIEVAL_QUERY' : 'RETRIEVAL_DOCUMENT',
  );

  /// Embeds a photo with a multimodal [model] at [dimensions].
  Future<List<double>> embedImage({
    required String model,
    required Uint8List image,
    required int dimensions,
  }) => _embed(
    model,
    {
      'inline_data': {
        'mime_type': image.length > 1 && image[0] == 0x89
            ? 'image/png'
            : 'image/jpeg',
        'data': base64Encode(image),
      },
    },
    dimensions,
    null,
  );

  Future<List<double>> _embed(
    String model,
    Map<String, dynamic> part,
    int dimensions,
    String? taskType,
  ) async {
    final body = await _post('$model:embedContent', {
      'content': {
        'parts': [part],
      },
      'taskType': ?taskType,
      'outputDimensionality': dimensions,
    });
    final values = (body['embedding']?['values'] as List?)
        ?.map((v) => (v as num).toDouble())
        .toList();
    if (values == null || values.length != dimensions) {
      throw GeminiException(
        'Expected $dimensions dimensions, got ${values?.length}',
      );
    }
    return values;
  }

  Future<Map<String, dynamic>> _post(
    String method,
    Map<String, dynamic> request,
  ) async {
    for (var attempt = 0; ; attempt++) {
      final http.Response response;
      try {
        response = await _http
            .post(
              Uri.parse('$_api/$method'),
              // The key goes in a header, never the URL, so it stays out of
              // logs.
              headers: {
                'Content-Type': 'application/json',
                'x-goog-api-key': _apiKey,
              },
              body: jsonEncode(request),
            )
            .timeout(requestTimeout);
      } on Exception catch (e) {
        // Offline, DNS or a timeout: no answer at all, retried like a 5xx.
        if (attempt >= retryDelays.length) {
          throw GeminiException('No response: ${e.runtimeType}');
        }
        await Future<void>.delayed(retryDelays[attempt]);
        continue;
      }
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      final retryable =
          response.statusCode == 429 || response.statusCode >= 500;
      if (!retryable || attempt >= retryDelays.length) {
        throw GeminiException(
          _errorMessage(response.body),
          statusCode: response.statusCode,
        );
      }
      await Future<void>.delayed(retryDelays[attempt]);
    }
  }

  static String _errorMessage(String body) {
    try {
      return (jsonDecode(body)['error']['message'] as String?) ?? body;
    } catch (_) {
      return body.length > 200 ? body.substring(0, 200) : body;
    }
  }

  void close() => _http.close();
}
