import 'dart:convert';

import 'package:flutter/services.dart';

class AppConfig {
  final String? apiUrl;

  /// Whether people make their own accounts. A hosted demo turns it off:
  /// its accounts are made ahead of time and it sends no email.
  final bool signUp;

  AppConfig({
    required this.apiUrl,
    this.signUp = true,
  });

  static Future<AppConfig> loadConfig() async {
    final config = await _loadJsonConfig();
    final String? apiUrl = config['apiUrl'];

    return AppConfig(apiUrl: apiUrl, signUp: config['signUp'] != false);
  }

  static Future<Map<String, dynamic>> _loadJsonConfig() async {
    final data = await rootBundle.loadString(
      'assets/config.json',
    );

    return jsonDecode(data);
  }
}
