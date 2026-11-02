// Checks that the Gemini key works and every configured model exists,
// before a demo or a deploy rather than during one.
//
//   dart run bin/check_gemini.dart
//
// The key and model names come from GEMINI_API_KEY / GEMINI_VISION_MODEL /
// GEMINI_GRADE_MODEL / GEMINI_EMBEDDING_MODEL / GEMINI_VISION_RESOLUTION, or
// else from the development section of config/passwords.yaml (geminiApiKey,
// geminiVisionModel, ...).
// Exits non-zero if anything the server needs does not work.

import 'dart:io';

import 'package:lost_and_found_server/src/services/agents/gemini_client.dart';
import 'package:yaml/yaml.dart';

Future<void> main() async {
  final passwords = _passwords();
  String? setting(String env, String password) =>
      Platform.environment[env] ?? passwords[password];

  final key = setting('GEMINI_API_KEY', 'geminiApiKey');
  if (key == null || key.isEmpty) {
    stderr.writeln(
      'No Gemini key: set GEMINI_API_KEY or geminiApiKey in '
      'config/passwords.yaml.',
    );
    exit(64);
  }
  final settings = {
    for (final (env, name) in const [
      ('GEMINI_VISION_MODEL', 'geminiVisionModel'),
      ('GEMINI_GRADE_MODEL', 'geminiGradeModel'),
      ('GEMINI_EMBEDDING_MODEL', 'geminiEmbeddingModel'),
      ('GEMINI_VISION_RESOLUTION', 'geminiVisionResolution'),
      ('GEMINI_VISION_THINKING', 'geminiVisionThinking'),
    ])
      if (setting(env, name) case final value?) name: value,
  };
  final models = GeminiModels.from(settings);

  final gemini = GeminiClient(apiKey: key, retryDelays: const []);
  var ok = true;
  void line(bool pass, String what) {
    stdout.writeln('${pass ? 'ok  ' : 'FAIL'}  $what');
    if (!pass) ok = false;
  }

  try {
    final available = <String, GeminiModelInfo>{};
    try {
      for (final m in await gemini.listModels()) {
        available[m.id] = m;
      }
      line(true, 'key accepted; ${available.length} models available');
    } on GeminiException catch (e) {
      line(false, 'listing models: $e');
    }

    void exists(String role, String id, String method) {
      if (available.isEmpty) return;
      final info = available[id];
      line(
        info != null && info.methods.contains(method),
        info == null
            ? '$role model "$id" is not offered to this key'
            : '$role model "$id" supports $method',
      );
    }

    exists('vision', models.vision, 'generateContent');
    exists('grade', models.grade, 'generateContent');
    exists('embedding', models.embedding, 'embedContent');
    // A typo would quietly fall back to the default.
    for (final (name, values, used) in [
      (
        'geminiVisionResolution',
        MediaResolution.values,
        models.visionResolution,
      ),
      ('geminiVisionThinking', ThinkingLevel.values, models.visionThinking),
    ]) {
      final given = settings[name];
      line(
        given == null || given == used.name,
        given == null || given == used.name
            ? '$name: ${used.name}${given == null ? ' (default)' : ''}'
            : '$name "$given" is not one of '
                  '${values.map((v) => v.name).join(', ')}',
      );
    }
    if (available.isNotEmpty) {
      final flash =
          available.keys
              .where((id) => id.startsWith('gemini') && id.contains('flash'))
              .toList()
            ..sort();
      stdout.writeln('      flash models offered: ${flash.join(', ')}');
    }

    try {
      final reply = await gemini.generateJson(
        model: models.vision,
        system: 'Answer with the JSON the schema asks for.',
        parts: [
          {'text': 'Say ok.'},
        ],
        schema: const {
          'type': 'OBJECT',
          'properties': {
            'ok': {'type': 'BOOLEAN'},
          },
          'required': ['ok'],
        },
        temperature: 0,
        // Not every model takes every level.
        thinking: models.visionThinking,
      );
      line(
        reply['ok'] == true,
        'structured JSON answer from ${models.vision} at '
        '${models.visionThinking.name} thinking',
      );
    } on GeminiException catch (e) {
      line(false, 'JSON call to ${models.vision}: $e');
    }

    try {
      final vector = await gemini.embed(
        model: models.embedding,
        text: 'navy backpack',
        dimensions: 768,
      );
      line(vector.length == 768, 'embedding from ${models.embedding}');
    } on GeminiException catch (e) {
      line(false, 'embedding with ${models.embedding}: $e');
    }
    stdout.writeln('      ${gemini.usage}');
  } finally {
    gemini.close();
  }

  stdout.writeln(ok ? '\nGemini is ready.' : '\nGemini is NOT ready.');
  if (!ok) exitCode = 1;
}

/// The shared and development values from config/passwords.yaml, if any.
Map<String, String> _passwords() {
  final file = File('config/passwords.yaml');
  if (!file.existsSync()) return {};
  final yaml = loadYaml(file.readAsStringSync());
  if (yaml is! YamlMap) return {};
  return {
    for (final section in ['shared', 'development'])
      if (yaml[section] is YamlMap)
        for (final MapEntry(:key, :value) in (yaml[section] as YamlMap).entries)
          '$key': '$value',
  };
}
