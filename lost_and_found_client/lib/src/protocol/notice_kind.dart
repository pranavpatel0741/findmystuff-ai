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

enum NoticeKind implements _i1.SerializableModel {
  newMatch,
  deskInvite,
  claimApproved,
  claimNotApproved,
  claimEnded,
  backOnShelf,
  pickupReminder,
  claimOpened,
  claimAnswered,
  itemListed,
  listingFailed,
  reportMayMatch,
  pickupOverdue;

  static NoticeKind fromJson(String name) {
    switch (name) {
      case 'newMatch':
        return NoticeKind.newMatch;
      case 'deskInvite':
        return NoticeKind.deskInvite;
      case 'claimApproved':
        return NoticeKind.claimApproved;
      case 'claimNotApproved':
        return NoticeKind.claimNotApproved;
      case 'claimEnded':
        return NoticeKind.claimEnded;
      case 'backOnShelf':
        return NoticeKind.backOnShelf;
      case 'pickupReminder':
        return NoticeKind.pickupReminder;
      case 'claimOpened':
        return NoticeKind.claimOpened;
      case 'claimAnswered':
        return NoticeKind.claimAnswered;
      case 'itemListed':
        return NoticeKind.itemListed;
      case 'listingFailed':
        return NoticeKind.listingFailed;
      case 'reportMayMatch':
        return NoticeKind.reportMayMatch;
      case 'pickupOverdue':
        return NoticeKind.pickupOverdue;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "NoticeKind"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
