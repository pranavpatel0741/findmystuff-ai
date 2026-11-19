import 'dart:async';
import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import 'src/generated/endpoints.dart';
import 'src/generated/protocol.dart';
import 'src/services/email/smtp_email_service.dart';
import 'src/services/admins.dart';
import 'src/services/demo_accounts.dart';
import 'src/services/desks.dart';
import 'src/services/agent_access.dart';
import 'src/services/agents/skills/skill_registry.dart';
import 'src/services/intake_check_call.dart';
import 'src/services/intake_vision_call.dart';
import 'src/services/photo_check_call.dart';
import 'src/services/reembed.dart';
import 'src/services/retention.dart';
import 'src/services/storage/azure_blob_storage.dart';
import 'src/web/routes/app_config_route.dart';
import 'src/web/routes/root.dart';

/// The starting point of the Serverpod server.
void run(List<String> args) async {
  // Initialize Serverpod and connect it with your generated code.
  final pod = Serverpod(args, Protocol(), Endpoints());

  // Load and check the agents' skills now: a broken skill stops start-up
  // instead of quietly changing a prompt later.
  SkillRegistry.shipped;

  // Vision runs in the background after a finder submits.
  pod.registerFutureCall(IntakeVisionCall(), IntakeVisionCall.callName);
  pod.registerFutureCall(IntakeCheckCall(), IntakeCheckCall.callName);
  // A claimant's own photo, checked against the record in the background.
  pod.registerFutureCall(PhotoCheckCall(), PhotoCheckCall.callName);
  // Retention runs daily, deleting photos and vectors no longer needed.
  pod.registerFutureCall(RetentionCall(), RetentionCall.callName);
  // Re-embeds listed items search cannot compare yet.
  pod.registerFutureCall(ReembedCall(), ReembedCall.callName);

  final agentTokensConfigured =
      (pod.getPassword('serverSideSessionKeyHashPepper') ?? '').length >= 10;

  // Initialize authentication services for the server.
  // Token managers will be used to validate and issue authentication keys,
  // and the identity providers will be the authentication options available for users.
  pod.initializeAuthServices(
    tokenManagerBuilders: [
      // Use JWT for authentication keys towards the server.
      JwtConfigFromPasswords(),
      // AI assistants' tokens (agent access): long-lived, revocable,
      // stored hashed. Only when a pepper is configured.
      if (agentTokensConfigured) ServerSideSessionsConfigFromPasswords(),
    ],
    identityProviderBuilders: [
      // Configure the email identity provider for email/password authentication.
      EmailIdpConfigFromPasswords(
        sendRegistrationVerificationCode: _sendRegistrationCode,
        sendPasswordResetVerificationCode: _sendPasswordResetCode,
        // Staff on the admin list can review claims from their first
        // sign-in.
        onAfterAccountCreated:
            (
              session, {
              required email,
              required authUserId,
              required emailAccountId,
              required transaction,
            }) async {
              await applyAdminList(
                session,
                accounts: {email: authUserId},
                adminEmails: adminEmailsFrom(pod.getPassword('adminEmails')),
                transaction: transaction,
              );
              await applyDeskList(
                session,
                accounts: {email: authUserId},
                desks: desksFrom(pod.getPassword('desks')),
                transaction: transaction,
              );
            },
      ),
    ],
  );

  // App sign-ins carry the person scope the app endpoints require; agent
  // tokens never do, so they can only reach the agent endpoints.
  pod.authenticationHandler = withPersonScope(pod.authenticationHandler!);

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

  // On Azure, photos go to Blob Storage, read with the server's managed
  // identity; elsewhere they stay in the database.
  if (AzureBlobStorage.fromEnvironment() case (final public, final private)?) {
    pod.addCloudStorage(public);
    pod.addCloudStorage(private);
  }

  // Start the server.
  await pod.start();

  if (agentTokensConfigured) {
    AgentTokens.sessions = ServerSideSessions(
      config: ServerSideSessionsConfigFromPasswords(),
    );
  } else {
    stderr.writeln(
      'Agent access is off: set serverSideSessionKeyHashPepper (10+ '
      'characters) to let staff and students connect AI assistants.',
    );
  }

  await RetentionCall.schedule(pod, after: const Duration(minutes: 5));

  // Keep the admin scope and the desks in line with their settings.
  final session = await pod.createSession(enableLogging: false);
  try {
    // A hosted demo's ready-made accounts, before their roles are applied.
    await syncDemoAccounts(
      session,
      demoAccountsFrom(pod.getPassword('demoAccounts')),
    );
    await syncAdminScopes(
      session,
      adminEmailsFrom(pod.getPassword('adminEmails')),
      signOut: _signOutEverywhere,
    );
    final desks = pod.getPassword('desks');
    await syncDesks(
      session,
      desksFrom(desks),
      places: deskPlacesFrom(desks),
    );
  } finally {
    await session.close();
  }
}

/// Ends every sign-in and agent token of a user, e.g. one removed from the
/// admin list.
Future<void> _signOutEverywhere(
  Session session,
  UuidValue authUserId,
  Transaction? transaction,
) => AuthServices.instance.tokenManager.revokeAllTokens(
  session,
  authUserId: authUserId,
  transaction: transaction,
);

void _sendRegistrationCode(
  Session session, {
  required String email,
  required UuidValue accountRequestId,
  required String verificationCode,
  required Transaction? transaction,
}) {
  final smtp = SmtpEmailService.fromSession(session);

  final isDevelopment = Serverpod.instance.runMode
      .toString()
      .toLowerCase()
      .endsWith('development');

  // In development, always log the code (useful when email isn't configured).
  if (isDevelopment) {
    session.log('[EmailIdp] Registration code ($email): $verificationCode');
  }

  if (smtp == null) {
    if (isDevelopment) {
      session.log(
        '[SMTP] Not configured; no email sent. Set smtpHost/smtpPort/smtpUsername/smtpPassword/smtpFrom (or SMTP_* equivalents) in config/passwords.yaml.',
      );
    }
    return;
  }

  unawaited(
    smtp
        .sendText(
          to: email,
          subject: 'Your verification code',
          text:
              'Your Lost & Found verification code is: $verificationCode\n\n'
              'If you did not request this, you can ignore this email.',
        )
        .catchError((Object error, StackTrace stackTrace) {
          // Avoid using Session.log here; the request may have completed.
          try {
            stderr.writeln(
              '[SMTP] Failed to send registration code to $email: $error\n$stackTrace',
            );
          } catch (_) {}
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
  final smtp = SmtpEmailService.fromSession(session);

  final isDevelopment = Serverpod.instance.runMode
      .toString()
      .toLowerCase()
      .endsWith('development');

  if (isDevelopment) {
    session.log('[EmailIdp] Password reset code ($email): $verificationCode');
  }

  if (smtp == null) {
    if (isDevelopment) {
      session.log(
        '[SMTP] Not configured; no email sent. Set smtpHost/smtpPort/smtpUsername/smtpPassword/smtpFrom (or SMTP_* equivalents) in config/passwords.yaml.',
      );
    }
    return;
  }

  unawaited(
    smtp
        .sendText(
          to: email,
          subject: 'Password reset code',
          text:
              'Your Lost & Found password reset code is: $verificationCode\n\n'
              'If you did not request this, you can ignore this email.',
        )
        .catchError((Object error, StackTrace stackTrace) {
          try {
            stderr.writeln(
              '[SMTP] Failed to send password reset code to $email: $error\n$stackTrace',
            );
          } catch (_) {}
        }),
  );
}
