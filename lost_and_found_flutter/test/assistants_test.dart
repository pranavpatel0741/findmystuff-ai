import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/widgets/agent_access_panel.dart';

import 'support/fakes.dart';

/// Connecting a staff AI assistant (MCP), from the profile: its token is
/// shown once, and it can be revoked.
void main() {
  late FakeApi api;

  setUp(() async {
    final server = await fakeServer();
    await server.signIn();
  });

  Future<void> open(WidgetTester tester) => showPage(
    tester,
    const Scaffold(body: AgentAccessPanel(kind: AgentKind.staff)),
  );

  group('Assistants', () {
    setUp(() => api = useFakeApi());

    testWidgets('lists the staff assistants only', (tester) async {
      api.tokens = [
        agentToken('Claude Desktop'),
        agentToken('Campus agent', kind: AgentKind.search),
      ];
      await open(tester);

      expect(find.text('AI assistant for staff'), findsOneWidget);
      expect(find.text('Claude Desktop'), findsOneWidget);
      expect(find.text('Campus agent'), findsNothing);
      expect(
        find.text('Last used 2026-11-20 · expires 2026-11-27'),
        findsOneWidget,
      );
    });

    testWidgets('connecting one shows its token once, to copy', (
      tester,
    ) async {
      final copied = watchClipboard(tester);
      await open(tester);
      expect(find.text('No assistants connected.'), findsOneWidget);

      await tester.tap(find.text('Connect an assistant'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Name'),
        'Desk laptop',
      );
      await tester.tap(find.text('7 days'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('30 days').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();

      expect(api.calls, contains('createAgentToken(staff, Desk laptop, 30)'));
      expect(find.text('Copy it now'), findsOneWidget);
      expect(find.text('fms_test_0123456789'), findsOneWidget);
      expect(find.textContaining('FINDMYSTUFF_TOKEN'), findsOneWidget);

      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(copied, ['fms_test_0123456789']);
      expect(find.text('Copied'), findsOneWidget);

      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Copy it now'), findsNothing);
      expect(find.text('Desk laptop'), findsOneWidget);
    });

    testWidgets('cancelling creates nothing', (tester) async {
      await open(tester);
      await tester.tap(find.text('Connect an assistant'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(api.called('createAgentToken'), isFalse);
    });

    testWidgets('a refusal gives the server’s reason', (tester) async {
      api.fails['createAgentToken'] = AgentNotAllowed(
        reason: 'Five assistants at most.',
      );
      await open(tester);
      await tester.tap(find.text('Connect an assistant'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create'));
      await tester.pumpAndSettle();
      expect(find.text('Five assistants at most.'), findsOneWidget);
    });

    testWidgets('revoking asks first, then removes it', (tester) async {
      api.tokens = [agentToken('Claude Desktop')];
      await open(tester);

      await tester.tap(find.text('Revoke'));
      await tester.pumpAndSettle();
      expect(find.text('Revoke “Claude Desktop”?'), findsOneWidget);
      await tester.tap(find.text('Keep'));
      await tester.pumpAndSettle();
      expect(api.called('revokeAgentToken'), isFalse);

      await tester.tap(find.text('Revoke'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Revoke'));
      await tester.pumpAndSettle();
      expect(
        api.calls,
        contains('revokeAgentToken(${agentToken('Claude Desktop').id})'),
      );
      expect(find.text('No assistants connected.'), findsOneWidget);
    });

    testWidgets('a failed revoke says so', (tester) async {
      api.tokens = [agentToken('Claude Desktop')];
      api.fails['revokeAgentToken'] = Exception('down');
      await open(tester);
      await tester.tap(find.text('Revoke'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Revoke'));
      await tester.pumpAndSettle();
      expect(find.text('Couldn’t revoke it. Try again.'), findsOneWidget);
    });
  });
}
