import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'embedder.dart';
import 'eval_report.dart';
import 'gemini_client.dart';

/// Gemini's answers from one live eval run, saved so the eval can be run
/// again with no key and no network (`--record` / `--replay` on
/// `bin/eval_grade.dart` and `bin/eval_match.dart`).
///
/// Each answer is keyed by a sha256 of the whole request: model, prompt,
/// schema and input. A replay that asks anything the live run did not ask
/// (a changed prompt, rubric, case or model) finds no answer and fails,
/// rather than passing on answers to a different question.
class Recording {
  Recording({
    Map<String, Map<String, dynamic>>? answers,
    Map<String, List<double>>? vectors,
    Map<String, Object?>? about,
  }) : answers = answers ?? {},
       vectors = vectors ?? {},
       about = about ?? {};

  factory Recording.load(File file) {
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    if (json['format'] != format) {
      throw FormatException(
        '${file.path}: recording format ${json['format']}, expected $format',
      );
    }
    return Recording(
      about: (json['about'] as Map<String, dynamic>?) ?? {},
      answers: {
        for (final MapEntry(:key, :value)
            in (json['answers'] as Map<String, dynamic>? ?? {}).entries)
          key: value as Map<String, dynamic>,
      },
      vectors: {
        for (final MapEntry(:key, :value)
            in (json['vectors'] as Map<String, dynamic>? ?? {}).entries)
          key: decodeVector(value as String),
      },
    );
  }

  static const format = 1;

  /// Model answers (JSON objects) by request key.
  final Map<String, Map<String, dynamic>> answers;

  /// Embeddings by request key, at float32 precision.
  final Map<String, List<double>> vectors;

  /// What was recorded, with what, and when; also the live run's saved
  /// report, which a replay must agree with.
  final Map<String, Object?> about;

  void save(File file) {
    file.parent.createSync(recursive: true);
    // Sorted keys, so recording the same run twice gives the same file.
    final sortedAnswers = answers.keys.toList()..sort();
    final sortedVectors = vectors.keys.toList()..sort();
    file.writeAsStringSync(
      '${const JsonEncoder.withIndent(' ').convert({
        'format': format,
        'about': about,
        'answers': {for (final k in sortedAnswers) k: answers[k]},
        'vectors': {for (final k in sortedVectors) k: encodeVector(vectors[k]!)},
      })}\n',
    );
  }
}

/// sha256 of [request] as JSON with every map's keys sorted, so the key
/// depends only on what is asked.
String requestKey(Object? request) =>
    sha256.convert(utf8.encode(canonicalJson(request))).toString();

String canonicalJson(Object? value) => jsonEncode(_sorted(value));

Object? _sorted(Object? value) => switch (value) {
  final Map<dynamic, dynamic> m => {
    for (final k in m.keys.toList()..sort((a, b) => '$a'.compareTo('$b')))
      '$k': _sorted(m[k]),
  },
  final List<dynamic> l => [for (final v in l) _sorted(v)],
  _ => value,
};

/// Little-endian float32, base64: a 768-number embedding in 4 KB of text.
String encodeVector(List<double> v) {
  final bytes = ByteData(v.length * 4);
  for (final (i, x) in v.indexed) {
    bytes.setFloat32(i * 4, x, Endian.little);
  }
  return base64.encode(bytes.buffer.asUint8List());
}

List<double> decodeVector(String text) {
  final bytes = ByteData.sublistView(base64.decode(text));
  return [
    for (var i = 0; i < bytes.lengthInBytes; i += 4)
      bytes.getFloat32(i, Endian.little),
  ];
}

/// [v] as a recording stores it.
List<double> float32(List<double> v) => decodeVector(encodeVector(v));

Map<String, Object?> _modelRequest({
  required String model,
  required String system,
  required List<Map<String, dynamic>> parts,
  required Map<String, dynamic> schema,
  required double temperature,
  required ThinkingLevel? thinking,
}) => {
  'model': model,
  'system': system,
  'parts': parts,
  'schema': schema,
  'temperature': temperature,
  'thinking': thinking?.name,
};

