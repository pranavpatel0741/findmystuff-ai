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
import 'admin_item_view.dart' as _i2;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i3;

abstract class InventorySearch
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  InventorySearch._({
    required this.items,
    required this.byAi,
    this.note,
  });

  factory InventorySearch({
    required List<_i2.AdminItemView> items,
    required List<int> byAi,
    String? note,
  }) = _InventorySearchImpl;

  factory InventorySearch.fromJson(Map<String, dynamic> jsonSerialization) {
    return InventorySearch(
      items: _i3.Protocol().deserialize<List<_i2.AdminItemView>>(
        jsonSerialization['items'],
      ),
      byAi: _i3.Protocol().deserialize<List<int>>(jsonSerialization['byAi']),
      note: jsonSerialization['note'] as String?,
    );
  }

  List<_i2.AdminItemView> items;

  List<int> byAi;

  String? note;

  /// Returns a shallow copy of this [InventorySearch]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  InventorySearch copyWith({
    List<_i2.AdminItemView>? items,
    List<int>? byAi,
    String? note,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'InventorySearch',
      'items': items.toJson(valueToJson: (v) => v.toJson()),
      'byAi': byAi.toJson(),
      if (note != null) 'note': note,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'InventorySearch',
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'byAi': byAi.toJson(),
      if (note != null) 'note': note,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _InventorySearchImpl extends InventorySearch {
  _InventorySearchImpl({
    required List<_i2.AdminItemView> items,
    required List<int> byAi,
    String? note,
  }) : super._(
         items: items,
         byAi: byAi,
         note: note,
       );

  /// Returns a shallow copy of this [InventorySearch]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  InventorySearch copyWith({
    List<_i2.AdminItemView>? items,
    List<int>? byAi,
    Object? note = _Undefined,
  }) {
    return InventorySearch(
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
      byAi: byAi ?? this.byAi.map((e0) => e0).toList(),
      note: note is String? ? note : this.note,
    );
  }
}
