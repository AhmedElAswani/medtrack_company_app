import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medtrack_company_app/config/api_config.dart';

void main() {
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  test('uses the Android emulator backend URL on Android', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;

    expect(ApiConfig.defaultBaseUrl, 'http://10.0.2.2:5098');
  });

  test('uses the loopback backend URL on Windows desktop', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;

    expect(ApiConfig.defaultBaseUrl, 'http://127.0.0.1:5098');
  });
}
