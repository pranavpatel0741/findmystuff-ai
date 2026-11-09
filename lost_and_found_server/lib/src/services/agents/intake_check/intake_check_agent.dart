import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../../../generated/protocol.dart';
import '../../detail_checks.dart';
import '../gemini_client.dart';
import 'prompt.dart';

/// The intake check: a second model that checks what the photo analysis
/// recorded against the desk's photos before any of it becomes an
/// ownership question.
///
/// It works in two steps. First it looks at every detail against the
/// photos and points to where each one is. Then it looks closer, at high
/// resolution: blind for damage and writing (it is asked what damage or
/// text it sees, not told what was claimed, and code compares), and with
/// the claim for any other detail it could not confirm. It answers only
/// verdicts, with no summary or reason: what it cannot confirm goes to desk
/// staff to check on the item itself (I4).
class IntakeCheckAgent {
  IntakeCheckAgent(
    this._model, {
    this.model = GeminiModels.defaultVision,
    this.resolution = GeminiModels.defaultVisionResolution,
    this.thinking = GeminiModels.defaultVisionThinking,
  });

  final String model;
  final MediaResolution resolution;
  final ThinkingLevel thinking;
  static const promptVersion = intakeCheckPromptVersion;

  /// Details checked in one call, at most; the rest wait for staff.
  static const maxDetails = 16;

  /// Close-ups looked at in the second step, at most.
  static const maxCloseUps = 10;

  final JsonModel _model;

  /// The verdict on each of [targets], in order, from [photos].
  Future<List<DetailCheck>> check({
    required List<Uint8List> photos,
    required List<CheckTarget> targets,
  }) async {
    if (targets.isEmpty || photos.isEmpty) return const [];
    final checked = targets.take(maxDetails).toList();
    final first = parseChecks(
      await _model.generateJson(
        model: model,
        system: intakeCheckSystemPrompt,
        schema: intakeCheckSchema,
        temperature: 0,
        thinking: thinking,
        parts: [
          for (final (i, photo) in photos.indexed) ...[
            {'text': 'Photo ${i + 1}'},
            imagePart(photo, resolution),
          ],
          {
            'text': jsonEncode({
              'details_to_check': [
                for (final (i, t) in checked.indexed)
                  {'number': i, 'detail': t.text},
              ],
            }),
          },
        ],
      ),
      count: checked.length,
      photos: photos.length,
    );

    // Damage and writing are always looked at again, blind; anything else
    // only when the first look could not confirm it.
    final verdicts = [for (final c in first) c.verdict];
    final closeUps = <int, Uint8List>{};
    for (final (i, t) in checked.indexed) {
      final blind = t.damage || t.writing != null;
      if (!blind && verdicts[i] == DetailVerdict.confirmed) continue;
      final zoom = first[i].zoom;
      final crop = zoom == null || closeUps.length >= maxCloseUps
          ? null
          : cropArea(photos[zoom.photo], zoom.box);
      if (crop != null) {
        closeUps[i] = crop;
      } else if (blind) {
        // Damage or writing it could not point to is not confirmed.
        verdicts[i] = DetailVerdict.doubtful;
      }
    }
    if (closeUps.isEmpty) return _checks(checked, verdicts, const {});

    String ask(CheckTarget t) =>
        t.damage ? 'damage' : (t.writing != null ? 'text' : 'detail');
    final reply = await _model.generateJson(
      model: model,
      system: intakeCheckCloseUpPrompt,
      schema: intakeCheckCloseUpSchema,
      temperature: 0,
      thinking: thinking,
      parts: [
        for (final MapEntry(key: i, value: crop) in closeUps.entries) ...[
          {'text': 'Close-up $i'},
          imagePart(crop, MediaResolution.high),
        ],
        {
          'text': jsonEncode({
            'closeups': [
              for (final i in closeUps.keys)
                {
                  'number': i,
                  'report': ask(checked[i]),
                  // Only a plain detail is named; damage and writing are
                  // asked blind.
                  if (ask(checked[i]) == 'detail') 'detail': checked[i].text,
                },
            ],
          }),
        },
      ],
    );
    final seen = <int, Map>{};
    for (final c
        in (reply['closeups'] is List ? reply['closeups'] as List : const [])) {
      if (c is Map &&
          c['closeup'] is int &&
          closeUps.containsKey(c['closeup'])) {
        seen[c['closeup'] as int] = c;
      }
    }
    for (final i in closeUps.keys) {
      final t = checked[i], answer = seen[i];
      verdicts[i] = switch (ask(t)) {
        // Any damage there backs a damage claim; none, or no answer, does
        // not.
        'damage' =>
          answer != null && '${answer['damage'] ?? 'none'}' != 'none'
              ? DetailVerdict.confirmed
              : DetailVerdict.doubtful,
        'text' =>
          sameWriting(t.writing!, answer?['text'] as String?)
              ? DetailVerdict.confirmed
              : DetailVerdict.doubtful,
        _ => switch (answer?['verdict']) {
          'confirmed' => DetailVerdict.confirmed,
          'not_visible' => DetailVerdict.notVisible,
          _ => DetailVerdict.doubtful,
        },
      };
    }
    return _checks(checked, verdicts, closeUps.keys.toSet());
  }

