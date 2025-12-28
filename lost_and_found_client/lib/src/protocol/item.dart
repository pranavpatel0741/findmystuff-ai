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
import 'package:serverpod_client/serverpod_client.dart' as _i1;
import 'item_type.dart' as _i2;
import 'item_status.dart' as _i3;
import 'package:lost_and_found_client/src/protocol/protocol.dart' as _i4;

abstract class Item implements _i1.SerializableModel {
  Item._({
    this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.dateLostFound,
    required this.status,
    required this.reporterId,
    this.imageUrls,
    this.aiAnalysis,
    this.embedding,
  });

  factory Item({
    int? id,
    required _i2.ItemType type,
    required String title,
    required String description,
    required String category,
    required String location,
    required DateTime dateLostFound,
    required _i3.ItemStatus status,
    required int reporterId,
    List<String>? imageUrls,
    String? aiAnalysis,
    List<double>? embedding,
  }) = _ItemImpl;

  factory Item.fromJson(Map<String, dynamic> jsonSerialization) {
    return Item(
      id: jsonSerialization['id'] as int?,
      type: _i2.ItemType.fromJson((jsonSerialization['type'] as String)),
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String,
      category: jsonSerialization['category'] as String,
      location: jsonSerialization['location'] as String,
      dateLostFound: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['dateLostFound'],
      ),
      status: _i3.ItemStatus.fromJson((jsonSerialization['status'] as String)),
      reporterId: jsonSerialization['reporterId'] as int,
      imageUrls: jsonSerialization['imageUrls'] == null
          ? null
          : _i4.Protocol().deserialize<List<String>>(
              jsonSerialization['imageUrls'],
            ),
      aiAnalysis: jsonSerialization['aiAnalysis'] as String?,
      embedding: jsonSerialization['embedding'] == null
          ? null
          : _i4.Protocol().deserialize<List<double>>(
              jsonSerialization['embedding'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  _i2.ItemType type;

  String title;

  String description;

  String category;

  String location;

  DateTime dateLostFound;

  _i3.ItemStatus status;

  int reporterId;

  List<String>? imageUrls;

  String? aiAnalysis;

  List<double>? embedding;

  /// Returns a shallow copy of this [Item]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Item copyWith({
    int? id,
    _i2.ItemType? type,
    String? title,
    String? description,
    String? category,
    String? location,
    DateTime? dateLostFound,
    _i3.ItemStatus? status,
    int? reporterId,
    List<String>? imageUrls,
    String? aiAnalysis,
    List<double>? embedding,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Item',
      if (id != null) 'id': id,
      'type': type.toJson(),
      'title': title,
      'description': description,
      'category': category,
      'location': location,
      'dateLostFound': dateLostFound.toJson(),
      'status': status.toJson(),
      'reporterId': reporterId,
      if (imageUrls != null) 'imageUrls': imageUrls?.toJson(),
      if (aiAnalysis != null) 'aiAnalysis': aiAnalysis,
      if (embedding != null) 'embedding': embedding?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ItemImpl extends Item {
  _ItemImpl({
    int? id,
    required _i2.ItemType type,
    required String title,
    required String description,
    required String category,
    required String location,
    required DateTime dateLostFound,
    required _i3.ItemStatus status,
    required int reporterId,
    List<String>? imageUrls,
    String? aiAnalysis,
    List<double>? embedding,
  }) : super._(
         id: id,
         type: type,
         title: title,
         description: description,
         category: category,
         location: location,
         dateLostFound: dateLostFound,
         status: status,
         reporterId: reporterId,
         imageUrls: imageUrls,
         aiAnalysis: aiAnalysis,
         embedding: embedding,
       );

  /// Returns a shallow copy of this [Item]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Item copyWith({
    Object? id = _Undefined,
    _i2.ItemType? type,
    String? title,
    String? description,
    String? category,
    String? location,
    DateTime? dateLostFound,
    _i3.ItemStatus? status,
    int? reporterId,
    Object? imageUrls = _Undefined,
    Object? aiAnalysis = _Undefined,
    Object? embedding = _Undefined,
  }) {
    return Item(
      id: id is int? ? id : this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      dateLostFound: dateLostFound ?? this.dateLostFound,
      status: status ?? this.status,
      reporterId: reporterId ?? this.reporterId,
      imageUrls: imageUrls is List<String>?
          ? imageUrls
          : this.imageUrls?.map((e0) => e0).toList(),
      aiAnalysis: aiAnalysis is String? ? aiAnalysis : this.aiAnalysis,
      embedding: embedding is List<double>?
          ? embedding
          : this.embedding?.map((e0) => e0).toList(),
    );
  }
}
