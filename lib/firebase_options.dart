// Firebase configuration for this project (Android).
//
// Generated from the Android app registered on the alu-connect-2f15f Firebase
// project. iOS is not configured because this build targets Android only. To add
// iOS later, install the xcodeproj gem (`sudo gem install xcodeproj`) and run
// `flutterfire configure --platforms=android,ios`.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'This platform is not configured. Run flutterfire configure to add it.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAjexBvjhtTvMJkQ3dng1rGkhQ-pm1gJCo',
    appId: '1:901694431716:android:251c579e993bcea371a7f1',
    messagingSenderId: '901694431716',
    projectId: 'alu-connect-2f15f',
    storageBucket: 'alu-connect-2f15f.firebasestorage.app',
  );
}
