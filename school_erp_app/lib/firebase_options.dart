// Generated template — replace via `dart pub global activate flutterfire_cli && flutterfire configure`
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase configuration for Dello School ERP (Android, iOS, Web).
class DefaultFirebaseOptions {
  static const String _placeholderMarker = 'REPLACE_WITH_FLUTTERFIRE';

  static bool get isConfigured {
    try {
      return !currentPlatform.apiKey.contains(_placeholderMarker);
    } catch (_) {
      return false;
    }
  }

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      default:
        throw UnsupportedError('Firebase is not configured for $defaultTargetPlatform');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: _placeholderMarker,
    appId: '1:000000000000:web:dello_school_erp',
    messagingSenderId: '000000000000',
    projectId: 'dello-school-erp',
    authDomain: 'dello-school-erp.firebaseapp.com',
    storageBucket: 'dello-school-erp.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: _placeholderMarker,
    appId: '1:000000000000:android:dello_school_erp',
    messagingSenderId: '000000000000',
    projectId: 'dello-school-erp',
    storageBucket: 'dello-school-erp.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: _placeholderMarker,
    appId: '1:000000000000:ios:dello_school_erp',
    messagingSenderId: '000000000000',
    projectId: 'dello-school-erp',
    storageBucket: 'dello-school-erp.appspot.com',
    iosBundleId: 'tz.dello.schoolerp',
  );

  static const FirebaseOptions macos = ios;
}
