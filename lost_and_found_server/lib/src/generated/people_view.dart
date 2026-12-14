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
import 'desk_info.dart' as _i2;
import 'person_view.dart' as _i3;
import 'package:lost_and_found_server/src/generated/protocol.dart' as _i4;

abstract class PeopleView
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  PeopleView._({
    required this.desks,
    required this.accounts,
    required this.more,
  });

  factory PeopleView({
    required List<_i2.DeskInfo> desks,
    required List<_i3.PersonView> accounts,
    required bool more,
  }) = _PeopleViewImpl;

  factory PeopleView.fromJson(Map<String, dynamic> jsonSerialization) {
    return PeopleView(
      desks: _i4.Protocol().deserialize<List<_i2.DeskInfo>>(
        jsonSerialization['desks'],
      ),
      accounts: _i4.Protocol().deserialize<List<_i3.PersonView>>(
        jsonSerialization['accounts'],
      ),
      more: jsonSerialization['more'] as bool,
    );
  }

  List<_i2.DeskInfo> desks;

  List<_i3.PersonView> accounts;

  bool more;

  /// Returns a shallow copy of this [PeopleView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  PeopleView copyWith({
    List<_i2.DeskInfo>? desks,
    List<_i3.PersonView>? accounts,
    bool? more,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PeopleView',
      'desks': desks.toJson(valueToJson: (v) => v.toJson()),
      'accounts': accounts.toJson(valueToJson: (v) => v.toJson()),
      'more': more,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PeopleView',
      'desks': desks.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'accounts': accounts.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'more': more,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _PeopleViewImpl extends PeopleView {
  _PeopleViewImpl({
    required List<_i2.DeskInfo> desks,
    required List<_i3.PersonView> accounts,
    required bool more,
  }) : super._(
         desks: desks,
         accounts: accounts,
         more: more,
       );

  /// Returns a shallow copy of this [PeopleView]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  PeopleView copyWith({
    List<_i2.DeskInfo>? desks,
    List<_i3.PersonView>? accounts,
    bool? more,
  }) {
    return PeopleView(
      desks: desks ?? this.desks.map((e0) => e0.copyWith()).toList(),
      accounts: accounts ?? this.accounts.map((e0) => e0.copyWith()).toList(),
      more: more ?? this.more,
    );
  }
}
