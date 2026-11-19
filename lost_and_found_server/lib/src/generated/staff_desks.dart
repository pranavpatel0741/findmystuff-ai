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
import 'desk_view.dart' as _i2;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i3;

abstract class StaffDesks
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  StaffDesks._({
    this.mine,
    required this.desks,
  });

  factory StaffDesks({
    _i2.DeskView? mine,
    required List<_i2.DeskView> desks,
  }) = _StaffDesksImpl;

  factory StaffDesks.fromJson(Map<String, dynamic> jsonSerialization) {
    return StaffDesks(
      mine: jsonSerialization['mine'] == null
          ? null
          : _i3.Protocol().deserialize<_i2.DeskView>(jsonSerialization['mine']),
      desks: _i3.Protocol().deserialize<List<_i2.DeskView>>(
        jsonSerialization['desks'],
      ),
    );
  }

  _i2.DeskView? mine;

  List<_i2.DeskView> desks;

  /// Returns a shallow copy of this [StaffDesks]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  StaffDesks copyWith({
    _i2.DeskView? mine,
    List<_i2.DeskView>? desks,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StaffDesks',
      if (mine != null) 'mine': mine?.toJson(),
      'desks': desks.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'StaffDesks',
      if (mine != null) 'mine': mine?.toJsonForProtocol(),
      'desks': desks.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StaffDesksImpl extends StaffDesks {
  _StaffDesksImpl({
    _i2.DeskView? mine,
    required List<_i2.DeskView> desks,
  }) : super._(
         mine: mine,
         desks: desks,
       );

  /// Returns a shallow copy of this [StaffDesks]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  StaffDesks copyWith({
    Object? mine = _Undefined,
    List<_i2.DeskView>? desks,
  }) {
    return StaffDesks(
      mine: mine is _i2.DeskView? ? mine : this.mine?.copyWith(),
      desks: desks ?? this.desks.map((e0) => e0.copyWith()).toList(),
    );
  }
}