  static List<DetailCheck> _checks(
    List<CheckTarget> checked,
    List<DetailVerdict> verdicts,
    Set<int> zoomed,
  ) => [
    for (final (i, t) in checked.indexed)
      DetailCheck(
        source: t.source,
        index: t.index,
        detail: t.text,
        verdict: verdicts[i],
        zoomed: zoomed.contains(i),
      ),
  ];
}

/// Where the check asked to look closer: a photo, counting from 0, and a
/// box from 0 to 1000 across and down it.
typedef Zoom = ({int photo, List<int> box});

/// The verdict on each of [count] details from a model reply. A detail
/// answered not at all, two different ways or with anything but a listed
/// verdict is doubtful: staff look at it. A zoom request is kept only when
/// it names one of the [photos] and a box with some area.
List<({DetailVerdict verdict, Zoom? zoom})> parseChecks(
  Map<String, dynamic> json, {
  required int count,
  required int photos,
}) {
  final verdicts = <int, DetailVerdict?>{};
  final zooms = <int, Zoom>{};
  for (final c
      in (json['checks'] is List ? json['checks'] as List : const [])) {
    if (c is! Map) continue;
    final i = c['detail'];
    if (i is! int || i < 0 || i >= count) continue;
    final v = switch (c['verdict']) {
      'confirmed' => DetailVerdict.confirmed,
      'doubtful' => DetailVerdict.doubtful,
      'not_visible' => DetailVerdict.notVisible,
      _ => DetailVerdict.doubtful,
    };
    verdicts[i] = verdicts.containsKey(i) && verdicts[i] != v
        ? DetailVerdict.doubtful
        : v;
    final photo = c['zoom_photo'], box = c['zoom_box'];
    if (photo is int &&
        photo >= 1 &&
        photo <= photos &&
        box is List &&
        box.length == 4 &&
        box.every((n) => n is int)) {
      final b = [for (final n in box) (n as int).clamp(0, 1000)];
      if (b[2] > b[0] && b[3] > b[1]) zooms[i] = (photo: photo - 1, box: b);
    }
  }
  return [
    for (var i = 0; i < count; i++)
      (verdict: verdicts[i] ?? DetailVerdict.doubtful, zoom: zooms[i]),
  ];
}

/// The part of [photo] inside [box] (0 to 1000 across and down), with a
/// margin, as a JPEG; null if the photo can't be read.
Uint8List? cropArea(Uint8List photo, List<int> box) {
  final image = img.decodeImage(photo);
  if (image == null) return null;
  final w = image.width, h = image.height;
  // A margin of a tenth of the box on each side, so the edge of a detail
  // is not cut off.
  final mx = (box[2] - box[0]) ~/ 10, my = (box[3] - box[1]) ~/ 10;
  final left = math.max(0, (box[0] - mx) * w ~/ 1000);
  final top = math.max(0, (box[1] - my) * h ~/ 1000);
  final right = math.min(w, (box[2] + mx) * w ~/ 1000);
  final bottom = math.min(h, (box[3] + my) * h ~/ 1000);
  if (right - left < 8 || bottom - top < 8) return null;
  return img.encodeJpg(
    img.copyCrop(
      image,
      x: left,
      y: top,
      width: right - left,
      height: bottom - top,
    ),
    quality: 90,
  );
}
