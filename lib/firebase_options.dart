// Generated from GoogleService-Info.plist
// ignore_for_file: lines_longer_than_80_chars
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for ${defaultTargetPlatform.name}.',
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
}
