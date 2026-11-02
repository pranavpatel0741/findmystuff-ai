import 'package:lost_and_found_client/lost_and_found_client.dart';

/// Everything a staff member's AI assistant can ask the FindMyStuff server.
/// This is only the list of calls: the server checks every one against the
/// caller's token (scopes, seal, audit), so nothing here grants anything.
abstract interface class StaffApi {
  Future<AdminOverview> overview();
  Future<List<AgentItemView>> items(String filter);
  Future<AgentItemView> item(int itemId);
  Future<List<ClaimQueueEntry>> claimQueue();
  Future<AgentClaimView> claimStatus(int claimId);
  Future<AgentItemView> setBin(int itemId, String bin);
  Future<void> retryListing(int itemId);
  Future<void> closeUnansweredClaim(int claimId, String? reason);
}

/// [StaffApi] over the server's typed client, signed in with the staff
/// member's agent token.
class ServerpodStaffApi implements StaffApi {
  ServerpodStaffApi(String serverUrl, String token)
    : _endpoint = (Client(
        serverUrl,
      )..authKeyProvider = BearerToken(token)).staffAgent;

  final EndpointStaffAgent _endpoint;

  @override
  Future<AdminOverview> overview() => _endpoint.overview();

  @override
  Future<List<AgentItemView>> items(String filter) => _endpoint.items(filter);

  @override
  Future<AgentItemView> item(int itemId) => _endpoint.item(itemId);

  @override
  Future<List<ClaimQueueEntry>> claimQueue() => _endpoint.claimQueue();

  @override
  Future<AgentClaimView> claimStatus(int claimId) =>
      _endpoint.claimStatus(claimId);

  @override
  Future<AgentItemView> setBin(int itemId, String bin) =>
      _endpoint.setBin(itemId, bin);

  @override
  Future<void> retryListing(int itemId) => _endpoint.retryListing(itemId);

  @override
  Future<void> closeUnansweredClaim(int claimId, String? reason) =>
      _endpoint.closeUnansweredClaim(claimId, reason);
}

/// A fixed agent token, sent as a bearer header on every call.
class BearerToken implements ClientAuthKeyProvider {
  BearerToken(this._token);
  final String _token;

  @override
  Future<String?> get authHeaderValue async => 'Bearer $_token';
}