GeminiException _notRecorded(String what, String key) => GeminiException(
  'not recorded: no answer for this $what (request ${key.substring(0, 12)}). '
  'The prompt, rubric, case or model changed since the recording; '
  're-record with a key (--record).',
);

/// Passes every call to a live model and keeps the answers in [recording].
class RecordingJsonModel implements JsonModel {
  RecordingJsonModel(this._inner, this.recording);

  final JsonModel _inner;
  final Recording recording;

  @override
  Future<Map<String, dynamic>> generateJson({
    required String model,
    required String system,
    required List<Map<String, dynamic>> parts,
    required Map<String, dynamic> schema,
    double temperature = 0.2,
    ThinkingLevel? thinking,
  }) async {
    final answer = await _inner.generateJson(
      model: model,
      system: system,
      parts: parts,
      schema: schema,
      temperature: temperature,
      thinking: thinking,
    );
    final key = requestKey(
      _modelRequest(
        model: model,
        system: system,
        parts: parts,
        schema: schema,
        temperature: temperature,
        thinking: thinking,
      ),
    );
    // A copy, so the caller changing its answer cannot change the record.
    recording.answers[key] =
        jsonDecode(jsonEncode(answer)) as Map<String, dynamic>;
    return answer;
  }
}

/// Answers from [recording] only. There is no client to fall back on, so
/// a replay cannot reach the network.
class ReplayJsonModel implements JsonModel {
  ReplayJsonModel(this.recording, {this.show});

  final Recording recording;

  /// If set, called with what the model was given and what came back, for
  /// every call (`--show`): the system prompt (printed in full the first
  /// time it appears), each text part, and the recorded answer.
  final void Function(String)? show;

  String? _lastSystem;

  /// Calls answered from the recording.
  int calls = 0;

  @override
  Future<Map<String, dynamic>> generateJson({
    required String model,
    required String system,
    required List<Map<String, dynamic>> parts,
    required Map<String, dynamic> schema,
    double temperature = 0.2,
    ThinkingLevel? thinking,
  }) async {
    final key = requestKey(
      _modelRequest(
        model: model,
        system: system,
        parts: parts,
        schema: schema,
        temperature: temperature,
        thinking: thinking,
      ),
    );
    final answer = recording.answers[key];
    if (answer == null) throw _notRecorded('model call', key);
    calls++;
    show?.call(_shown(model, key, system, parts, answer));
    return jsonDecode(jsonEncode(answer)) as Map<String, dynamic>;
  }

  String _shown(
    String model,
    String key,
    String system,
    List<Map<String, dynamic>> parts,
    Object? answer,
  ) {
    final b = StringBuffer()
      ..writeln(
        '--- model call $calls ($model, request ${key.substring(0, 12)})',
      );
    if (system == _lastSystem) {
      b.writeln('system: (the same as the call before)');
    } else {
      b.writeln('system: $system');
      _lastSystem = system;
    }
    for (final part in parts) {
      final text = part['text'];
      b.writeln(
        text is String
            ? 'given: $text'
            : 'given: (${part.keys.join(', ')}: not text, not printed)',
      );
    }
    b.write('answer: ${jsonEncode(answer)}');
    return b.toString();
  }
}

Map<String, Object?> _textRequest(
  String model,
  int dimensions,
  String text,
  bool query,
) => {
  'embed': 'text',
  'model': model,
  'dimensions': dimensions,
  'query': query,
  'text': text,
};

Map<String, Object?> _imageRequest(
  String model,
  int dimensions,
  Uint8List photo,
) => _imageDigestRequest(model, dimensions, sha256.convert(photo).toString());

Map<String, Object?> _imageDigestRequest(
  String model,
  int dimensions,
  String digest,
) => {
  'embed': 'image',
  'model': model,
  'dimensions': dimensions,
  'sha256': digest,
};

/// Passes every call to a live embedder and keeps the vectors in
/// [recording]. Returns them at the precision the recording keeps, so the
/// live run and its replay score exactly the same numbers.
class RecordingEmbedder implements Embedder {
  RecordingEmbedder(this._inner, this.recording);

