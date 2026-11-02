import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import '../services/agent_access.dart';

class UserProfileEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// People signed in to the app only; agent tokens are turned away.
  @override
  Set<Scope> get requiredScopes => {AgentAccess.person};

  Future<UserProfile?> getMyProfile(Session session) async {
    final userIdentifier = session.authenticated?.userIdentifier;
    if (userIdentifier == null) return null;

    final UuidValue authUserId;
    try {
      authUserId = UuidValue.fromString(userIdentifier.toString());
    } catch (_) {
      return null;
    }

    return UserProfile.db.findFirstRow(
      session,
      where: (p) => p.authUserId.equals(authUserId),
    );
  }

  Future<UserProfile> upsertMyProfile(
    Session session, {
    required String name,
    String? fullAddress,
    required String city,
    required String state,
    required String country,
  }) async {
    final userIdentifier = session.authenticated?.userIdentifier;
    if (userIdentifier == null) throw Exception('Unauthorized');

    final UuidValue authUserId;
    try {
      authUserId = UuidValue.fromString(userIdentifier.toString());
    } catch (_) {
      throw Exception('Unauthorized');
    }

    final existing = await UserProfile.db.findFirstRow(
      session,
      where: (p) => p.authUserId.equals(authUserId),
    );

    final profile =
        (existing ??
              UserProfile(
                authUserId: authUserId,
                name: name,
                fullAddress: fullAddress,
                city: city,
                state: state,
                country: country,
              ))
          ..name = name
          ..fullAddress = fullAddress
          ..city = city
          ..state = state
          ..country = country;

    if (existing == null) {
      return UserProfile.db.insertRow(session, profile);
    }
    return UserProfile.db.updateRow(session, profile);
  }
}
