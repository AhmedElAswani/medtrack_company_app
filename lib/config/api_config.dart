import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  static const baseUrlKey = 'medtrack_api_base_url';
  static const rememberEmailKey = 'medtrack_remember_email';
  static const dartDefineBaseUrl = String.fromEnvironment(
    'MEDTRACK_API_BASE_URL',
  );

  static String get defaultBaseUrl =>
      defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:5098'
      : 'http://127.0.0.1:5098';

  static Future<String> loadBaseUrl() async {
    if (dartDefineBaseUrl.isNotEmpty) {
      return dartDefineBaseUrl.replaceAll(RegExp(r'/+$'), '');
    }
    final preferences = await SharedPreferences.getInstance();
    final configured = preferences.getString(baseUrlKey)?.trim();
    if (configured == null || configured.isEmpty) {
      return defaultBaseUrl;
    }
    return configured.replaceAll(RegExp(r'/+$'), '');
  }

  static Future<void> saveBaseUrl(String baseUrl) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      baseUrlKey,
      baseUrl.trim().replaceAll(RegExp(r'/+$'), ''),
    );
  }
}
