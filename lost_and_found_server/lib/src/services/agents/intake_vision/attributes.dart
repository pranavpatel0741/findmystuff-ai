import '../canonical.dart' hide canonicalText;
import '../canonical.dart' as canonical show canonicalText;

/// What intake-vision read from a found item's photos. Sealed: stored as
/// JSON in item_sealed.attributes, never sent to a client.
///
/// [VisionAttributes.fromModel] does not trust the model: it enforces the
/// agent's rules on whatever came back.
class VisionAttributes {
  VisionAttributes({
    required this.category,
    required this.colours,
    required this.brand,
    required this.material,
    required this.wear,
    required this.conditionNotes,
    required this.distinguishing,
    required this.textVisible,
    required this.contentsVisible,
    required this.uncertain,
    required this.piiFrames,
    this.finderReported = const [],
    this.sizeEstimate,
  });

  final List<String> category;
  final List<Scored> colours;
  final Brand? brand;
  final String? material;
  final String wear;
  final String conditionNotes;
  final List<Feature> distinguishing;
  final List<SeenText> textVisible;
  final List<String> contentsVisible;
  final List<String> uncertain;

  /// Frames with a legible name, address or ID. Never blurred for the
  /// public view; flagged for an admin.
  final List<int> piiFrames;

  /// Details from the finder's note that no photo shows, such as what is
  /// in a closed pocket. Kept apart from what the photos showed.
  final List<ReportedDetail> finderReported;

  /// A rough guess at size or capacity, never asked about.
  final String? sizeEstimate;

  bool get piiDetected => piiFrames.isNotEmpty;

  /// No distinguishing features and nothing from the finder's note:
  /// nothing to build an ownership challenge from. A correct outcome for a
  /// plain item, not an error.
  bool get unverifiable => distinguishing.isEmpty && finderReported.isEmpty;

  /// The most confident colour, for the public view's coarse attributes.
  String? get mainColour => colours.isEmpty
      ? null
      : (colours.toList()..sort((a, b) => b.confidence.compareTo(a.confidence)))
            .first
            .name;

  /// Parses and checks a model response for [frameCount] photos.
  factory VisionAttributes.fromModel(
    Map<String, dynamic> json, {
    required int frameCount,
  }) {
    final uncertain = _strings(json['uncertain']);

    Brand? brand;
    final b = json['brand'];
    if (b is Map) {
      final value = _text(b['value']);
      final where = _text(b['visible_where']);
      if (value.isNotEmpty && where.isNotEmpty) {
        brand = Brand(
          value,
          _confidence(b),
          where,
          visibility: _visibilityOf(b),
        );
      } else if (value.isNotEmpty) {
        // A brand with no visible logo is a guess: drop it, keep the doubt.
        uncertain.add('brand: "$value" not visibly marked');
      }
    }

    final condition = json['condition'] is Map ? json['condition'] as Map : {};
    final piiFrames = <int>{
      for (final f in (json['pii_frames'] as List? ?? const []))
        if (f is num && f >= 0 && f < frameCount) f.toInt(),
    }.toList()..sort();
    if (json['pii_detected'] == true && piiFrames.isEmpty) {
      // PII seen but no frame named: treat every frame as unsafe to publish.
      piiFrames.addAll(List.generate(frameCount, (i) => i));
    }

    return VisionAttributes(
      category: _strings(json['category']),
      colours: [
        for (final c in (json['colours'] as List? ?? const []))
          if (c is Map && _text(c['name']).isNotEmpty)
            Scored(_text(c['name']), _confidence(c)),
      ],
      brand: brand,
      material: _text(json['material']).isEmpty
          ? null
          : _text(json['material']),
      wear: _text(condition['wear']).isEmpty
          ? 'unknown'
          : _text(condition['wear']),
      conditionNotes: _text(condition['notes']),
      distinguishing: [
        for (final d in (json['distinguishing'] as List? ?? const []))
          if (d is Map &&
              _text(d['feature']).isNotEmpty &&
              _text(d['detail']).isNotEmpty &&
              !_looksPersonal('${d['feature']} ${d['detail']}'))
            Feature(
              _text(d['feature']),
              _text(d['detail']),
              _confidence(d),
              kind: _kinds.contains(d['kind']) ? d['kind'] as String : null,
              frame: switch (d['frame']) {
                final num f when f >= 0 && f < frameCount => f.toInt(),
                _ => null,
              },
              visibility: _visibilityOf(d),
            ),
      ],
      textVisible: [
        for (final t in (json['text_visible'] as List? ?? const []))
          if (t is Map &&
              _text(t['text']).isNotEmpty &&
              !_looksPersonal(_text(t['text'])))
            SeenText(_text(t['text']), _text(t['where'])),
      ],
      contentsVisible: _strings(json['contents_visible']),
      uncertain: uncertain,
      piiFrames: piiFrames,
      finderReported: [
        for (final d in (json['finder_reported'] as List? ?? const []))
          if (d is Map &&
              _text(d['feature']).isNotEmpty &&
              _text(d['detail']).isNotEmpty &&
              !_looksPersonal('${d['feature']} ${d['detail']}'))
            ReportedDetail(_text(d['feature']), _text(d['detail'])),
      ],
      sizeEstimate: _text(json['size_estimate']).isEmpty
          ? null
          : _text(json['size_estimate']),
    );
  }

