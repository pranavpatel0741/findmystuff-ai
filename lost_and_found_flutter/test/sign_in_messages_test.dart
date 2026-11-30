import 'package:flutter_test/flutter_test.dart';
import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:lost_and_found_flutter/utils/sign_in_messages.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';

void main() {
  test('sign-in failures read as plain sentences', () {
    expect(
      signInMessage(
        EmailAccountLoginException(
          reason: EmailAccountLoginExceptionReason.invalidCredentials,
        ),
      ),
      'That email and password don’t match.',
    );
    expect(
      signInMessage(
        EmailAccountLoginException(
          reason: EmailAccountLoginExceptionReason.tooManyAttempts,
        ),
      ),
      startsWith('Too many tries'),
    );
    expect(
      signInMessage(
        EmailAccountRequestException(
          reason: EmailAccountRequestExceptionReason.expired,
        ),
      ),
      'That code has expired. Ask for a new one.',
    );
    expect(
      signInMessage(SignUpClosed(reason: 'Accounts are made by the desk.')),
      'Accounts are made by the desk.',
    );
  });

  test('anything else gets a general message, not its own text', () {
    final message = signInMessage(StateError('SocketException: port 8080'));
    expect(message, isNot(contains('Socket')));
    expect(message, contains('Check your connection'));
  });
}
