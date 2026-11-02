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

/// Which Gemini models the agents use. Read from the server's passwords
/// (`config/passwords.yaml` or `SERVERPOD_PASSWORD_<name>`), so a model
/// Google retires can be replaced without a code change.
/// `dart run bin/check_gemini.dart` says whether each one is available.
class GeminiModels {
  const GeminiModels({
    this.vision = defaultVision,
    this.grade = defaultGrade,
    this.embedding = defaultEmbedding,
  });

  factory GeminiModels.from(Map<String, String> passwords) => GeminiModels(
    vision: passwords['geminiVisionModel'] ?? defaultVision,
    grade: passwords['geminiGradeModel'] ?? defaultGrade,
    embedding: passwords['geminiEmbeddingModel'] ?? defaultEmbedding,
  );

  static const defaultVision = 'gemini-3.8-flash';
  static const defaultGrade = 'gemini-3.8-flash';

  /// Multimodal, so text and images share one vector space. Changing it
  /// makes every stored vector stale until re-embedded.
  static const defaultEmbedding = 'gemini-embedding-2';

  final String vision;
  final String grade;
  final String embedding;
}

/// Tokens used by a [GeminiClient], so cost per item can be measured.
class GeminiUsage {
  int calls = 0;
  int promptTokens = 0;
  int outputTokens = 0;

  void _add(Map<String, dynamic>? metadata) {
    calls++;
    promptTokens += (metadata?['promptTokenCount'] as num?)?.toInt() ?? 0;
    outputTokens += (metadata?['candidatesTokenCount'] as num?)?.toInt() ?? 0;
  }

  @override
  String toString() =>
      '$calls calls, $promptTokens prompt + $outputTokens output tokens';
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
      if (taskType != null) 'taskType': taskType,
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