  final Embedder _inner;
  final Recording recording;

  @override
  String get model => _inner.model;

  @override
  int get dimensions => _inner.dimensions;

  @override
  Future<List<double>> text(String text, {bool query = false}) async {
    final v = float32(await _inner.text(text, query: query));
    recording.vectors[requestKey(
          _textRequest(model, dimensions, text, query),
        )] =
        v;
    return v;
  }

  @override
  Future<List<double>> image(Uint8List photo) async {
    final v = float32(await _inner.image(photo));
    recording.vectors[requestKey(_imageRequest(model, dimensions, photo))] = v;
    return v;
  }
}

/// Vectors from [recording] only; no client, no network.
class ReplayEmbedder implements Embedder {
  ReplayEmbedder(
    this.recording, {
    required this.model,
    required this.dimensions,
  });

  final Recording recording;

  @override
  final String model;

  @override
  final int dimensions;

  @override
  Future<List<double>> text(String text, {bool query = false}) async {
    final key = requestKey(_textRequest(model, dimensions, text, query));
    return recording.vectors[key] ?? (throw _notRecorded('text', key));
  }

  @override
  Future<List<double>> image(Uint8List photo) async {
    final key = requestKey(_imageRequest(model, dimensions, photo));
    return recording.vectors[key] ?? (throw _notRecorded('photo', key));
  }

  /// The vector recorded for the photo whose sha256 is [digest], so a
  /// replay runs without the photo itself (photos that can't be published
  /// stay out of the repository; their digests and vectors don't).
  Future<List<double>> imageOfDigest(String digest) async {
    final key = requestKey(_imageDigestRequest(model, dimensions, digest));
    return recording.vectors[key] ?? (throw _notRecorded('photo', key));
  }
}

/// `--record <file>` and `--replay <file>`, and the other arguments in
/// order.
class EvalArgs {
  EvalArgs._(this.record, this.replay, this.rest, {this.show = false});

  factory EvalArgs.parse(List<String> args) {
    File? record, replay;
    var show = false;
    final rest = <String>[];
    for (var i = 0; i < args.length; i++) {
      final a = args[i];
      if (a == '--show') {
        show = true;
      } else if (a == '--record' || a == '--replay') {
        if (i + 1 >= args.length) {
          throw FormatException('$a needs a file');
        }
        final file = File(args[++i]);
        if (a == '--record') {
          record = file;
        } else {
          replay = file;
        }
      } else {
        rest.add(a);
      }
    }
    if (record != null && replay != null) {
      throw const FormatException('--record and --replay together');
    }
    if (show && replay == null) {
      throw const FormatException('--show needs --replay');
    }
    return EvalArgs._(record, replay, rest, show: show);
  }

  final File? record;
  final File? replay;
  final List<String> rest;

  /// `--show`: print what the model was given and what came back.
  final bool show;
}

/// Prints [replayed]'s counts and whether they match the live run that
/// [recording] (read from [file]) was made in. Returns whether they differ.
bool replayDiffers(
  EvalReport replayed,
  Recording recording,
  File file, {
  required IOSink out,
}) {
  for (final MapEntry(:key, :value) in replayed.skills.entries) {
    out.writeln('  $key: ${value.passed}/${value.total}');
  }
  final livePath = recording.about['liveReport'] as String?;
  if (livePath == null || !File(livePath).existsSync()) {
    out.writeln(
      'REPLAY FAILED: the live run\'s report (${livePath ?? 'not named'}) '
      'is missing, so there is nothing to compare with.',
    );
    return true;
  }
  final live = EvalReport.fromJson(
    jsonDecode(File(livePath).readAsStringSync()) as Map<String, dynamic>,
  );
  final differences = replayed.differencesFrom(live);
  out.writeln(
    'Replayed ${file.path} (recorded ${recording.about['recordedAt']} with '
    '${live.model}): ${differences.isEmpty ? 'the same as' : 'DIFFERENT from'} '
    'the live run in $livePath, case by case.',
  );
  for (final d in differences) {
    out.writeln('  DIFFERS $d');
  }
  return differences.isNotEmpty;
}
