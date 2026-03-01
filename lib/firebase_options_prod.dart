// PLACEHOLDER — replace after creating prod Firebase project:
// flutterfire configure --project=YOUR_PROD_PROJECT --out=lib/firebase_options_prod.dart
// ignore_for_file: lines_longer_than_80_chars
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class ProdFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'ProdFirebaseOptions are not configured for ${defaultTargetPlatform.name}.',
        );
    }
  }

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'REPLACE_WITH_PROD_API_KEY',
    appId: 'REPLACE_WITH_PROD_APP_ID',
    messagingSenderId: 'REPLACE_WITH_PROD_SENDER_ID',
    projectId: 'REPLACE_WITH_PROD_PROJECT_ID',
    storageBucket: 'REPLACE_WITH_PROD_STORAGE_BUCKET',
    iosBundleId: 'com.opora.mobile.app.prod',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'REPLACE_WITH_PROD_API_KEY',
    appId: 'REPLACE_WITH_PROD_APP_ID',
    messagingSenderId: 'REPLACE_WITH_PROD_SENDER_ID',
    projectId: 'REPLACE_WITH_PROD_PROJECT_ID',
    storageBucket: 'REPLACE_WITH_PROD_STORAGE_BUCKET',
  );
}
