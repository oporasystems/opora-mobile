// Generated from GoogleService-Info-staging.plist
// ignore_for_file: lines_longer_than_80_chars
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class StagingFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'StagingFirebaseOptions are not configured for ${defaultTargetPlatform.name}.',
        );
    }
  }

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBlTyLpW5iryLsRw4snRoolFBFkxFczkq4',
    appId: '1:812531984609:ios:82ebc9cc31efe9d8086fa0',
    messagingSenderId: '812531984609',
    projectId: 'fall-device-test',
    storageBucket: 'fall-device-test.firebasestorage.app',
    iosBundleId: 'com.opora.mobile.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBc_xsCgNUL8Ma-F9ipZjAgYdpvZ8FWH1o',
    appId: '1:812531984609:android:a2b32634ad565b60086fa0',
    messagingSenderId: '812531984609',
    projectId: 'fall-device-test',
    storageBucket: 'fall-device-test.firebasestorage.app',
  );
}
