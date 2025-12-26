import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:serverpod/serverpod.dart' show Session;

class SmtpEmailService {
  SmtpEmailService({
    required String host,
    required int port,
    required bool ssl,
    required bool allowInsecure,
    required String from,
    String? username,
    String? password,
  }) : _from = from,
       _server = SmtpServer(
         host,
         port: port,
         username: username,
         password: password,
         ssl: ssl,
         allowInsecure: allowInsecure,
       );

  final String _from;
  final SmtpServer _server;

  static SmtpEmailService? fromSession(Session session) {
    final passwords = session.passwords;

    String? host = _getPassword(passwords, 'smtpHost', 'SMTP_HOST');
    String? portStr = _getPassword(passwords, 'smtpPort', 'SMTP_PORT');
    String? username = _getPassword(passwords, 'smtpUsername', 'SMTP_USERNAME');
    String? password = _getPassword(passwords, 'smtpPassword', 'SMTP_PASSWORD');
    String? from = _getPassword(passwords, 'smtpFrom', 'SMTP_FROM');
    String? sslStr = _getPassword(passwords, 'smtpSsl', 'SMTP_SSL');
    String? allowInsecureStr = _getPassword(
      passwords,
      'smtpAllowInsecure',
      'SMTP_ALLOW_INSECURE',
    );

    host = host?.trim();
    from = from?.trim();

    if (host == null || host.isEmpty) return null;
    if (from == null || from.isEmpty) return null;

    final port = int.tryParse((portStr ?? '').trim()) ?? 587;
    final ssl = _parseBool(sslStr) ?? false;
    final allowInsecure = _parseBool(allowInsecureStr) ?? false;

    return SmtpEmailService(
      host: host,
      port: port,
      ssl: ssl,
      allowInsecure: allowInsecure,
      from: from,
      username: (username ?? '').trim().isEmpty ? null : username!.trim(),
      password: (password ?? '').trim().isEmpty ? null : password!.trim(),
    );
  }

  Future<void> sendText({
    required String to,
    required String subject,
    required String text,
  }) async {
    final message = Message()
      ..from = _parseFrom(_from)
      ..recipients.add(to)
      ..subject = subject
      ..text = text;

    await send(message, _server);
  }

  static String? _getPassword(dynamic passwords, String key1, String key2) {
    String? value;
    try {
      value = (passwords as dynamic).getString(key1) as String?;
    } catch (_) {
      try {
        value = (passwords as dynamic)[key1] as String?;
      } catch (_) {}
    }

    if (value != null && value.isNotEmpty) return value;

    try {
      value = (passwords as dynamic).getString(key2) as String?;
    } catch (_) {
      try {
        value = (passwords as dynamic)[key2] as String?;
      } catch (_) {}
    }

    return value;
  }

  static bool? _parseBool(String? value) {
    if (value == null) return null;
    final v = value.trim().toLowerCase();
    if (v.isEmpty) return null;
    return v == 'true' || v == '1' || v == 'yes' || v == 'y';
  }

  static Address _parseFrom(String raw) {
    // Supports "Name <email@domain.com>" or just "email@domain.com".
    final start = raw.lastIndexOf('<');
    final end = raw.lastIndexOf('>');
    if (start != -1 && end != -1 && end > start) {
      final name = raw.substring(0, start).trim();
      final email = raw.substring(start + 1, end).trim();
      if (name.isNotEmpty) return Address(email, name);
      return Address(email);
    }
    return Address(raw.trim());
  }
}
