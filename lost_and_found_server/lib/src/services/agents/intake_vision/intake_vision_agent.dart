import 'dart:convert';
import 'dart:typed_data';

import '../gemini_client.dart';
import 'attributes.dart';
import 'prompt.dart';
import 'skills.dart';

/// Agent 1, intake-vision: turns a finder's photos into structured, sealed
/// attributes.
///
/// It takes photos and the finder's category tap, and nothing else: it never
/// receives or returns anything about a claimant.
class IntakeVisionAgent {
  IntakeVisionAgent(this._model);

  /// Pinned; stored with every result along with [promptVersion].
  static const modelId = 'gemini-3.7-flash';
  static const promptVersion = intakeVisionPromptVersion;

  final JsonModel _model;

  Future<VisionAttributes> analyze(
    List<Uint8List> photos, {
    required String category,
  }) async {
    if (photos.isEmpty) throw ArgumentError('No photos to analyse');
    final json = await _model.generateJson(
      model: modelId,
      system: intakeVisionSystemPrompt(skillFor(category)),
      schema: intakeVisionSchema,
      parts: [
        {
          'text':
              'The finder tapped "$category". '
              '${photos.length} photos follow, frames numbered from 0.',
        },
        for (final (i, photo) in photos.indexed) ...[
          {'text': 'Frame $i'},
          {
            'inline_data': {
              'mime_type': _mimeType(photo),
              'data': base64Encode(photo),
            },
          },
        ],
      ],
    );
    return VisionAttributes.fromModel(json, frameCount: photos.length);
  }

  /// Lists what is visible in the finder's photo of the inside of the item.
  Future<List<String>> readContents(Uint8List photo) async {
    final json = await _model.generateJson(
      model: modelId,
      system: intakeContentsPrompt,
      schema: intakeContentsSchema,
      parts: [
        {
          'inline_data': {
            'mime_type': _mimeType(photo),
            'data': base64Encode(photo),
          },
        },
      ],
    );
    return [
      for (final c in (json['contents'] as List? ?? const []))
        if (c is String && c.trim().isNotEmpty) c.trim(),
    ];
  }

  static String _mimeType(Uint8List bytes) =>
      bytes.length > 1 && bytes[0] == 0x89 && bytes[1] == 0x50
      ? 'image/png'
      : 'image/jpeg';
}
