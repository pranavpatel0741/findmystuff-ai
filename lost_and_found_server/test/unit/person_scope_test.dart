import 'package:lost_and_found_server/src/services/agent_access.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

void main() {
  AuthenticationHandler answering(AuthenticationInfo? info) =>
      (session, key) async => info;

  // The handler never looks at the session; any value will do.
  final session = _NoSession();

  test('an app sign-in is a person, whatever scopes it started with', () async {
    final info = await withPersonScope(
      answering(AuthenticationInfo('user-1', {Scope.admin}, authId: 'a')),
    )(session, 'jwt');
    expect(info!.scopes, {Scope.admin, AgentAccess.person});
    expect(info.userIdentifier, 'user-1');
    expect(info.authId, 'a');
  });

  test('an agent token is never a person', () async {
    for (final scopes in [
      {Scope.admin, AgentAccess.staff},
      {AgentAccess.search},
    ]) {
      final info = await withPersonScope(
        answering(AuthenticationInfo('user-1', scopes, authId: 'a')),
      )(session, 'agent-token');
      expect(info!.scopes, scopes);
      expect(info.scopes, isNot(contains(AgentAccess.person)));
    }
  });

  test('an unknown token stays unknown', () async {
    expect(await withPersonScope(answering(null))(session, 'x'), isNull);
  });
}

class _NoSession implements Session {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
