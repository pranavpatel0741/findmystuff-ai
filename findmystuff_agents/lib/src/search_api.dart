import 'package:lost_and_found_client/lost_and_found_client.dart';

import 'staff_api.dart';

/// Everything a student's campus agent can ask the FindMyStuff server. The
/// server checks every call against the student's token; nothing here
/// grants anything.
abstract interface class SearchApi {
  Future<LossReportResult> findItems(
    String text,
    List<LossField> fields,
    DateTime? lostAt,
  );
  Future<LossReportResult> searchAgain(int reportId);
  Future<List<AgentReportView>> myReports();
}

/// [SearchApi] over the server's typed client, signed in with the student's
/// agent token.
class ServerpodSearchApi implements SearchApi {
  ServerpodSearchApi(String serverUrl, String token)
    : _endpoint = (Client(
        serverUrl,
      )..authKeyProvider = BearerToken(token)).searchAgent;

  final EndpointSearchAgent _endpoint;

  @override
  Future<LossReportResult> findItems(
    String text,
    List<LossField> fields,
    DateTime? lostAt,
  ) => _endpoint.findItems(text, fields, lostAt);

  @override
  Future<LossReportResult> searchAgain(int reportId) =>
      _endpoint.searchAgain(reportId);

  @override
  Future<List<AgentReportView>> myReports() => _endpoint.myReports();
}
