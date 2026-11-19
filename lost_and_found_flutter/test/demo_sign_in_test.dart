import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/config/app_config.dart';
import 'package:lost_and_found_flutter/widgets/demo_sign_in_form.dart';

void main() {
  testWidgets('a demo signs in with email and password only', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DemoSignInForm(client: Client('http://localhost:1/')),
        ),
      ),
    );
    expect(find.widgetWithText(TextField, 'Email'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Password'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    // Both send a code by email, which a demo doesn't have.
    expect(find.textContaining('Sign up'), findsNothing);
    expect(find.textContaining('Forgot'), findsNothing);
  });

  test('sign-up stays on unless the deploy turns it off', () {
    expect(AppConfig(apiUrl: null).signUp, isTrue);
    expect(AppConfig(apiUrl: null, signUp: false).signUp, isFalse);
  });
}
