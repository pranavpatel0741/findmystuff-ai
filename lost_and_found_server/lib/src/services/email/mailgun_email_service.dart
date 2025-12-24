import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:serverpod/serverpod.dart';

class MailgunEmailService {
  MailgunEmailService({
    required String apiKey,
    required String domain,
    required String from,
    String apiHost = 'api.mailgun.net',
    http.Client? httpClient,
  })  : _apiKey = apiKey,
        _domain = domain,
        _from = from,
        _apiHost = apiHost,
        _httpClient = httpClient ?? http.Client();

  final String _apiKey;
  final String _domain;
  final String _from;
  final String _apiHost;
  final http.Client _httpClient;

  static MailgunEmailService? fromSession(Session session) {
    String? apiKey;
    String? domain;
    String? from;
    String? apiHost;

    // Serverpod's passwords manager differs slightly between versions.
    // We try a couple of common access patterns and fall back to null.
    final passwords = session.passwords;
    try {
      apiKey = (passwords as dynamic).getString('mailgunApiKey') as String?;
    } catch (_) {
      try {
        apiKey = (passwords as dynamic)['mailgunApiKey'] as String?;
      } catch (_) {}
    }

    // Support upper-case keys too (if user stored them that way).
    if (apiKey == null || apiKey.isEmpty) {
      try {
        apiKey = (passwords as dynamic).getString('MAILGUN_API_KEY') as String?;
      } catch (_) {
        try {
          apiKey = (passwords as dynamic)['MAILGUN_API_KEY'] as String?;
        } catch (_) {}
      }
    }

    try {
      domain = (passwords as dynamic).getString('mailgunDomain') as String?;
    } catch (_) {
      try {
        domain = (passwords as dynamic)['mailgunDomain'] as String?;
      } catch (_) {}
    }

    if (domain == null || domain.isEmpty) {
      try {
        domain = (passwords as dynamic).getString('MAILGUN_DOMAIN') as String?;
      } catch (_) {
        try {
          domain = (passwords as dynamic)['MAILGUN_DOMAIN'] as String?;
        } catch (_) {}
      }
    }

    try {
      from = (passwords as dynamic).getString('mailgunFrom') as String?;
    } catch (_) {
      try {
        from = (passwords as dynamic)['mailgunFrom'] as String?;
      } catch (_) {}
    }

    if (from == null || from.isEmpty) {
      try {
        from = (passwords as dynamic).getString('MAILGUN_FROM') as String?;
      } catch (_) {
        try {
          from = (passwords as dynamic)['MAILGUN_FROM'] as String?;
        } catch (_) {}
      }
    }

    try {
      apiHost = (passwords as dynamic).getString('mailgunApiHost') as String?;
    } catch (_) {
      try {
        apiHost = (passwords as dynamic)['mailgunApiHost'] as String?;
      } catch (_) {}
    }

    if (apiHost == null || apiHost.isEmpty) {
      try {
        apiHost = (passwords as dynamic).getString('MAILGUN_API_HOST') as String?;
      } catch (_) {
        try {
          apiHost = (passwords as dynamic)['MAILGUN_API_HOST'] as String?;
        } catch (_) {}
      }
    }

    if (apiKey == null || apiKey.isEmpty) return null;
    if (domain == null || domain.isEmpty) return null;
    if (from == null || from.isEmpty) return null;

    return MailgunEmailService(
      apiKey: apiKey,
      domain: domain,
      from: from,
      apiHost: (apiHost == null || apiHost.trim().isEmpty)
          ? 'api.mailgun.net'
          : apiHost.trim(),
    );
  }

  Future<void> sendText({
    required String to,
    required String subject,
    required String text,
  }) async {
    final uri = Uri.https(_apiHost, '/v3/$_domain/messages');
    final basicAuth =
        base64Encode(utf8.encode('api:$_apiKey'));

    final response = await _httpClient.post(
      uri,
      headers: {
        'Authorization': 'Basic $basicAuth',
      },
      body: {
        'from': _from,
        'to': to,
        'subject': subject,
        'text': text,
      },
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Mailgun send failed (${response.statusCode}): ${response.body}',
      );
    }
  }
}