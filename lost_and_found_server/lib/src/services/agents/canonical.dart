import '../../generated/protocol.dart';

/// The attributes both sides of a match are described by: a found item (from
/// intake-vision) and a loss report (from the seeker).
class Canonical {
  const Canonical({
    this.category = const [],
    this.colours = const [],
    this.brand,
    this.material,
    this.features = const [],
    this.text = const [],
    this.contents = const [],
    this.place,
  });

  final List<String> category;
  final List<String> colours;
  final String? brand;
  final String? material;
  final List<String> features;
  final List<String> text;
  final List<String> contents;
  final String? place;

  /// What a seeker said, keeping only the details whose sureness is [sure].
  factory Canonical.fromLossFields(
    List<LossField> fields, {
    required bool sure,
  }) {
    List<String> all(LossFieldType type) => [
      for (final f in fields)
        if (f.field == type && f.sure == sure && f.value.trim().isNotEmpty)
          f.value.trim(),
    ];
    String? one(LossFieldType type) {
      final values = all(type);
      return values.isEmpty ? null : values.join(', ');
    }

    return Canonical(
      category: all(LossFieldType.category),
      colours: all(LossFieldType.colour),
      brand: one(LossFieldType.brand),
      material: one(LossFieldType.material),
      features: all(LossFieldType.marks),
      place: one(LossFieldType.place),
    );
  }

  bool get isEmpty => canonicalText(this).isEmpty;
}

/// The text that gets embedded for search. The one function used for found
/// items at index time and for loss reports at query time: if the two drift
/// apart, matching degrades without any visible error.
String canonicalText(Canonical c) => [
  if (c.category.isNotEmpty) 'category: ${c.category.join(', ')}',
  if (c.colours.isNotEmpty) 'colours: ${c.colours.join(', ')}',
  if (c.brand != null) 'brand: ${c.brand}',
  if (c.material != null) 'material: ${c.material}',
  if (c.features.isNotEmpty) 'features: ${c.features.join('; ')}',
  if (c.text.isNotEmpty) 'text: ${c.text.join(', ')}',
  if (c.contents.isNotEmpty) 'contents: ${c.contents.join(', ')}',
  if (c.place != null) 'place: ${c.place}',
].join('\n');