  Map<String, dynamic> toJson() => {
    'category': category,
    'colours': [for (final c in colours) c.toJson()],
    if (brand != null) 'brand': brand!.toJson(),
    if (material != null) 'material': material,
    'condition': {'wear': wear, 'notes': conditionNotes},
    'distinguishing': [for (final d in distinguishing) d.toJson()],
    'text_visible': [for (final t in textVisible) t.toJson()],
    'contents_visible': contentsVisible,
    'uncertain': uncertain,
    'pii_detected': piiDetected,
    'pii_frames': piiFrames,
    'finder_reported': [for (final d in finderReported) d.toJson()],
    'size_estimate': ?sizeEstimate,
  };

  /// These attributes in the shared canonical form; [place] is where the
  /// item was found.
  Canonical toCanonical({String? place}) => Canonical(
    category: category,
    colours: [for (final c in colours) c.name],
    brand: brand?.value,
    material: material,
    features: [
      for (final d in distinguishing) '${d.feature} ${d.detail}',
      for (final d in finderReported) '${d.feature} ${d.detail}',
    ],
    text: [for (final t in textVisible) t.text],
    contents: contentsVisible,
    place: place,
  );

  /// The text embedded for search, built by the shared [canonicalText].
  String canonicalText({String? place}) =>
      canonical.canonicalText(toCanonical(place: place));
}

class Scored {
  Scored(this.name, this.confidence);
  final String name;
  final double confidence;
  Map<String, dynamic> toJson() => {'name': name, 'confidence': confidence};
}

class Brand {
  Brand(this.value, this.confidence, this.visibleWhere, {this.visibility});
  final String value;
  final double confidence;
  final String visibleWhere;
  final String? visibility;
  Map<String, dynamic> toJson() => {
    'value': value,
    'confidence': confidence,
    'visible_where': visibleWhere,
    'visibility': ?visibility,
  };
}

/// One distinguishing detail. [kind] is the question kind the model chose
/// (prompts from intake-vision/5 on); older rows have none, and the
/// challenge falls back to reading [feature].
class Feature {
  Feature(
    this.feature,
    this.detail,
    this.confidence, {
    this.kind,
    this.frame,
    this.visibility,
  });
  final String feature;
  final String detail;
  final double confidence;
  final String? kind;
  final int? frame;
  final String? visibility;
  Map<String, dynamic> toJson() => {
    'kind': ?kind,
    'feature': feature,
    'detail': detail,
    'confidence': confidence,
    'frame': ?frame,
    'visibility': ?visibility,
  };
}

/// Something the finder's note says about the item that no photo shows.
class ReportedDetail {
  ReportedDetail(this.feature, this.detail);
  final String feature;
  final String detail;
  Map<String, dynamic> toJson() => {'feature': feature, 'detail': detail};
}

class SeenText {
  SeenText(this.text, this.where);
  final String text;
  final String where;
  Map<String, dynamic> toJson() => {'text': text, 'where': where};
}

String _text(Object? v) => v is String ? v.trim() : '';

List<String> _strings(Object? v) => [
  for (final s in (v is List ? v : const []))
    if (_text(s).isNotEmpty) _text(s),
];

/// The kinds a distinguishing detail can be asked about (QuestionKind
/// names; writing, brand and contents have fields of their own).
const _kinds = {'marking', 'attachment', 'damage', 'other'};

/// How sure a field is, 0 to 1. Prompts from intake-vision/5 on say how
/// clearly a detail shows instead of guessing a number; stored rows keep a
/// number either way, so older readers and rules keep working.
double _confidence(Map<dynamic, dynamic> field) =>
    switch (field['visibility']) {
      'clear' => 0.9,
      'partial' => 0.5,
      _ => switch (field['confidence']) {
        final num c => c.toDouble().clamp(0.0, 1.0),
        _ => 0.0,
      },
    };

String? _visibilityOf(Map<dynamic, dynamic> field) =>
    const {'clear', 'partial'}.contains(field['visibility'])
    ? field['visibility'] as String
    : null;

/// An email address, or a run of digits as long as a phone or ID number.
/// The prompt tells the model never to copy these from the note; this
/// catches the times it does anyway. A name can't be caught this way.
bool _looksPersonal(String s) =>
    s.contains('@') || RegExp(r'\d[\d \-]{5,}\d').hasMatch(s);
