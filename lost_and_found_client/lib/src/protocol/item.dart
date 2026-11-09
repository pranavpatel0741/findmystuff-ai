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
import 'intake_flag.dart' as _i4;
import 'package:lost_and_found_client/src/protocol/protocol.dart' as _i5;

abstract class Item implements _i1.SerializableModel {
  Item._({
    this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    this.bin,
    required this.dateLostFound,
    required this.status,
    this.reporterId,
    this.deskId,
    this.imageUrls,
    this.flags,
    this.intakeMillis,
    this.firstPublicVisibility,
    this.purgedAt,
  });

  factory Item({
    int? id,
    required _i2.ItemType type,
    required String title,
    required String description,
    required String category,
    required String location,
    String? bin,
    required DateTime dateLostFound,
    required _i3.ItemStatus status,
    _i1.UuidValue? reporterId,
    int? deskId,
    List<String>? imageUrls,
    List<_i4.IntakeFlag>? flags,
    int? intakeMillis,
    DateTime? firstPublicVisibility,
    DateTime? purgedAt,
  }) = _ItemImpl;

  factory Item.fromJson(Map<String, dynamic> jsonSerialization) {
    return Item(
      id: jsonSerialization['id'] as int?,
      type: _i2.ItemType.fromJson((jsonSerialization['type'] as String)),
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String,
      category: jsonSerialization['category'] as String,
      location: jsonSerialization['location'] as String,
      bin: jsonSerialization['bin'] as String?,
      dateLostFound: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['dateLostFound'],
      ),
      status: _i3.ItemStatus.fromJson((jsonSerialization['status'] as String)),
      reporterId: jsonSerialization['reporterId'] == null
          ? null
          : _i1.UuidValueJsonExtension.fromJson(
              jsonSerialization['reporterId'],
            ),
      deskId: jsonSerialization['deskId'] as int?,
      imageUrls: jsonSerialization['imageUrls'] == null
          ? null
          : _i5.Protocol().deserialize<List<String>>(
              jsonSerialization['imageUrls'],
            ),
      flags: jsonSerialization['flags'] == null
          ? null
          : _i5.Protocol().deserialize<List<_i4.IntakeFlag>>(
              jsonSerialization['flags'],
            ),
      intakeMillis: jsonSerialization['intakeMillis'] as int?,
      firstPublicVisibility: jsonSerialization['firstPublicVisibility'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['firstPublicVisibility'],
            ),
      purgedAt: jsonSerialization['purgedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['purgedAt']),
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

  String? bin;

  DateTime dateLostFound;

  _i3.ItemStatus status;

  _i1.UuidValue? reporterId;

  int? deskId;

  List<String>? imageUrls;

  List<_i4.IntakeFlag>? flags;

  int? intakeMillis;

  DateTime? firstPublicVisibility;

  DateTime? purgedAt;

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
    String? bin,
    DateTime? dateLostFound,
    _i3.ItemStatus? status,
    _i1.UuidValue? reporterId,
    int? deskId,
    List<String>? imageUrls,
    List<_i4.IntakeFlag>? flags,
    int? intakeMillis,
    DateTime? firstPublicVisibility,
    DateTime? purgedAt,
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
      if (bin != null) 'bin': bin,
      'dateLostFound': dateLostFound.toJson(),
      'status': status.toJson(),
      if (reporterId != null) 'reporterId': reporterId?.toJson(),
      if (deskId != null) 'deskId': deskId,
      if (imageUrls != null) 'imageUrls': imageUrls?.toJson(),
      if (flags != null) 'flags': flags?.toJson(valueToJson: (v) => v.toJson()),
      if (intakeMillis != null) 'intakeMillis': intakeMillis,
      if (firstPublicVisibility != null)
        'firstPublicVisibility': firstPublicVisibility?.toJson(),
      if (purgedAt != null) 'purgedAt': purgedAt?.toJson(),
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
    String? bin,
    required DateTime dateLostFound,
    required _i3.ItemStatus status,
    _i1.UuidValue? reporterId,
    int? deskId,
    List<String>? imageUrls,
    List<_i4.IntakeFlag>? flags,
    int? intakeMillis,
    DateTime? firstPublicVisibility,
    DateTime? purgedAt,
  }) : super._(
         id: id,
         type: type,
         title: title,
         description: description,
         category: category,
         location: location,
         bin: bin,
         dateLostFound: dateLostFound,
         status: status,
         reporterId: reporterId,
         deskId: deskId,
         imageUrls: imageUrls,
         flags: flags,
         intakeMillis: intakeMillis,
         firstPublicVisibility: firstPublicVisibility,
         purgedAt: purgedAt,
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
    Object? bin = _Undefined,
    DateTime? dateLostFound,
    _i3.ItemStatus? status,
    Object? reporterId = _Undefined,
    Object? deskId = _Undefined,
    Object? imageUrls = _Undefined,
    Object? flags = _Undefined,
    Object? intakeMillis = _Undefined,
    Object? firstPublicVisibility = _Undefined,
    Object? purgedAt = _Undefined,
  }) {
    return Item(
      id: id is int? ? id : this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      location: location ?? this.location,
      bin: bin is String? ? bin : this.bin,
      dateLostFound: dateLostFound ?? this.dateLostFound,
      status: status ?? this.status,
      reporterId: reporterId is _i1.UuidValue? ? reporterId : this.reporterId,
      deskId: deskId is int? ? deskId : this.deskId,
      imageUrls: imageUrls is List<String>?
          ? imageUrls
          : this.imageUrls?.map((e0) => e0).toList(),
      flags: flags is List<_i4.IntakeFlag>?
          ? flags
          : this.flags?.map((e0) => e0).toList(),
      intakeMillis: intakeMillis is int? ? intakeMillis : this.intakeMillis,
      firstPublicVisibility: firstPublicVisibility is DateTime?
          ? firstPublicVisibility
          : this.firstPublicVisibility,
      purgedAt: purgedAt is DateTime? ? purgedAt : this.purgedAt,
    );
  }
}
