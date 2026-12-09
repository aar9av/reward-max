import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  static const String _definedUrl = String.fromEnvironment('API_BASE_URL');

  /// Base URL for Backend_v1 (.NET 10) or Backend_v2 (Spring Boot).
  /// Defaults to localhost:5050 on Web/Windows and 10.0.2.2:5050 on Android.
  static String get apiBaseUrl {
    if (_definedUrl.isNotEmpty) {
      return _definedUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5050';
    }
    return 'http://localhost:5050';
  }
}
