/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod/serverpod.dart' as _i1;
import 'seen_detail.dart' as _i2;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i3;

abstract class ItemAnalysis
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  ItemAnalysis._({
    this.model,
    this.prompt,
    this.skill,
    required this.photos,
    required this.category,
    required this.colours,
    this.brand,
    this.material,
    required this.seen,
    required this.writing,
    required this.contentsSeen,
    required this.fromFinder,
    required this.uncertain,
    required this.searchText,
    this.searchModel,
    required this.photoSearch,
  });

  factory ItemAnalysis({
    String? model,
    String? prompt,
    String? skill,
    required int photos,
    required List<String> category,
    required List<String> colours,
    String? brand,
    String? material,
    required List<_i2.SeenDetail> seen,
    required List<String> writing,
    required List<String> contentsSeen,
    required List<String> fromFinder,
    required List<String> uncertain,
    required String searchText,
    String? searchModel,
    required bool photoSearch,
  }) = _ItemAnalysisImpl;

  factory ItemAnalysis.fromJson(Map<String, dynamic> jsonSerialization) {
    return ItemAnalysis(
      model: jsonSerialization['model'] as String?,
      prompt: jsonSerialization['prompt'] as String?,
      skill: jsonSerialization['skill'] as String?,
      photos: jsonSerialization['photos'] as int,
      category: _i3.Protocol().deserialize<List<String>>(
        jsonSerialization['category'],
      ),
      colours: _i3.Protocol().deserialize<List<String>>(
        jsonSerialization['colours'],
      ),
      brand: jsonSerialization['brand'] as String?,
      material: jsonSerialization['material'] as String?,
      seen: _i3.Protocol().deserialize<List<_i2.SeenDetail>>(
        jsonSerialization['seen'],
      ),
      writing: _i3.Protocol().deserialize<List<String>>(
        jsonSerialization['writing'],
      ),
      contentsSeen: _i3.Protocol().deserialize<List<String>>(
        jsonSerialization['contentsSeen'],
      ),
      fromFinder: _i3.Protocol().deserialize<List<String>>(
        jsonSerialization['fromFinder'],
      ),
      uncertain: _i3.Protocol().deserialize<List<String>>(
        jsonSerialization['uncertain'],
      ),
      searchText: jsonSerialization['searchText'] as String,
      searchModel: jsonSerialization['searchModel'] as String?,
      photoSearch: jsonSerialization['photoSearch'] as bool,
    );
  }

  String? model;

  String? prompt;

  String? skill;

  int photos;

  List<String> category;

  List<String> colours;

  String? brand;

  String? material;

  List<_i2.SeenDetail> seen;

  List<String> writing;

  List<String> contentsSeen;

  List<String> fromFinder;

  List<String> uncertain;

  String searchText;

  String? searchModel;

  bool photoSearch;

  /// Returns a shallow copy of this [ItemAnalysis]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ItemAnalysis copyWith({
    String? model,
    String? prompt,
    String? skill,
    int? photos,
    List<String>? category,
    List<String>? colours,
    String? brand,
    String? material,
    List<_i2.SeenDetail>? seen,
    List<String>? writing,
    List<String>? contentsSeen,
    List<String>? fromFinder,
    List<String>? uncertain,
    String? searchText,
    String? searchModel,
    bool? photoSearch,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ItemAnalysis',
      if (model != null) 'model': model,
      if (prompt != null) 'prompt': prompt,
      if (skill != null) 'skill': skill,
      'photos': photos,
      'category': category.toJson(),
      'colours': colours.toJson(),
      if (brand != null) 'brand': brand,
      if (material != null) 'material': material,
      'seen': seen.toJson(valueToJson: (v) => v.toJson()),
      'writing': writing.toJson(),
      'contentsSeen': contentsSeen.toJson(),
      'fromFinder': fromFinder.toJson(),
      'uncertain': uncertain.toJson(),
      'searchText': searchText,
      if (searchModel != null) 'searchModel': searchModel,
      'photoSearch': photoSearch,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ItemAnalysis',
      if (model != null) 'model': model,
      if (prompt != null) 'prompt': prompt,
      if (skill != null) 'skill': skill,
      'photos': photos,
      'category': category.toJson(),
      'colours': colours.toJson(),
      if (brand != null) 'brand': brand,
      if (material != null) 'material': material,
      'seen': seen.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'writing': writing.toJson(),
      'contentsSeen': contentsSeen.toJson(),
      'fromFinder': fromFinder.toJson(),
      'uncertain': uncertain.toJson(),
      'searchText': searchText,
      if (searchModel != null) 'searchModel': searchModel,
      'photoSearch': photoSearch,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ItemAnalysisImpl extends ItemAnalysis {
  _ItemAnalysisImpl({
    String? model,
    String? prompt,
    String? skill,
    required int photos,
    required List<String> category,
    required List<String> colours,
    String? brand,
    String? material,
    required List<_i2.SeenDetail> seen,
    required List<String> writing,
    required List<String> contentsSeen,
    required List<String> fromFinder,
    required List<String> uncertain,
    required String searchText,
    String? searchModel,
    required bool photoSearch,
  }) : super._(
         model: model,
         prompt: prompt,
         skill: skill,
         photos: photos,
         category: category,
         colours: colours,
         brand: brand,
         material: material,
         seen: seen,
         writing: writing,
         contentsSeen: contentsSeen,
         fromFinder: fromFinder,
         uncertain: uncertain,
         searchText: searchText,
         searchModel: searchModel,
         photoSearch: photoSearch,
       );

  /// Returns a shallow copy of this [ItemAnalysis]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ItemAnalysis copyWith({
    Object? model = _Undefined,
    Object? prompt = _Undefined,
    Object? skill = _Undefined,
    int? photos,
    List<String>? category,
    List<String>? colours,
    Object? brand = _Undefined,
    Object? material = _Undefined,
    List<_i2.SeenDetail>? seen,
    List<String>? writing,
    List<String>? contentsSeen,
    List<String>? fromFinder,
    List<String>? uncertain,
    String? searchText,
    Object? searchModel = _Undefined,
    bool? photoSearch,
  }) {
    return ItemAnalysis(
      model: model is String? ? model : this.model,
      prompt: prompt is String? ? prompt : this.prompt,
      skill: skill is String? ? skill : this.skill,
      photos: photos ?? this.photos,
      category: category ?? this.category.map((e0) => e0).toList(),
      colours: colours ?? this.colours.map((e0) => e0).toList(),
      brand: brand is String? ? brand : this.brand,
      material: material is String? ? material : this.material,
      seen: seen ?? this.seen.map((e0) => e0.copyWith()).toList(),
      writing: writing ?? this.writing.map((e0) => e0).toList(),
      contentsSeen: contentsSeen ?? this.contentsSeen.map((e0) => e0).toList(),
      fromFinder: fromFinder ?? this.fromFinder.map((e0) => e0).toList(),
      uncertain: uncertain ?? this.uncertain.map((e0) => e0).toList(),
      searchText: searchText ?? this.searchText,
      searchModel: searchModel is String? ? searchModel : this.searchModel,
      photoSearch: photoSearch ?? this.photoSearch,
    );
  }
}
