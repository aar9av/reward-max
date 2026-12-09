import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Reads Firebase client configuration from `--dart-define` / `--dart-define-from-file`
/// so no API keys or identifiers are committed to source control.
class DefaultFirebaseOptions {
  static const String _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const String _messagingSenderId =
      String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const String _storageBucket =
      String.fromEnvironment('FIREBASE_STORAGE_BUCKET');

  static const String _webApiKey =
      String.fromEnvironment('FIREBASE_WEB_API_KEY');
  static const String _webAppId =
      String.fromEnvironment('FIREBASE_WEB_APP_ID');
  static const String _webAuthDomain =
      String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
  static const String _webMeasurementId =
      String.fromEnvironment('FIREBASE_MEASUREMENT_ID');

  static const String _androidApiKey =
      String.fromEnvironment('FIREBASE_ANDROID_API_KEY');
  static const String _androidAppId =
      String.fromEnvironment('FIREBASE_ANDROID_APP_ID');

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      if (_webApiKey.isEmpty || _projectId.isEmpty || _webAppId.isEmpty) {
        throw StateError(
          'Firebase Web options are not set. Pass --dart-define-from-file=dart_defines.local.json or configure GitHub Actions secrets.',
        );
      }
      return const FirebaseOptions(
        apiKey: _webApiKey,
        appId: _webAppId,
        messagingSenderId: _messagingSenderId,
        projectId: _projectId,
        authDomain: _webAuthDomain,
        storageBucket: _storageBucket,
        measurementId: _webMeasurementId,
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        if (_androidApiKey.isEmpty ||
            _projectId.isEmpty ||
            _androidAppId.isEmpty) {
          throw StateError(
            'Firebase Android options are not set via --dart-define.',
          );
        }
        return const FirebaseOptions(
          apiKey: _androidApiKey,
          appId: _androidAppId,
          messagingSenderId: _messagingSenderId,
          projectId: _projectId,
          storageBucket: _storageBucket,
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for Windows desktop.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }
}
