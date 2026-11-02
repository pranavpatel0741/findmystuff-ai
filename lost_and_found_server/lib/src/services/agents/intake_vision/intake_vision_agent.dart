import 'dart:convert';
import 'dart:typed_data';

import '../../categories.dart';
import '../gemini_client.dart';
import '../skills/skill_registry.dart';
import 'attributes.dart';
import 'prompt.dart';

/// Agent 1, intake-vision: turns a finder's photos into structured, sealed
/// attributes.
///
/// It takes photos and the finder's category tap, and nothing else: it never
/// receives or returns anything about a claimant.
class IntakeVisionAgent {
  IntakeVisionAgent(
    this._model, {
    this.model = GeminiModels.defaultVision,
    this.resolution = GeminiModels.defaultVisionResolution,
    this.thinking = GeminiModels.defaultVisionThinking,
    SkillRegistry? skills,
  }) : _skills = skills ?? SkillRegistry.shipped;

  /// Stored with every result, with [promptVersion] and the skill used.
  final String model;

  /// Detail the model sees in each photo; most of what a call costs.
  final MediaResolution resolution;

  /// Thinking is billed as output; at the model's default it cost more than
  /// the photos.
  final ThinkingLevel thinking;
  static const promptVersion = intakeVisionPromptVersion;
  static const contentsPromptVersion = intakeContentsPromptVersion;

  final JsonModel _model;
  final SkillRegistry _skills;

  /// The skill for a category tap. A category from before the list was
  /// fixed gets the general one.
  Skill skillFor(String category) => foundCategoryOrOther(category, _skills);

  /// Reads [photos] of an item the finder filed under [category]. The
  /// finder's [finderNote], if any, is sent as quoted JSON, never as part of
  /// the instructions.
  Future<VisionAttributes> analyze(
    List<Uint8List> photos, {
    required String category,
    String? finderNote,
  }) async {
    if (photos.isEmpty) throw ArgumentError('No photos to analyse');
    final note = finderNote?.trim() ?? '';
    final json = await _model.generateJson(
      model: model,
      system: intakeVisionSystemPrompt(
        skillFor(category),
        withNote: note.isNotEmpty,
      ),
      schema: note.isEmpty ? intakeVisionSchema : intakeVisionNoteSchema,
      thinking: thinking,
      parts: [
        {
          'text':
              'The finder tapped "$category". '
              '${photos.length} photos follow, frames numbered from 0.',
        },
        for (final (i, photo) in photos.indexed) ...[
          {'text': 'Frame $i'},
          _image(photo),
        ],
        if (note.isNotEmpty)
          {
            'text': jsonEncode({'finder_note': note}),
          },
      ],
    );
    return VisionAttributes.fromModel(json, frameCount: photos.length);
  }

  /// Lists what is visible in the finder's photo of the inside of the item.
  Future<List<String>> readContents(Uint8List photo) async {
    final json = await _model.generateJson(
      model: model,
      system: intakeContentsPrompt,
      schema: intakeContentsSchema,
      thinking: thinking,
      parts: [_image(photo)],
    );
    return [
      for (final c in (json['contents'] as List? ?? const []))
        if (c is String && c.trim().isNotEmpty) c.trim(),
    ];
  }

  Map<String, dynamic> _image(Uint8List photo) => {
    'inline_data': {'mime_type': _mimeType(photo), 'data': base64Encode(photo)},
    'media_resolution': {'level': resolution.apiValue},
  };

  static String _mimeType(Uint8List bytes) =>
      bytes.length > 1 && bytes[0] == 0x89 && bytes[1] == 0x50
      ? 'image/png'
      : 'image/jpeg';
}

/// The intake-vision skill for [category], or the general one for a
/// category not on the list.
Skill foundCategoryOrOther(String category, SkillRegistry skills) =>
    skills.skillFor(
      SkillRegistry.intakeVisionAgent,
      foundCategories.contains(category) ? category : 'Other',
    );
