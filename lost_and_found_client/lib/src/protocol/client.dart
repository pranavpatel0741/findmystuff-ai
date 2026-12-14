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
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _i1;
import 'package:serverpod_client/serverpod_client.dart' as _i2;
import 'dart:async' as _i3;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i4;
import 'package:lost_and_found_client/src/protocol/claim_queue_entry.dart'
    as _i5;
import 'package:lost_and_found_client/src/protocol/evidence_packet.dart' as _i6;
import 'package:lost_and_found_client/src/protocol/claim_photos.dart' as _i7;
import 'package:lost_and_found_client/src/protocol/pickup_view.dart' as _i8;
import 'package:lost_and_found_client/src/protocol/report_view.dart' as _i9;
import 'package:lost_and_found_client/src/protocol/report_matches.dart' as _i10;
import 'package:lost_and_found_client/src/protocol/staff_desks.dart' as _i11;
import 'package:lost_and_found_client/src/protocol/people_view.dart' as _i12;
import 'package:lost_and_found_client/src/protocol/admin_overview.dart' as _i13;
import 'package:lost_and_found_client/src/protocol/admin_item_view.dart'
    as _i14;
import 'package:lost_and_found_client/src/protocol/item_photos.dart' as _i15;
import 'package:lost_and_found_client/src/protocol/inventory_search.dart'
    as _i16;
import 'package:lost_and_found_client/src/protocol/match_note.dart' as _i17;
import 'package:lost_and_found_client/src/protocol/retention_report.dart'
    as _i18;
import 'package:lost_and_found_client/src/protocol/agent_token_created.dart'
    as _i19;
import 'package:lost_and_found_client/src/protocol/agent_kind.dart' as _i20;
import 'package:lost_and_found_client/src/protocol/agent_token.dart' as _i21;
import 'package:lost_and_found_client/src/protocol/challenge_view.dart' as _i22;
import 'package:lost_and_found_client/src/protocol/claim_view.dart' as _i23;
import 'package:lost_and_found_client/src/protocol/desk_invite_view.dart'
    as _i24;
import 'package:lost_and_found_client/src/protocol/desk_info.dart' as _i25;
import 'package:lost_and_found_client/src/protocol/google_place_prediction.dart'
    as _i26;
import 'package:lost_and_found_client/src/protocol/google_place_details.dart'
    as _i27;
import 'package:lost_and_found_client/src/protocol/intake_flag.dart' as _i28;
import 'package:lost_and_found_client/src/protocol/item_summary.dart' as _i29;
import 'package:lost_and_found_client/src/protocol/notice_view.dart' as _i30;
import 'package:lost_and_found_client/src/protocol/loss_report_result.dart'
    as _i31;
import 'package:lost_and_found_client/src/protocol/loss_field.dart' as _i32;
import 'package:lost_and_found_client/src/protocol/agent_report_view.dart'
    as _i33;
import 'package:lost_and_found_client/src/protocol/loss_report.dart' as _i34;
import 'package:lost_and_found_client/src/protocol/agent_item_view.dart'
    as _i35;
import 'package:lost_and_found_client/src/protocol/agent_claim_view.dart'
    as _i36;
import 'package:lost_and_found_client/src/protocol/user_profile.dart' as _i37;
import 'protocol.dart' as _i38;

