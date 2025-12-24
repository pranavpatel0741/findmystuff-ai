import 'dart:async';
import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import 'src/generated/endpoints.dart';
import 'src/generated/protocol.dart';
import 'src/services/email/mailgun_email_service.dart';
import 'src/web/routes/app_config_route.dart';
import 'src/web/routes/root.dart';

/// The starting point of the Serverpod server.
void run(List<String> args) async {
  // Initialize Serverpod and connect it with your generated code.
  final pod = Serverpod(args, Protocol(), Endpoints());

  // Initialize authentication services for the server.
  // Token managers will be used to validate and issue authentication keys,
  // and the identity providers will be the authentication options available for users.
  pod.initializeAuthServices(
    tokenManagerBuilders: [
      // Use JWT for authentication keys towards the server.
      JwtConfigFromPasswords(),
    ],
    identityProviderBuilders: [
      // Configure the email identity provider for email/password authentication.
      EmailIdpConfigFromPasswords(
        sendRegistrationVerificationCode: _sendRegistrationCode,
        sendPasswordResetVerificationCode: _sendPasswordResetCode,
      ),
    ],
  );

  // Setup a default page at the web root.
  // These are used by the default page.
  pod.webServer.addRoute(RootRoute(), '/');
  pod.webServer.addRoute(RootRoute(), '/index.html');

  // Serve all files in the web/static relative directory under /.
  // These are used by the default web page.
  final root = Directory(Uri(path: 'web/static').toFilePath());
  pod.webServer.addRoute(StaticRoute.directory(root));

  // Setup the app config route.
  // We build this configuration based on the servers api url and serve it to
  // the flutter app.
  pod.webServer.addRoute(
    AppConfigRoute(apiConfig: pod.config.apiServer),
    '/app/assets/assets/config.json',
  );

  // Checks if the flutter web app has been built and serves it if it has.
  final appDir = Directory(Uri(path: 'web/app').toFilePath());
  if (appDir.existsSync()) {
    // Serve the flutter web app under the /app path.
    pod.webServer.addRoute(
      FlutterRoute(
        Directory(
          Uri(path: 'web/app').toFilePath(),
        ),
      ),
      '/app',
    );
  } else {
    // If the flutter web app has not been built, serve the build app page.
    pod.webServer.addRoute(
      StaticRoute.file(
        File(
          Uri(path: 'web/pages/build_flutter_app.html').toFilePath(),
        ),
      ),
      '/app/**',
    );
  }

  // Start the server.
  await pod.start();
}

void _sendRegistrationCode(
  Session session, {
  required String email,
  required UuidValue accountRequestId,
  required String verificationCode,
  required Transaction? transaction,
}) {
  final mailgun = MailgunEmailService.fromSession(session);

  final isDevelopment =
      Serverpod.instance.runMode.toString().toLowerCase().endsWith('development');

  // In development, always log the code (useful when email isn't configured).
  if (isDevelopment) {
    session.log('[EmailIdp] Registration code ($email): $verificationCode');
  }

  if (mailgun == null) {
    if (isDevelopment) {
      session.log(
        '[Mailgun] Not configured; no email sent. Set mailgunApiKey/mailgunDomain/mailgunFrom (or MAILGUN_* equivalents) in config/passwords.yaml.',
      );
    }
    return;
  }

  unawaited(
    mailgun
        .sendText(
          to: email,
          subject: 'Your verification code',
          text:
              'Your Lost & Found verification code is: $verificationCode\n\n'
              'If you did not request this, you can ignore this email.',
        )
        .catchError((Object error, StackTrace stackTrace) {
      session.log(
        'Mailgun failed to send registration code to $email: $error',
        level: LogLevel.error,
        stackTrace: stackTrace,
      );
    }),
  );
}

void _sendPasswordResetCode(
  Session session, {
  required String email,
  required UuidValue passwordResetRequestId,
  required String verificationCode,
  required Transaction? transaction,
}) {
  final mailgun = MailgunEmailService.fromSession(session);

  final isDevelopment =
      Serverpod.instance.runMode.toString().toLowerCase().endsWith('development');

  if (isDevelopment) {
    session.log('[EmailIdp] Password reset code ($email): $verificationCode');
  }

  if (mailgun == null) {
    if (isDevelopment) {
      session.log(
        '[Mailgun] Not configured; no email sent. Set mailgunApiKey/mailgunDomain/mailgunFrom (or MAILGUN_* equivalents) in config/passwords.yaml.',
      );
    }
    return;
  }

  unawaited(
    mailgun
        .sendText(
          to: email,
          subject: 'Password reset code',
          text:
              'Your Lost & Found password reset code is: $verificationCode\n\n'
              'If you did not request this, you can ignore this email.',
        )
        .catchError((Object error, StackTrace stackTrace) {
      session.log(
        'Mailgun failed to send password reset code to $email: $error',
        level: LogLevel.error,
        stackTrace: stackTrace,
      );
    }),
  );
}
