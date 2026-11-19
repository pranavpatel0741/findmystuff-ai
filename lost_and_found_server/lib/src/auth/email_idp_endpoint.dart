import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import '../generated/protocol.dart';
import '../services/demo_accounts.dart';

/// By extending [EmailIdpBaseEndpoint], the email identity provider endpoints
/// are made available on the server and enable the corresponding sign-in widget
/// on the client.
///
/// With the signUpOpen setting off (a hosted demo with ready-made accounts
/// and no email), signing up and resetting a password are refused here,
/// whatever the app shows: both send a code by email.
class EmailIdpEndpoint extends EmailIdpBaseEndpoint {
  static const closed =
      'Accounts are set up by the desk for this demo. Ask staff for one.';

  @override
  Future<UuidValue> startRegistration(
    Session session, {
    required String email,
  }) {
    if (!signUpOpen(session)) throw SignUpClosed(reason: closed);
    return super.startRegistration(session, email: email);
  }

  @override
  Future<UuidValue> startPasswordReset(
    Session session, {
    required String email,
  }) {
    if (!signUpOpen(session)) throw SignUpClosed(reason: closed);
    return super.startPasswordReset(session, email: email);
  }
}
