import 'package:lost_and_found_client/lost_and_found_client.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart';

/// What to tell someone whose sign-in, sign-up or reset step failed, in
/// plain words rather than the exception's own text.
String signInMessage(Object error) => switch (error) {
  SignUpClosed(:final reason) => reason,
  EmailAccountLoginException(
    reason: EmailAccountLoginExceptionReason.invalidCredentials,
  ) =>
    'That email and password don’t match.',
  EmailAccountLoginException(
    reason: EmailAccountLoginExceptionReason.tooManyAttempts,
  ) ||
  EmailAccountRequestException(
    reason: EmailAccountRequestExceptionReason.tooManyAttempts,
  ) ||
  EmailAccountPasswordResetException(
    reason: EmailAccountPasswordResetExceptionReason.tooManyAttempts,
  ) => 'Too many tries. Wait a few minutes, then try again.',
  EmailAccountRequestException(
    reason: EmailAccountRequestExceptionReason.expired,
  ) ||
  EmailAccountPasswordResetException(
    reason: EmailAccountPasswordResetExceptionReason.expired,
  ) => 'That code has expired. Ask for a new one.',
  EmailAccountRequestException(
    reason: EmailAccountRequestExceptionReason.invalid,
  ) ||
  EmailAccountPasswordResetException(
    reason: EmailAccountPasswordResetExceptionReason.invalid,
  ) => 'That code isn’t right. Check it and try again.',
  EmailAccountRequestException(
    reason: EmailAccountRequestExceptionReason.policyViolation,
  ) ||
  EmailAccountPasswordResetException(
    reason: EmailAccountPasswordResetExceptionReason.policyViolation,
  ) => 'Choose a longer password.',
  _ => 'Couldn’t sign in. Check your connection and try again.',
};
