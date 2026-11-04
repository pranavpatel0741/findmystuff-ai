import 'dart:convert';
import 'dart:typed_data';

import '../../../generated/protocol.dart';
import '../../challenge.dart';
import '../gemini_client.dart';
import '../intake_vision/attributes.dart';
import 'prompt.dart';

/// Agent 6, photo-check: compares a claimant's own old photo of their item
/// with the finder's photos, one sealed detail at a time.
///
/// It answers only "matches", "differs" or "can't tell" per detail. It
/// never sees who the claimant is, never sums up, and never changes the
/// evidence tier: staff weigh the rows themselves (I4).
class PhotoCheckAgent {
  PhotoCheckAgent(
    this._model, {
    this.model = GeminiModels.defaultVision,
    this.resolution = GeminiModels.defaultVisionResolution,
    this.thinking = GeminiModels.defaultVisionThinking,
  });

  final String model;
  final MediaResolution resolution;
  final ThinkingLevel thinking;
  static const promptVersion = photoCheckPromptVersion;

  /// Details compared in one call, at most.
  static const maxDetails = 12;

  final JsonModel _model;

  /// What [ownerPhoto] shows of each of [details], in order, with the
  /// finder's [itemPhotos] to see them by.
  Future<List<PhotoMatch>> compare({
    required Uint8List ownerPhoto,
    required List<Uint8List> itemPhotos,
    required List<String> details,
  }) async {
    if (details.isEmpty) return const [];
    final json = await _model.generateJson(
      model: model,
      system: photoCheckSystemPrompt,
      schema: photoCheckSchema,
      thinking: thinking,
      parts: [
        {
          'text':
              'Frame 0 is the claimant\'s photo; frames 1 to '
              '${itemPhotos.length} are the office\'s photos of the found '
              'item.',
        },
        {'text': 'Frame 0'},
        imagePart(ownerPhoto, resolution),
        for (final (i, photo) in itemPhotos.indexed) ...[
          {'text': 'Frame ${i + 1}'},
          imagePart(photo, resolution),
        ],
        {
          'text': jsonEncode({
            'details_on_record': [
              for (final (i, d) in details.indexed) {'number': i, 'detail': d},
            ],
          }),
        },
      ],
    );
    return parsePhotoChecks(json, details.length);
  }
}

/// One result for each of [count] details, in order. A detail the model
/// skipped, answered twice two ways, or answered with anything else is
/// "can't tell".
List<PhotoMatch> parsePhotoChecks(Map<String, dynamic> json, int count) {
  final results = List.filled(count, PhotoMatch.cantTell);
  final seen = <int>{};
  for (final c in (json['checks'] as List? ?? const [])) {
    if (c is! Map) continue;
    final i = c['detail'];
    if (i is! int || i < 0 || i >= count) continue;
    final result = switch (c['result']) {
      'matches' => PhotoMatch.matches,
      'differs' => PhotoMatch.differs,
      _ => PhotoMatch.cantTell,
    };
    results[i] = seen.add(i) || results[i] == result
        ? result
        : PhotoMatch.cantTell;
  }
  return results;
}

/// The sealed details a claimant's photo is compared with: the item's main
/// colour, then every detail a challenge could ask about, at most
/// [PhotoCheckAgent.maxDetails].
List<String> photoCheckDetails({
  String? attributes,
  List<String> contentsInside = const [],
  List<AddedDetail> added = const [],
}) {
  String? colour;
  if (attributes != null) {
    try {
      colour = VisionAttributes.fromModel(
        jsonDecode(attributes) as Map<String, dynamic>,
        frameCount: 0,
      ).mainColour;
    } catch (_) {
      // Attributes from before intake-vision v2: no colour to compare.
    }
  }
  return [
    if (colour != null) 'main colour: $colour',
    for (final f in challengeFeatures(
      attributes: attributes,
      contentsInside: contentsInside,
      added: added,
    ))
      for (final d in f.details)
        switch (f.kind) {
          QuestionKind.contents => 'inside: $d',
          QuestionKind.brand => 'brand: $d',
          QuestionKind.writing => 'writing: $d',
          _ => d,
        },
  ].take(PhotoCheckAgent.maxDetails).toList();
}