/// By extending [EmailIdpBaseEndpoint], the email identity provider endpoints
/// are made available on the server and enable the corresponding sign-in widget
/// on the client.
///
/// With the signUpOpen setting off (a hosted demo with ready-made accounts
/// and no email), signing up and resetting a password are refused here,
/// whatever the app shows: both send a code by email.
/// {@category Endpoint}
class EndpointEmailIdp extends _i1.EndpointEmailIdpBase {
  EndpointEmailIdp(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  @override
  _i3.Future<_i2.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_i2.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

  @override
  _i3.Future<_i2.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_i2.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

  /// Logs in the user and returns a new session.
  ///
  /// Throws an [EmailAccountLoginException] in case of errors, with reason:
  /// - [EmailAccountLoginExceptionReason.invalidCredentials] if the email or
  ///   password is incorrect.
  /// - [EmailAccountLoginExceptionReason.tooManyAttempts] if there have been
  ///   too many failed login attempts.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _i3.Future<_i4.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_i4.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _i3.Future<String> verifyRegistrationCode({
    required _i2.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyRegistrationCode',
    {
      'accountRequestId': accountRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a new account registration, creating a new auth user with a
  /// profile and attaching the given email account to it.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [registrationToken]
  ///   is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  ///
  /// Returns a session for the newly created user.
  @override
  _i3.Future<_i4.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_i4.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
    },
  );

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _i3.Future<String> verifyPasswordResetCode({
    required _i2.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyPasswordResetCode',
    {
      'passwordResetRequestId': passwordResetRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _i3.Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) => caller.callServerEndpoint<void>(
    'emailIdp',
    'finishPasswordReset',
    {
      'finishPasswordResetToken': finishPasswordResetToken,
      'newPassword': newPassword,
    },
  );
}

/// By extending [RefreshJwtTokensEndpoint], the JWT token refresh endpoint
/// is made available on the server and enables automatic token refresh on the client.
/// {@category Endpoint}
class EndpointJwtRefresh extends _i4.EndpointRefreshJwtTokens {
  EndpointJwtRefresh(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'jwtRefresh';

  /// Creates a new token pair for the given [refreshToken].
  ///
  /// Can throw the following exceptions:
  /// -[RefreshTokenMalformedException]: refresh token is malformed and could
  ///   not be parsed. Not expected to happen for tokens issued by the server.
  /// -[RefreshTokenNotFoundException]: refresh token is unknown to the server.
  ///   Either the token was deleted or generated by a different server.
  /// -[RefreshTokenExpiredException]: refresh token has expired. Will happen
  ///   only if it has not been used within configured `refreshTokenLifetime`.
  /// -[RefreshTokenInvalidSecretException]: refresh token is incorrect, meaning
  ///   it does not refer to the current secret refresh token. This indicates
  ///   either a malfunctioning client or a malicious attempt by someone who has
  ///   obtained the refresh token. In this case the underlying refresh token
  ///   will be deleted, and access to it will expire fully when the last access
  ///   token is elapsed.
  ///
  /// This endpoint is unauthenticated, meaning the client won't include any
  /// authentication information with the call.
  @override
  _i3.Future<_i4.AuthSuccess> refreshAccessToken({
    required String refreshToken,
  }) => caller.callServerEndpoint<_i4.AuthSuccess>(
    'jwtRefresh',
    'refreshAccessToken',
    {'refreshToken': refreshToken},
    authenticated: false,
  );
}

/// Claim review for lost-and-found staff. Only accounts with the admin scope
/// (granted from the admin email list) can call any of this.
/// {@category Endpoint}
class EndpointAdmin extends _i2.EndpointRef {
  EndpointAdmin(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'admin';

  /// Claims on items at the caller's desk, or every desk with [allDesks].
  _i3.Future<List<_i5.ClaimQueueEntry>> claimQueue({bool? allDesks}) =>
      caller.callServerEndpoint<List<_i5.ClaimQueueEntry>>(
        'admin',
        'claimQueue',
        {'allDesks': allDesks},
      );

  /// Everything about a claim, for the desk holding its item.
  _i3.Future<_i6.EvidencePacket> evidencePacket(int claimId) =>
      caller.callServerEndpoint<_i6.EvidencePacket>(
        'admin',
        'evidencePacket',
        {'claimId': claimId},
      );

  /// The claimant's own photo and their loss report's photo, for the desk
  /// holding the item.
  _i3.Future<_i7.ClaimPhotos> claimPhotos(int claimId) =>
      caller.callServerEndpoint<_i7.ClaimPhotos>(
        'admin',
        'claimPhotos',
        {'claimId': claimId},
      );

  /// Signs a release. [possessionProof]: the claimant showed it was theirs
  /// in person (the device unlocked, the serial matched a receipt).
  _i3.Future<void> release(
    int claimId, {
    required bool possessionProof,
    String? reason,
  }) => caller.callServerEndpoint<void>(
    'admin',
    'release',
    {
      'claimId': claimId,
      'possessionProof': possessionProof,
      'reason': reason,
    },
  );

  _i3.Future<void> reject(
    int claimId, {
    String? reason,
  }) => caller.callServerEndpoint<void>(
    'admin',
    'reject',
    {
      'claimId': claimId,
      'reason': reason,
    },
  );

  /// The item waiting for the pickup code the person at the counter shows,
  /// or null. Never the code of any item.
  _i3.Future<_i8.PickupView?> pickup(String code) =>
      caller.callServerEndpoint<_i8.PickupView?>(
        'admin',
        'pickup',
        {'code': code},
      );

  /// Hands over the item waiting for [code]: the owner showed it at the
  /// desk holding the item.
  _i3.Future<_i8.PickupView> handOver(String code) =>
      caller.callServerEndpoint<_i8.PickupView>(
        'admin',
        'handOver',
        {'code': code},
      );

  /// Lets the claimant try once more, started in person.
  _i3.Future<void> allowRetry(int claimId) => caller.callServerEndpoint<void>(
    'admin',
    'allowRetry',
    {'claimId': claimId},
  );

  /// Open loss reports, newest first. People only, like everything here.
  _i3.Future<List<_i9.ReportView>> openReports() =>
      caller.callServerEndpoint<List<_i9.ReportView>>(
        'admin',
        'openReports',
        {},
      );

  /// A loss report and the items it was shown, with match notes: which of
  /// the seeker's words each item's record agrees with. Staff-only.
  _i3.Future<_i10.ReportMatches> reportMatches(int reportId) =>
      caller.callServerEndpoint<_i10.ReportMatches>(
        'admin',
        'reportMatches',
        {'reportId': reportId},
      );

  /// The open loss reports that may be for item [itemId]: whether the desk
  /// has a match for what it logged. Staff who see the item only.
  _i3.Future<List<_i9.ReportView>> itemReports(int itemId) =>
      caller.callServerEndpoint<List<_i9.ReportView>>(
        'admin',
        'itemReports',
        {'itemId': itemId},
      );

  /// The desks staff can pick from, and the one the caller works at.
  _i3.Future<_i11.StaffDesks> desks() =>
      caller.callServerEndpoint<_i11.StaffDesks>(
        'admin',
        'desks',
        {},
      );

  /// Every open desk and the accounts with their roles, read-only: the
  /// People & desks page. Accounts and roles come from the server's
  /// settings; nobody can change them from the app.
  _i3.Future<_i12.PeopleView> people() =>
      caller.callServerEndpoint<_i12.PeopleView>(
        'admin',
        'people',
        {},
      );

  /// Counts for the caller's desk, or every desk with [allDesks]. Open loss
  /// reports are counted across every desk.
  _i3.Future<_i13.AdminOverview> overview({bool? allDesks}) =>
      caller.callServerEndpoint<_i13.AdminOverview>(
        'admin',
        'overview',
        {'allDesks': allDesks},
      );

  /// [filter]: "received", "flagged", "disposal", or "all". Items at the
  /// caller's desk, or every desk with [allDesks].
  _i3.Future<List<_i14.AdminItemView>> items(
    String filter, {
    bool? allDesks,
  }) => caller.callServerEndpoint<List<_i14.AdminItemView>>(
    'admin',
    'items',
    {
      'filter': filter,
      'allDesks': allDesks,
    },
  );

  _i3.Future<_i14.AdminItemView> item(int itemId) =>
      caller.callServerEndpoint<_i14.AdminItemView>(
        'admin',
        'item',
        {'itemId': itemId},
      );

  /// The sharp photos of an item, for the desk holding it. An assistant
  /// never gets them: it cannot call this endpoint.
  _i3.Future<_i15.ItemPhotos> itemPhotos(int itemId) =>
      caller.callServerEndpoint<_i15.ItemPhotos>(
        'admin',
        'itemPhotos',
        {'itemId': itemId},
      );

  /// Searches every desk's inventory by words (keys, black wallet, #12),
  /// then by AI for the words or a [photo] (base64 JPEG) of one like it.
  _i3.Future<_i16.InventorySearch> searchInventory(
    String text, {
    String? photo,
  }) => caller.callServerEndpoint<_i16.InventorySearch>(
    'admin',
    'searchInventory',
    {
      'text': text,
      'photo': photo,
    },
  );

  /// Asks the owner of a loss report to come to the desk about an item it
  /// was shown and the desk holds. They see which item and desk, nothing
  /// from the record.
  _i3.Future<_i10.ReportMatches> inviteToDesk(
    int reportId,
    int itemId,
  ) => caller.callServerEndpoint<_i10.ReportMatches>(
    'admin',
    'inviteToDesk',
    {
      'reportId': reportId,
      'itemId': itemId,
    },
  );

  /// What someone at the counter said about an item, set against the
  /// desk's record before staff show them anything.
  _i3.Future<List<_i17.MatchNote>> checkDescription(
    int itemId,
    String text,
  ) => caller.callServerEndpoint<List<_i17.MatchNote>>(
    'admin',
    'checkDescription',
    {
      'itemId': itemId,
      'text': text,
    },
  );

  /// Hands an item to its owner at the counter with no claim in the app,
  /// signed by the staff member: they described it first and staff checked
  /// their photo ID.
  _i3.Future<_i14.AdminItemView> returnInPerson(
    int itemId, {
    required String ownerName,
    String? ownerContact,
    required String described,
    required bool idChecked,
  }) => caller.callServerEndpoint<_i14.AdminItemView>(
    'admin',
    'returnInPerson',
    {
      'itemId': itemId,
      'ownerName': ownerName,
      'ownerContact': ownerContact,
      'described': described,
      'idChecked': idChecked,
    },
  );

  /// Puts an item nobody collected by its date back on the shelf.
  _i3.Future<void> putBackOnShelf(int claimId) =>
      caller.callServerEndpoint<void>(
        'admin',
        'putBackOnShelf',
        {'claimId': claimId},
      );

  /// The photo on a loss report, for a desk it was shown an item from.
  _i3.Future<String?> reportPhoto(int reportId) =>
      caller.callServerEndpoint<String?>(
        'admin',
        'reportPhoto',
        {'reportId': reportId},
      );

  _i3.Future<_i14.AdminItemView> setBin(
    int itemId,
    String? bin,
  ) => caller.callServerEndpoint<_i14.AdminItemView>(
    'admin',
    'setBin',
    {
      'itemId': itemId,
      'bin': bin,
    },
  );

  /// Sends an item to another desk, which then holds it. Only staff at the
  /// desk holding it can.
  _i3.Future<_i14.AdminItemView> moveItem(
    int itemId,
    int deskId,
  ) => caller.callServerEndpoint<_i14.AdminItemView>(
    'admin',
    'moveItem',
    {
      'itemId': itemId,
      'deskId': deskId,
    },
  );

  /// Records a detail staff wrote down from the item itself, asked about as
  /// a [kind] question (contents, marking, attachment, damage, writing,
  /// brand or other). People only: no assistant can change what proves
  /// ownership.
  _i3.Future<_i14.AdminItemView> addPrivateDetail(
    int itemId,
    String kind,
    String detail,
  ) => caller.callServerEndpoint<_i14.AdminItemView>(
    'admin',
    'addPrivateDetail',
    {
      'itemId': itemId,
      'kind': kind,
      'detail': detail,
    },
  );

  /// Records what staff found on the item about a detail the intake check
  /// could not confirm ([source] "mark" or "writing", its [index]):
  /// [present] keeps it for ownership questions, otherwise it is removed
  /// from them. Only the desk holding the item can.
  _i3.Future<_i14.AdminItemView> decideDetail(
    int itemId,
    String source,
    int index,
    bool present,
  ) => caller.callServerEndpoint<_i14.AdminItemView>(
    'admin',
    'decideDetail',
    {
      'itemId': itemId,
      'source': source,
      'index': index,
      'present': present,
    },
  );

  /// Runs the intake check on an item again, in the background.
  _i3.Future<void> recheckDetails(int itemId) =>
      caller.callServerEndpoint<void>(
        'admin',
        'recheckDetails',
        {'itemId': itemId},
      );

  _i3.Future<_i14.AdminItemView> removePrivateDetail(
    int itemId,
    int detailId,
  ) => caller.callServerEndpoint<_i14.AdminItemView>(
    'admin',
    'removePrivateDetail',
    {
      'itemId': itemId,
      'detailId': detailId,
    },
  );

  /// Runs the intake pipeline again for an item stuck in received.
  _i3.Future<void> retryPipeline(int itemId) => caller.callServerEndpoint<void>(
    'admin',
    'retryPipeline',
    {'itemId': itemId},
  );

  /// Records that staff disposed of an item, and purges its photos and
  /// sealed detail.
  _i3.Future<void> disposeItem(
    int itemId, {
    String? note,
  }) => caller.callServerEndpoint<void>(
    'admin',
    'disposeItem',
    {
      'itemId': itemId,
      'note': note,
    },
  );

  /// Items as CSV: the export allow-list's columns only.
  _i3.Future<String> exportItemsCsv() => caller.callServerEndpoint<String>(
    'admin',
    'exportItemsCsv',
    {},
  );

  /// Runs the retention policy now instead of waiting for the daily run.
  _i3.Future<_i18.RetentionReport> runRetention() =>
      caller.callServerEndpoint<_i18.RetentionReport>(
        'admin',
        'runRetention',
        {},
      );
}

/// Connecting an AI assistant: a person signed in to the app creates a
/// token for it, sees their tokens, and revokes one. An assistant can never
/// create or revoke tokens itself.
/// {@category Endpoint}
class EndpointAgentAccess extends _i2.EndpointRef {
  EndpointAgentAccess(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'agentAccess';

  /// A new token for an assistant named [label], valid for [days] (at most
  /// 30). The secret is in the result, shown this once.
  _i3.Future<_i19.AgentTokenCreated> createToken(
    _i20.AgentKind kind,
    String label,
    int days,
  ) => caller.callServerEndpoint<_i19.AgentTokenCreated>(
    'agentAccess',
    'createToken',
    {
      'kind': kind,
      'label': label,
      'days': days,
    },
  );

  _i3.Future<List<_i21.AgentToken>> myTokens() =>
      caller.callServerEndpoint<List<_i21.AgentToken>>(
        'agentAccess',
        'myTokens',
        {},
      );

  _i3.Future<void> revokeToken(_i2.UuidValue id) =>
      caller.callServerEndpoint<void>(
        'agentAccess',
        'revokeToken',
        {'id': id},
      );
}

/// A claimant proving an item is theirs: open a claim on an item from one
/// of your searches, answer its questions, and see where it stands.
/// {@category Endpoint}
class EndpointClaim extends _i2.EndpointRef {
  EndpointClaim(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'claim';

  _i3.Future<_i22.ChallengeView> openClaim(
    int reportId,
    int itemId,
  ) => caller.callServerEndpoint<_i22.ChallengeView>(
    'claim',
    'openClaim',
    {
      'reportId': reportId,
      'itemId': itemId,
    },
  );

  _i3.Future<_i23.ClaimView> answerChallenge(
    int claimId,
    List<String> answers,
  ) => caller.callServerEndpoint<_i23.ClaimView>(
    'claim',
    'answerChallenge',
    {
      'claimId': claimId,
      'answers': answers,
    },
  );

  /// Adds the caller's own old photo of the item to their claim, for staff
  /// to weigh. Optional, one per claim, before a decision. The original
  /// file keeps the date it was taken; the photo never leaves the server.
  _i3.Future<void> addOwnerPhoto(
    int claimId,
    String photo,
  ) => caller.callServerEndpoint<void>(
    'claim',
    'addOwnerPhoto',
    {
      'claimId': claimId,
      'photo': photo,
    },
  );

  /// The questions of one of the caller's claims still waiting for
  /// answers, to come back to it later.
  _i3.Future<_i22.ChallengeView> myChallenge(int claimId) =>
      caller.callServerEndpoint<_i22.ChallengeView>(
        'claim',
        'myChallenge',
        {'claimId': claimId},
      );

  _i3.Future<List<_i23.ClaimView>> myClaims() =>
      caller.callServerEndpoint<List<_i23.ClaimView>>(
        'claim',
        'myClaims',
        {},
      );

  /// Desks that think they may have the caller's item: claim it from the
  /// report, or go to the desk.
  _i3.Future<List<_i24.DeskInviteView>> deskInvites() =>
      caller.callServerEndpoint<List<_i24.DeskInviteView>>(
        'claim',
        'deskInvites',
        {},
      );

  /// Whether the caller can review claims, so the app can show the screen.
  _i3.Future<bool> isAdmin() => caller.callServerEndpoint<bool>(
    'claim',
    'isAdmin',
    {},
  );
}

/// The lost-and-found desks, for anyone: where to hand in something found
/// and where to collect it. Open without signing in, like a sign on the
/// wall; it holds nothing about items or people.
/// {@category Endpoint}
class EndpointDesks extends _i2.EndpointRef {
  EndpointDesks(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'desks';

  _i3.Future<List<_i25.DeskInfo>> list() =>
      caller.callServerEndpoint<List<_i25.DeskInfo>>(
        'desks',
        'list',
        {},
      );
}

/// Address suggestions for the profile form, through the server so the
/// Maps key never reaches the browser.
/// {@category Endpoint}
class EndpointGooglePlaces extends _i2.EndpointRef {
  EndpointGooglePlaces(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'googlePlaces';

  _i3.Future<List<_i26.GooglePlacePrediction>> search(String input) =>
      caller.callServerEndpoint<List<_i26.GooglePlacePrediction>>(
        'googlePlaces',
        'search',
        {'input': input},
      );

  _i3.Future<_i27.GooglePlaceDetails> getDetails(String placeId) =>
      caller.callServerEndpoint<_i27.GooglePlaceDetails>(
        'googlePlaces',
        'getDetails',
        {'placeId': placeId},
      );
}

/// Desk intake: someone brings a found item to a lost-and-found desk, and
/// staff there log it with photos, a category tap, one-tap flags and where
/// it was found, plus anything the finder told them. The desk then holds
/// the item. Vision, blur and publication run afterwards in the background
/// (IntakeVisionCall), so the desk never waits for them; until then the
/// item is `received` and invisible to seekers.
/// {@category Endpoint}
class EndpointIntake extends _i2.EndpointRef {
  EndpointIntake(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'intake';

  _i3.Future<int> submitFound({
    required List<String> photos,
    required String category,
    required List<_i28.IntakeFlag> flags,
    required String location,
    int? intakeMillis,
    String? contentsPhoto,
    String? finderNote,
    String? finderEmail,
  }) => caller.callServerEndpoint<int>(
    'intake',
    'submitFound',
    {
      'photos': photos,
      'category': category,
      'flags': flags,
      'location': location,
      'intakeMillis': intakeMillis,
      'contentsPhoto': contentsPhoto,
      'finderNote': finderNote,
      'finderEmail': finderEmail,
    },
  );
}

/// Found items, as a signed-in user may see them: an [ItemSummary] (I1),
/// read through a claimant-scoped [ScopedSession].
///
/// Read-only on purpose: a found item changes state only through desk
/// intake (IntakeEndpoint), the intake pipeline and the staff console, all
/// audited (I6). Searching is SearchEndpoint.
/// {@category Endpoint}
class EndpointItems extends _i2.EndpointRef {
  EndpointItems(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'items';

  /// One item's summary by id.
  _i3.Future<_i29.ItemSummary?> getById(int id) =>
      caller.callServerEndpoint<_i29.ItemSummary?>(
        'items',
        'getById',
        {'id': id},
      );
}

/// Your own inbox: notices about your reports, claims and, for desk staff,
/// your desk's items. Each person sees only their own.
/// {@category Endpoint}
class EndpointNotices extends _i2.EndpointRef {
  EndpointNotices(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'notices';

  /// Your newest notices, newest first.
  _i3.Future<List<_i30.NoticeView>> mine() =>
      caller.callServerEndpoint<List<_i30.NoticeView>>(
        'notices',
        'mine',
        {},
      );

  _i3.Future<int> unreadCount() => caller.callServerEndpoint<int>(
    'notices',
    'unreadCount',
    {},
  );

  /// Marks your notices [ids] read. Anyone else's ids are ignored.
  _i3.Future<void> markRead(List<int> ids) => caller.callServerEndpoint<void>(
    'notices',
    'markRead',
    {'ids': ids},
  );

  _i3.Future<void> markAllRead() => caller.callServerEndpoint<void>(
    'notices',
    'markAllRead',
    {},
  );

  /// Your new notices as they arrive, on whichever server raised them, for
  /// [watchFor]; then it ends and the app watches again.
  _i3.Stream<_i30.NoticeView> watch() =>
      caller.callStreamingServerEndpoint<
        _i3.Stream<_i30.NoticeView>,
        _i30.NoticeView
      >(
        'notices',
        'watch',
        {},
        {},
      );
}

/// What a student's campus agent may do, over A2A: search handed-in items as
/// that student, search one of their reports again, and list their reports.
///
/// The same search as in the app: it files a loss report as the student,
/// counts towards their reports-per-day limit, is recorded (I6), and
/// returns only public summaries in intake-date order with no scores (I1,
/// I2). Claiming, and answering the questions, happen only in the app.
/// {@category Endpoint}
class EndpointSearchAgent extends _i2.EndpointRef {
  EndpointSearchAgent(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'searchAgent';

  _i3.Future<_i31.LossReportResult> findItems(
    String text,
    List<_i32.LossField> fields,
    DateTime? lostAt,
  ) => caller.callServerEndpoint<_i31.LossReportResult>(
    'searchAgent',
    'findItems',
    {
      'text': text,
      'fields': fields,
      'lostAt': lostAt,
    },
  );

  _i3.Future<_i31.LossReportResult> searchAgain(int reportId) =>
      caller.callServerEndpoint<_i31.LossReportResult>(
        'searchAgent',
        'searchAgain',
        {'reportId': reportId},
      );

  _i3.Future<List<_i33.AgentReportView>> myReports() =>
      caller.callServerEndpoint<List<_i33.AgentReportView>>(
        'searchAgent',
        'myReports',
        {},
      );
}

/// The seeker's search: describe what you lost (sure or not sure of each
/// detail, optionally a photo of one like it) and get back the published
/// found items that could be it, in intake-date order, with no scores.
/// {@category Endpoint}
class EndpointSearch extends _i2.EndpointRef {
  EndpointSearch(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'search';

  _i3.Future<_i31.LossReportResult> fileLossReport({
    required String text,
    required List<_i32.LossField> fields,
    String? photo,
    DateTime? lostAt,
  }) => caller.callServerEndpoint<_i31.LossReportResult>(
    'search',
    'fileLossReport',
    {
      'text': text,
      'fields': fields,
      'photo': photo,
      'lostAt': lostAt,
    },
  );

  /// Runs one of the caller's own reports again, against what is listed
  /// now.
  _i3.Future<_i31.LossReportResult> searchAgain(int reportId) =>
      caller.callServerEndpoint<_i31.LossReportResult>(
        'search',
        'searchAgain',
        {'reportId': reportId},
      );

  _i3.Future<List<_i34.LossReport>> myLossReports() =>
      caller.callServerEndpoint<List<_i34.LossReport>>(
        'search',
        'myLossReports',
        {},
      );

  /// Stops re-matching one of the caller's reports: they found it, or gave
  /// up.
  _i3.Future<void> closeLossReport(int reportId) =>
      caller.callServerEndpoint<void>(
        'search',
        'closeLossReport',
        {'reportId': reportId},
      );
}

/// What a staff member's AI assistant may do, over MCP: read the queue,
/// items and claims, set a bin, retry listing an item, and close a claim
/// nobody answered. Every change is audited as that staff member.
///
/// It cannot release, dispose of, export or run retention: those exist only
/// on AdminEndpoint, which agent tokens cannot call (I4).
///
/// Sealed detail and claimant answers go to the assistant, and so to an
/// outside AI company, only when the server setting agentShareSealedDetail
/// is "true". By default it gets statuses, counts, categories, places and
/// bins.
/// {@category Endpoint}
class EndpointStaffAgent extends _i2.EndpointRef {
  EndpointStaffAgent(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'staffAgent';

  _i3.Future<_i13.AdminOverview> overview() =>
      caller.callServerEndpoint<_i13.AdminOverview>(
        'staffAgent',
        'overview',
        {},
      );

  /// [filter]: "received", "flagged", "disposal" or "all".
  _i3.Future<List<_i35.AgentItemView>> items(String filter) =>
      caller.callServerEndpoint<List<_i35.AgentItemView>>(
        'staffAgent',
        'items',
        {'filter': filter},
      );

  _i3.Future<_i35.AgentItemView> item(int itemId) =>
      caller.callServerEndpoint<_i35.AgentItemView>(
        'staffAgent',
        'item',
        {'itemId': itemId},
      );

  /// Claims at the caller's desk. Never who the claimant is: the console's
  /// queue names them for staff, so only these fields are passed on.
  _i3.Future<List<_i5.ClaimQueueEntry>> claimQueue() =>
      caller.callServerEndpoint<List<_i5.ClaimQueueEntry>>(
        'staffAgent',
        'claimQueue',
        {},
      );

  /// Where a claim stands and how strong its evidence is. Never who the
  /// claimant is.
  _i3.Future<_i36.AgentClaimView> claimStatus(int claimId) =>
      caller.callServerEndpoint<_i36.AgentClaimView>(
        'staffAgent',
        'claimStatus',
        {'claimId': claimId},
      );

  _i3.Future<_i35.AgentItemView> setBin(
    int itemId,
    String bin,
  ) => caller.callServerEndpoint<_i35.AgentItemView>(
    'staffAgent',
    'setBin',
    {
      'itemId': itemId,
      'bin': bin,
    },
  );

  /// Runs listing again for an item stuck before it was listed.
  _i3.Future<void> retryListing(int itemId) => caller.callServerEndpoint<void>(
    'staffAgent',
    'retryListing',
    {'itemId': itemId},
  );

  /// Closes a claim whose claimant never answered the questions. Any other
  /// claim is refused: those decisions belong to a person in the console.
  _i3.Future<void> closeUnansweredClaim(
    int claimId,
    String? reason,
  ) => caller.callServerEndpoint<void>(
    'staffAgent',
    'closeUnansweredClaim',
    {
      'claimId': claimId,
      'reason': reason,
    },
  );
}

/// {@category Endpoint}
class EndpointUserProfile extends _i2.EndpointRef {
  EndpointUserProfile(_i2.EndpointCaller caller) : super(caller);

  @override
  String get name => 'userProfile';

  _i3.Future<_i37.UserProfile?> getMyProfile() =>
      caller.callServerEndpoint<_i37.UserProfile?>(
        'userProfile',
        'getMyProfile',
        {},
      );

  _i3.Future<_i37.UserProfile> upsertMyProfile({
    required String name,
    String? fullAddress,
    required String city,
    required String state,
    required String country,
  }) => caller.callServerEndpoint<_i37.UserProfile>(
    'userProfile',
    'upsertMyProfile',
    {
      'name': name,
      'fullAddress': fullAddress,
      'city': city,
      'state': state,
      'country': country,
    },
  );
}

class Modules {
  Modules(Client client) {
    serverpod_auth_idp = _i1.Caller(client);
    serverpod_auth_core = _i4.Caller(client);
  }

  late final _i1.Caller serverpod_auth_idp;

  late final _i4.Caller serverpod_auth_core;
}

class Client extends _i2.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    @Deprecated(
      'Use authKeyProvider instead. This will be removed in future releases.',
    )
    super.authenticationKeyManager,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _i2.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_i2.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
  }) : super(
         host,
         _i38.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
       ) {
    emailIdp = EndpointEmailIdp(this);
    jwtRefresh = EndpointJwtRefresh(this);
    admin = EndpointAdmin(this);
    agentAccess = EndpointAgentAccess(this);
    claim = EndpointClaim(this);
    desks = EndpointDesks(this);
    googlePlaces = EndpointGooglePlaces(this);
    intake = EndpointIntake(this);
    items = EndpointItems(this);
    notices = EndpointNotices(this);
    searchAgent = EndpointSearchAgent(this);
    search = EndpointSearch(this);
    staffAgent = EndpointStaffAgent(this);
    userProfile = EndpointUserProfile(this);
    modules = Modules(this);
  }

  late final EndpointEmailIdp emailIdp;

  late final EndpointJwtRefresh jwtRefresh;

  late final EndpointAdmin admin;

  late final EndpointAgentAccess agentAccess;

  late final EndpointClaim claim;

  late final EndpointDesks desks;

  late final EndpointGooglePlaces googlePlaces;

  late final EndpointIntake intake;

  late final EndpointItems items;

  late final EndpointNotices notices;

  late final EndpointSearchAgent searchAgent;

  late final EndpointSearch search;

  late final EndpointStaffAgent staffAgent;

  late final EndpointUserProfile userProfile;

  late final Modules modules;

  @override
  Map<String, _i2.EndpointRef> get endpointRefLookup => {
    'emailIdp': emailIdp,
    'jwtRefresh': jwtRefresh,
    'admin': admin,
    'agentAccess': agentAccess,
    'claim': claim,
    'desks': desks,
    'googlePlaces': googlePlaces,
    'intake': intake,
    'items': items,
    'notices': notices,
    'searchAgent': searchAgent,
    'search': search,
    'staffAgent': staffAgent,
    'userProfile': userProfile,
  };

  @override
  Map<String, _i2.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}
